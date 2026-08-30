import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:minchapro/models/ville/villeModale.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/level/levelModel.dart';
import '../../models/property/property.dart';
import '../../models/propertyType/propertyTypeModel.dart';
import '../../services/level/levelService.dart';
import '../../services/property/create_property_service.dart';
import '../../services/property/propertySevice.dart';
import '../../services/propertyPhoto/proprietyPhotoById.dart';
import '../../services/propertyType/propertyTypeService.dart';
import '../../services/ville/villeService.dart';
import '../../utils/error_handler.dart';

class PropertyViewModel extends GetxController {
  var properties = <Property>[].obs;
  var propertyTypes = <PropertyType>[].obs;
  var villes = <Ville>[].obs;
  var propertyLevels = <Level>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Variables pour la validation
  var isValid = true.obs;
  var errors = {}.obs; // Pour stocker les erreurs des champs

  // Variables de la propriété
  var selectedType = ''.obs;
  var selectVilleId = ''.obs;
  var selectedPropertyId = ''.obs;
  var selectedLevel = ''.obs;
  var isGaragePlace = 0.obs;
  var isParking = 0.obs;
  var isSwimmingPool = 0.obs;
  var address = ''.obs;
  var price = Rx<double?>(null);
  var area = Rx<double?>(null);
  var bedrooms = Rx<int?>(null);
  var bathrooms = Rx<int?>(null);
  var garagePlaces = Rx<int?>(null);

  var livingRoom = Rx<int?>(null);
  var description = Rx<String?>(null);
  List<XFile> propertyImages = []; // Liste pour stocker plusieurs images
  XFile? propertyVideo;

  /// Gérer les erreurs avec une notification
  void handleError(String message) {
    errorMessage.value = message;
    Get.snackbar(
      "Erreur",
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  void resetForm() {
    selectedType.value = '';
    selectVilleId.value = '';
    selectedPropertyId.value = '';
    selectedLevel.value = '';
    isGaragePlace.value = 0;
    isParking.value = 0;
    isSwimmingPool.value = 0;
    address.value = '';
    price.value = null;
    area.value = null;
    bedrooms.value = null;
    bathrooms.value = null;
    garagePlaces.value = null;
    livingRoom.value = null;
    description.value = null;
    propertyImages.clear();
    propertyVideo = null;
    errors.clear();
  }

  // Méthode pour créer une propriété
  Future<Map<String, dynamic>> createProperty(
    String userToken,
    int propertyTypeId,
    int selectedLevel,
    int villeId,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      errors.clear();

      // Validation des champs
      bool isValid = true;

      if (address.value.isEmpty) {
        errors['address'] = "L'adresse est requise";
        isValid = false;
      }

      if (area.value == null || area.value! <= 0) {
        errors['area'] = "La superficie doit être positive";
        isValid = false;
      }

      if (price.value == null || price.value! <= 0) {
        errors['price'] = "Le prix doit être positif";
        isValid = false;
      }

      if (description.value == null || description.value!.isEmpty) {
        errors['description'] = "La description est requise";
        isValid = false;
      }

      if (propertyImages.isEmpty) {
        errors['images'] = "Au moins une image est requise";
        isValid = false;
      }

      if (propertyImages.length > 10) {
        errors['images'] = "Vous ne pouvez pas ajouter plus de 10 images";
        isValid = false;
      }

      if (villeId <= 0) {
        errors['ville'] = "Veuillez sélectionner une ville";
        isValid = false;
      }

      if (!isValid) {
        throw Exception("Veuillez corriger les erreurs dans le formulaire");
      }

      // Conversion des images en chemins de fichiers
      List<String> imagePaths =
          propertyImages.map((file) => file.path).toList();

      // Appel au service de création de propriété
      final result = await ServicePropertyCreation.createProperty(
        userToken: userToken,
        propertyTypeId: propertyTypeId,
        selectedLevel: selectedLevel,
        propertyLocation: villeId,
        address: address.value,
        area: area.value ?? 0,
        price: price.value ?? 0,
        description: description.value ?? "",
        bedrooms: bedrooms.value ?? 0,
        bathrooms: bathrooms.value ?? 0,
        livingRoom: livingRoom.value ?? 0,
        parkingPlaces: garagePlaces.value ?? 0,
        isSwimmingPool: isSwimmingPool.value,
        imagePaths: imagePaths,
      );

      if (result['success'] == false) {
        throw Exception(result['message']);
      }

      // Réinitialiser les champs après création réussie
      resetForm();

      // Recharger la liste des propriétés pour afficher la nouvelle
      print("Rechargement des propriétés après création...");
      await loadProperties(userToken);
      print("Nombre de propriétés après rechargement: ${properties.length}");

      return result;
    } catch (e) {
      handleError("Erreur lors de la création du bien : $e");
      rethrow; // Propager l'erreur pour la gérer dans l'UI
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProperties(String userToken) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Récupérer les propriétés de l'utilisateur
      final loadedProperties = await ServiceProperty.getMyProperties(userToken);

      if (loadedProperties.isEmpty) {
        errorMessage.value = "Aucune propriété trouvée.";
        properties.clear();
        return;
      }

      print("Propriétés récupérées : ${loadedProperties.length}");
      List<Property> propertiesWithPhotos = [];

      for (var data in loadedProperties) {
        try {
          // Convertir chaque propriété JSON en objet Property
          var property = Property.fromJson(data);
          print("Propriété traitée : ${property.propertyId}");

          // Récupérer les photos associées à la propriété
          final photos = await PropertyPhotoService.getPropertyPhotos(
            property.propertyId,
            userToken,
          );
          print(
            "Photos récupérées pour la propriété ${property.propertyId}: ${photos.length}",
          );

          // Extraire les URLs des photos
          List<String> photoUrls = [];
          for (var photo in photos) {
            if (photo.propertyPhotoName.isNotEmpty) {
              photoUrls.add(photo.propertyPhotoName);
            }
          }

          // Ajouter les URLs des photos à la propriété
          // Ne pas écraser les photos déjà renvoyées par l'API si le call photos ne renvoie rien
          if (photoUrls.isNotEmpty) {
            property = property.copyWith(photos: photoUrls);
          }
          propertiesWithPhotos.add(property);
        } catch (e) {
          ErrorHandler.handleJsonError(
            e,
            data,
            context: "traitement d'une propriété",
          );
        }
      }

      // Mise à jour de la liste observable avec les propriétés chargées
      print("Propriétés avec photos : ${propertiesWithPhotos.length}");
      properties.assignAll(propertiesWithPhotos);

      // Déboguer les propriétés
      debugProperties();
    } catch (e) {
      errorMessage.value = "Erreur lors du chargement des propriétés : $e";
      log("Erreur lors du chargement des propriétés : $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Méthode pour déboguer les propriétés
  void debugProperties() {
    print("=== DÉBOGAGE DES PROPRIÉTÉS ===");
    print("Nombre total de propriétés: ${properties.length}");

    for (int i = 0; i < properties.length; i++) {
      final property = properties[i];
      print("Propriété #$i:");
      print("  ID: ${property.propertyId}");
      print(
        "  Type: ${property.propertyType?.propertyTypeName ?? 'Non défini'}",
      );
      print("  Adresse: ${property.propertyType ?? 'Non définie'}");
      print("  Prix: ${property.propertyPrice ?? 0}");
      print("  Photos: ${property.photos?.length ?? 0}");
    }

    print("=== FIN DU DÉBOGAGE ===");
  }

  /// Charger les villes
  Future<void> loadVilles(String userToken) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final loadedVilles = await ServiceVille.getAllVille(userToken);
      if (loadedVilles.isNotEmpty) {
        villes.assignAll(loadedVilles);
      } else {
        villes.clear();
        errorMessage.value = 'Aucune ville trouvée.';
      }
    } catch (e) {
      handleError("Erreur lors du chargement des villes : $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Charger les types de propriétés
  Future<void> loadPropertyTypes(String userToken) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final loadedPropertyTypes = await ServicePropertyType.getPropertyTypes(
        userToken,
      );
      log(
        "Types de propriétés chargés depuis l'API: ${loadedPropertyTypes.length}",
      );

      if (loadedPropertyTypes.isNotEmpty) {
        propertyTypes.clear();
        for (var type in loadedPropertyTypes) {
          try {
            log("Conversion du type: $type");
            PropertyType propertyType = PropertyType.fromJson(type);
            propertyTypes.add(propertyType);
            log("Type ajouté: ${propertyType.propertyTypeName}");
          } catch (e) {
            log("Erreur lors de la conversion d'un type de propriété: $e");
            log("Données problématiques: $type");
          }
        }
        log(
          "Types de propriétés convertis et ajoutés: ${propertyTypes.length}",
        );
      } else {
        log("Aucun type de propriété trouvé dans la réponse de l'API");
      }
    } catch (e) {
      log("Erreur lors du chargement des types de propriété: $e");
      handleError("Erreur lors du chargement des types de propriété : $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Charger les types de propriétés en parallèle
  Future<void> loadPropertyLevels(String userToken) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final loadPropertyLevels = await ServicePropetyLevel.getAllLevelPropety(
        userToken,
      );
      propertyLevels.assignAll(
        loadPropertyLevels.map((level) => Level.fromJson(level)).toList(),
      );
    } catch (e) {
      handleError("Erreur lors du chargement des types de propriété : $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Charger toutes les données en parallèle
  Future<void> loadAllData(String userToken) async {
    await Future.wait([
      loadProperties(userToken),
      loadPropertyTypes(userToken),
      loadPropertyLevels(userToken),
      loadVilles(userToken),
    ]);
  }

  /// Ajouter une propriété
  void addProperty(Property property) {
    properties.add(property);
  }

  /// Supprimer une propriété
  Future<bool> deleteProperty(int id, String token) async {
    try {
      isLoading.value = true;
      final success = await ServiceProperty.deleteProperty(id, token);
      if (success) {
        properties.removeWhere((property) => property.propertyId == id);
        Get.snackbar(
          "Succès",
          "Propriété supprimée avec succès",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      return success;
    } catch (e) {
      handleError("Erreur lors de la suppression : $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Modifier une propriété (via API)
  Future<bool> updatePropertyApi(
    int id,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      isLoading.value = true;
      final success = await ServiceProperty.updateProperty(id, data, token);
      if (success) {
        await loadProperties(token); // Recharger pour avoir les données à jour
        Get.snackbar(
          "Succès",
          "Propriété mise à jour avec succès",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      return success;
    } catch (e) {
      handleError("Erreur lors de la mise à jour : $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Méthode pour filtrer les propriétés par type
  List<Property> filterPropertiesByType(String typeName) {
    if (properties.isEmpty) {
      return [];
    }

    if (typeName == "Tous") {
      return properties;
    }

    return properties
        .where(
          (property) =>
              property.propertyType != null &&
              property.propertyType!.propertyTypeName == typeName,
        )
        .toList();
  }

  // Méthode pour obtenir tous les types de propriétés disponibles
  List<String> getAvailablePropertyTypes() {
    if (propertyTypes.isEmpty) {
      return [];
    }

    return propertyTypes.map((type) => type.propertyTypeName).toList();
  }
}
