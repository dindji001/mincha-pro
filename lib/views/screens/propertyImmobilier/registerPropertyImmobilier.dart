import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/property/propertyVideoUploadService.dart';
import '../../../models/level/levelModel.dart';
import '../../../models/propertyType/propertyTypeModel.dart';
import '../../../models/ville/villeModale.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';
import '../../widgets/propertyImmobilier/villes/citySearchDropdown.dart';

class RegisterPropertyPage extends StatefulWidget {
  final String accountToken;
  final String propertyTypeName;

  const RegisterPropertyPage({
    super.key,
    required this.propertyTypeName,
    required this.accountToken,
  });

  @override
  _RegisterPropertyPageState createState() => _RegisterPropertyPageState();
}

class _RegisterPropertyPageState extends State<RegisterPropertyPage> {
  final PropertyViewModel controller = Get.put(PropertyViewModel());
  final PageController _pageController = PageController();
  final _formKey = GlobalKey<FormState>();

  PropertyType? selectedPropertyType;
  Level? selectedLevelId;
  Ville? selectVilles;
  String errorText = '';
  int _currentStep = 0;
  final int _totalSteps = 3;

  // Indicateurs de progression
  bool _step1Complete = false;
  bool _step2Complete = false;
  bool _step3Complete = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      // Récupérer le token depuis les préférences partagées
      final prefs = await SharedPreferences.getInstance();
      final userToken = prefs.getString('userToken') ?? '';
      final accountToken = prefs.getString('accountToken') ?? '';
      final token = accountToken.isNotEmpty ? accountToken : userToken;

      // Charger les données nécessaires
      await controller.loadPropertyTypes(token);
      await controller.loadPropertyLevels(token);
      await controller.loadVilles(token);

      // Initialiser le type de propriété sélectionné
      if (controller.propertyTypes.isNotEmpty) {
        setState(() {
          // Trouver le type de propriété correspondant au nom passé en paramètre
          selectedPropertyType = controller.propertyTypes.firstWhere(
            (type) => type.propertyTypeName == widget.propertyTypeName,
            orElse: () => controller.propertyTypes.first,
          );

          // Mettre à jour la valeur dans le contrôleur
          if (selectedPropertyType != null) {
            controller.selectedType.value =
                selectedPropertyType!.propertyTypeId.toString();
          }
        });
      }

      // Initialiser le niveau pour les appartements
      if (controller.propertyLevels.isNotEmpty) {
        setState(() {
          selectedLevelId = controller.propertyLevels.first;
        });
      }
    } catch (e) {
      print("Erreur lors de l'initialisation des données: $e");
    }
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
        _pageController.animateToPage(
          _currentStep,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _pageController.animateToPage(
          _currentStep,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _validateStep1() {
    if (selectedPropertyType != null && selectVilles != null) {
      setState(() {
        _step1Complete = true;
        _nextStep();
      });
    } else {
      if (selectVilles == null) {
        setState(() {
          errorText = 'Veuillez sélectionner une ville';
        });
      }

      if (selectedPropertyType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez sélectionner un type de propriété'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _validateStep2() {
    // Vérifier si les champs obligatoires sont remplis
    if (controller.address.value.isNotEmpty &&
        controller.price.value != null &&
        controller.area.value != null) {
      // Vérifications spécifiques selon le type de propriété
      bool specificFieldsValid = true;

      if (selectedPropertyType?.propertyTypeName == "Appartement" ||
          selectedPropertyType?.propertyTypeName == "Maison") {
        if (controller.bedrooms.value == null ||
            controller.bathrooms.value == null) {
          specificFieldsValid = false;
        }
      }

      if (specificFieldsValid) {
        setState(() {
          _step2Complete = true;
          _nextStep();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez remplir tous les champs obligatoires'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Veuillez remplir tous les champs obligatoires'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _validateStep3() {
    if (controller.propertyImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Veuillez ajouter au moins une image'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (controller.description.value == null ||
        controller.description.value!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Veuillez ajouter une description'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _step3Complete = true;
    });

    _submitProperty();
  }

  Future<void> _submitProperty() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.color.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Enregistrement en cours...",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Text(
                  "Veuillez patienter pendant que nous enregistrons votre propriété",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );

    try {
      if (selectedPropertyType == null || selectVilles == null) {
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Veuillez vérifier le type de propriété et la ville sélectionnée.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // IMPORTANT: createProperty() appelle resetForm() et efface propertyVideo.
      // On sauvegarde donc la sélection avant la création.
      final pickedVideoLocal = controller.propertyVideo;

      // Récupérer le token depuis les préférences partagées
      final prefs = await SharedPreferences.getInstance();
      final userToken = prefs.getString('userToken') ?? '';
      final accountToken = prefs.getString('accountToken') ?? '';
      
      // Utiliser le token disponible le plus fiable
      final effectiveToken = (accountToken.isNotEmpty) ? accountToken : (userToken.isNotEmpty ? userToken : widget.accountToken);

      print('[RegisterProperty] Using token: ${effectiveToken.isNotEmpty ? "PRESENT (${effectiveToken.substring(0, 10)}...)" : "EMPTY"}');

      if (effectiveToken.isEmpty) {
        throw Exception("Session expirée. Veuillez vous reconnecter.");
      }

      // Appel à la méthode de création
      final result = await controller.createProperty(
        effectiveToken,
        selectedPropertyType!.propertyTypeId,
        selectedLevelId?.levelId ?? 0,
        int.parse(selectVilles!.villeId.toString()),
      );

      // Upload vidéo (optionnel) après création
      if (pickedVideoLocal != null) {
        try {
          print(
            '[RegisterProperty] video upload triggered: localPath=${pickedVideoLocal.path}',
          );
          final data = result['data'];
          int? propertyId;
          if (data is Map<String, dynamic>) {
            final direct = data['propertyId'];
            final nested =
                (data['data'] is Map<String, dynamic>)
                    ? (data['data'] as Map<String, dynamic>)['propertyId']
                    : null;
            final candidate = direct ?? nested;
            if (candidate != null) {
              propertyId = int.tryParse(candidate.toString());
            }
          }

          if (propertyId == null) {
            throw Exception(
              'propertyId introuvable dans la réponse du backend',
            );
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Upload vidéo en cours...'),
                backgroundColor: Colors.blueGrey,
                duration: Duration(seconds: 2),
              ),
            );
          }

          await PropertyVideoUploadService.uploadPropertyVideo(
            token: effectiveToken,
            propertyId: propertyId,
            videoFile: File(pickedVideoLocal.path),
          );

          print(
            '[RegisterProperty] video upload finished: propertyId=$propertyId',
          );
        } catch (e) {
          print('Video upload failed: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Échec upload vidéo: $e'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } else {
        print('[RegisterProperty] no video selected, skipping upload');
      }

      // Recharger la liste des propriétés
      Future(() async {
        try {
          await controller.loadProperties(userToken);
        } catch (_) {}
      });

      // Fermer la boîte de dialogue de chargement
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Afficher un message de succès
      if (!mounted) {
        return;
      }
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 64,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Propriété enregistrée !",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Votre propriété a été enregistrée avec succès.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();

                      // Rediriger vers la page des propriétés avec le type sélectionné
                      Get.offAllNamed(
                        '/properties',
                        arguments: {
                          'selectedType':
                              selectedPropertyType?.propertyTypeName,
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.color.primaryColor,
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Voir la liste des biens",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      // Fermer la boîte de dialogue de chargement
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Afficher un message d'erreur
      if (!mounted) {
        return;
      }
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Erreur",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Une erreur est survenue lors de l'enregistrement : ${e.toString()}",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.color.primaryColor,
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String? type =
        selectedPropertyType?.propertyTypeName ?? widget.propertyTypeName;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          type != null
              ? "Enregistrer ${type == 'Maison' ? 'une' : 'un'} $type"
              : "Enregistrer une propriété",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          onPressed: () {
            if (_currentStep > 0) {
              _previousStep();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.color.primaryColor,
              ),
            ),
          );
        }

        return Column(
          children: [
            // Indicateur de progression
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  _buildStepIndicator(0, "Localisation", _currentStep >= 0),
                  _buildStepConnector(_currentStep >= 1),
                  _buildStepIndicator(1, "Détails", _currentStep >= 1),
                  _buildStepConnector(_currentStep >= 2),
                  _buildStepIndicator(2, "Médias", _currentStep >= 2),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / _totalSteps,
                  minHeight: 6,
                  color: AppTheme.color.primaryColor,
                  backgroundColor: Colors.grey[300],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Contenu principal
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: NeverScrollableScrollPhysics(),
                children: [_buildStep1(type), _buildStep2(type), _buildStep3()],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStepIndicator(int step, String label, bool isActive) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isActive ? AppTheme.color.primaryColor : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                "${step + 1}",
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isActive ? AppTheme.color.primaryColor : Colors.grey[600],
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Vidéo (optionnel)",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.propertyVideo != null)
                Row(
                  children: [
                    Icon(Icons.videocam, color: AppTheme.color.primaryColor),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.propertyVideo!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          controller.propertyVideo = null;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),

              SizedBox(height: controller.propertyVideo != null ? 16 : 0),

              InkWell(
                onTap: _pickVideo,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.color.primaryColor.withValues(alpha: 0.5),
                      width: 1.5,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.video_call,
                        size: 42,
                        color: AppTheme.color.primaryColor,
                      ),
                      SizedBox(height: 10),
                      Text(
                        controller.propertyVideo != null
                            ? "Changer la vidéo"
                            : "Ajouter une vidéo",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.color.primaryColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Formats acceptés: MP4, MOV, MKV (max 200MB)",
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickVideo() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        final file = File(video.path);
        if (await file.exists()) {
          final size = await file.length();
          // 200MB
          if (size > 209715200) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('La vidéo dépasse 200MB.'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        }

        setState(() {
          controller.propertyVideo = video;
        });
      }
    } catch (e) {
      print('Erreur lors de la sélection de la vidéo: $e');
    }
  }

  Widget _buildStepConnector(bool isActive) {
    return Container(
      width: 30,
      height: 2,
      color: isActive ? AppTheme.color.primaryColor : Colors.grey[300],
    );
  }

  Widget _buildStep1(String? type) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Où se situe votre bien ?",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "Commençons par les informations de base sur la localisation de votre propriété.",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            SizedBox(height: 32),

            // Type de propriété
            _buildPropertyTypeSelector(type),
            SizedBox(height: 24),

            // Ville
            _buildCitySelector(),
            SizedBox(height: 24),

            // Adresse
            _buildInputField(
              label: "Adresse complète",
              hint: "Ex: Rue 12, Quartier Cocody",
              icon: Icons.location_on,
              onChanged: (value) => controller.address.value = value,
              errorText: controller.errors['address'] ?? '',
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2(String? type) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Détails de votre ${type ?? 'propriété'}",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "Ajoutez les caractéristiques principales pour attirer l'attention des acheteurs potentiels.",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),

          // Prix
          _buildInputField(
            label: "Prix (FCFA)",
            hint: "Ex: 25000000",
            icon: Icons.attach_money,
            keyboardType: TextInputType.number,
            onChanged:
                (value) => controller.price.value = double.tryParse(value),
            errorText: controller.errors['price'] ?? '',
          ),
          SizedBox(height: 24),

          // Superficie
          _buildInputField(
            label: "Superficie (m²)",
            hint: "Ex: 120",
            icon: Icons.square_foot,
            keyboardType: TextInputType.number,
            onChanged:
                (value) => controller.area.value = double.tryParse(value),
            errorText: controller.errors['area'] ?? '',
          ),
          SizedBox(height: 24),

          // Champs spécifiques selon le type
          if (type == "Maison") ..._buildMaisonFields(),
          if (type == "Appartement") ..._buildAppartementFields(),
          if (type == "Bureau") ..._buildBureauFields(),
          if (type == "Magasin") ..._buildMagasinFields(),
          if (type == "Terrain") ..._buildTerrainFields(),

          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Photos et description",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "Ajoutez des photos de qualité et une description détaillée pour mettre en valeur votre bien.",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),

          // Sélection des photos
          _buildImageSelector(),
          SizedBox(height: 32),

          // Sélection de la vidéo (optionnel)
          _buildVideoSelector(),
          SizedBox(height: 32),

          // Description
          _buildInputField(
            label: "Description détaillée",
            hint: "Décrivez les points forts de votre propriété...",
            icon: Icons.description,
            maxLines: 5,
            onChanged: (value) => controller.description.value = value,
            errorText: controller.errors['description'] ?? '',
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildImageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Photos de la propriété",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              // Affichage des images sélectionnées
              if (controller.propertyImages.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.propertyImages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(controller.propertyImages[index].path),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    controller.propertyImages.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

              SizedBox(height: controller.propertyImages.isNotEmpty ? 16 : 0),

              // Bouton pour ajouter des images
              InkWell(
                onTap: _pickImages,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.color.primaryColor.withValues(alpha: 0.5),
                      width: 1.5,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: AppTheme.color.primaryColor,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Ajouter des photos",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.color.primaryColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Formats acceptés: JPG, PNG",
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickImages() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();

      if (images.isNotEmpty) {
        final remaining = 10 - controller.propertyImages.length;
        if (remaining <= 0) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vous ne pouvez pas ajouter plus de 10 images'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        final toAdd =
            images.length > remaining ? images.sublist(0, remaining) : images;

        setState(() {
          controller.propertyImages.addAll(toAdd);
        });

        if (images.length > remaining) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Limite atteinte: maximum 10 images'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print("Erreur lors de la sélection des images: $e");
    }
  }

  List<Widget> _buildMaisonFields() {
    return [
      _buildInputField(
        label: "Nombre de chambres",
        hint: "Ex: 3",
        icon: Icons.bed,
        keyboardType: TextInputType.number,
        onChanged: (value) => controller.bedrooms.value = int.tryParse(value),
        errorText: controller.errors['bedrooms'] ?? '',
      ),
      SizedBox(height: 24),
      _buildInputField(
        label: "Nombre de salles de bain",
        hint: "Ex: 2",
        icon: Icons.bathtub,
        keyboardType: TextInputType.number,
        onChanged: (value) => controller.bathrooms.value = int.tryParse(value),
        errorText: controller.errors['bathrooms'] ?? '',
      ),
      SizedBox(height: 24),
      Text(
        "Garage",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          ChoiceChip(
            label: const Text("Oui"),
            selected: controller.isParking.value == 1,
            onSelected: (selected) {
              setState(() {
                controller.isParking.value =
                    selected ? 1 : controller.isParking.value;
              });
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text("Non"),
            selected: controller.isParking.value == 0,
            onSelected: (selected) {
              setState(() {
                controller.isParking.value =
                    selected ? 0 : controller.isParking.value;
              });
            },
          ),
        ],
      ),
      SizedBox(height: 24),
      Text(
        "Piscine",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          ChoiceChip(
            label: const Text("Oui"),
            selected: controller.isSwimmingPool.value == 1,
            onSelected: (selected) {
              setState(() {
                controller.isSwimmingPool.value =
                    selected ? 1 : controller.isSwimmingPool.value;
              });
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text("Non"),
            selected: controller.isSwimmingPool.value == 0,
            onSelected: (selected) {
              setState(() {
                controller.isSwimmingPool.value =
                    selected ? 0 : controller.isSwimmingPool.value;
              });
            },
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildAppartementFields() {
    return [
      _buildInputField(
        label: "Nombre de chambres",
        hint: "Ex: 2",
        icon: Icons.bed,
        keyboardType: TextInputType.number,
        onChanged: (value) => controller.bedrooms.value = int.tryParse(value),
        errorText: controller.errors['bedrooms'] ?? '',
      ),
      SizedBox(height: 24),
      _buildInputField(
        label: "Nombre de salles de bain",
        hint: "Ex: 1",
        icon: Icons.bathtub,
        keyboardType: TextInputType.number,
        onChanged: (value) => controller.bathrooms.value = int.tryParse(value),
        errorText: controller.errors['bathrooms'] ?? '',
      ),
    ];
  }

  List<Widget> _buildBureauFields() {
    return [
      _buildInputField(
        label: "Nombre de pièces",
        hint: "Ex: 4",
        icon: Icons.meeting_room,
        keyboardType: TextInputType.number,
        onChanged: (value) => controller.bedrooms.value = int.tryParse(value),
        errorText: controller.errors['bedrooms'] ?? '',
      ),
      SizedBox(height: 24),
      _buildDropdownField<int>(
        label: "Parking",
        selectedItem: controller.isParking.value,
        items: [1, 0],
        getItemLabel: (item) => item == 1 ? "Oui" : "Non",
        icon: Icons.local_parking,
        onChanged: (value) {
          setState(() {
            controller.isParking.value = value!;
          });
        },
      ),
    ];
  }

  List<Widget> _buildMagasinFields() {
    return [
      _buildInputField(
        label: "Nombre de pièces",
        hint: "Ex: 2",
        icon: Icons.store,
        keyboardType: TextInputType.number,
        onChanged: (value) => controller.bedrooms.value = int.tryParse(value),
        errorText: controller.errors['bedrooms'] ?? '',
      ),
    ];
  }

  List<Widget> _buildTerrainFields() {
    return [];
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    required Function(String) onChanged,
    required String errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: AppTheme.color.primaryColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.color.primaryColor,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.red, width: 1),
              ),
              errorText: errorText.isEmpty ? null : errorText,
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: maxLines > 1 ? 16 : 0,
              ),
            ),
            keyboardType: keyboardType,
            maxLines: maxLines,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? selectedItem,
    required List<T> items,
    required Function(T?) onChanged,
    required String Function(T) getItemLabel,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonFormField<T>(
            value: selectedItem,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.color.primaryColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.color.primaryColor,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
            ),
            items:
                items.map((item) {
                  return DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      getItemLabel(item),
                      style: TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
            onChanged: onChanged,
            dropdownColor: Colors.white,
            icon: Icon(
              Icons.arrow_drop_down,
              color: AppTheme.color.primaryColor,
            ),
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyTypeSelector(String? type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Type de propriété",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonFormField<PropertyType>(
            value: selectedPropertyType,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.home_work,
                color: AppTheme.color.primaryColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.color.primaryColor,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
            ),
            items:
                controller.propertyTypes.map((type) {
                  return DropdownMenuItem<PropertyType>(
                    value: type,
                    child: Text(type.propertyTypeName),
                  );
                }).toList(),
            onChanged: _onPropertyTypeChanged,
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Ville",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Obx(() {
          final cities = controller.villes.toList();
          return CitySearchDropdown(
            cities: cities,
            selectedCity: selectVilles,
            onCityChanged: (city) {
              setState(() {
                selectVilles = city;
                errorText = ''; // Réinitialiser l'erreur
                if (city != null) {
                  controller.selectVilleId.value = city.villeId.toString();
                } else {
                  controller.selectVilleId.value = '';
                }
              });
            },
            errorText: errorText,
          );
        }),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPrimaryButton(
    String label,
    VoidCallback onPressed, {
    IconData? icon,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.color.primaryColor,
        minimumSize: Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) Icon(icon, color: Colors.white),
          SizedBox(width: icon != null ? 16 : 0),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryButton(
    String label,
    VoidCallback onPressed, {
    IconData? icon,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[300],
        minimumSize: Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) Icon(icon, color: Colors.black),
          SizedBox(width: icon != null ? 16 : 0),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final isLast = _currentStep == _totalSteps - 1;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child:
                  _currentStep > 0
                      ? _buildSecondaryButton(
                        "Retour",
                        _onSecondaryPressed,
                        icon: Icons.arrow_back,
                      )
                      : SizedBox.shrink(),
            ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              child: _buildPrimaryButton(
                isLast ? "Enregistrer" : "Continuer",
                _onPrimaryPressed,
                icon: isLast ? Icons.check : Icons.arrow_forward,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onPrimaryPressed() {
    if (_currentStep == 0) {
      _validateStep1();
    } else if (_currentStep == 1) {
      _validateStep2();
    } else {
      _validateStep3();
    }
  }

  void _onSecondaryPressed() {
    _previousStep();
  }

  void _onPropertyTypeChanged(PropertyType? value) {
    setState(() {
      selectedPropertyType = value;
      controller.selectedType.value = value?.propertyTypeId.toString() ?? '';
      final name = value?.propertyTypeName;
      if (name != "Maison" && name != "Appartement") {
        controller.bedrooms.value = null;
        controller.bathrooms.value = null;
      }
      if (name == "Maison" || name == "Appartement") {
        controller.isParking.value = controller.isParking.value;
        controller.isSwimmingPool.value = controller.isSwimmingPool.value;
      } else {
        controller.isParking.value = 0;
        controller.isSwimmingPool.value = 0;
      }
    });
  }
}
