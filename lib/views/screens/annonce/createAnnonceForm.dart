import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../models/property/property.dart';
import '../../../services/annoncement/createAnnouncementService.dart';
import '../../../services/annoncement/annoncementService.dart';
import '../../../viewModels/annoncement/annoncementViewModel.dart';
import '../../../utils/appTheme.dart';

class CreateAnnouncementForm extends StatefulWidget {
  final Property property;
  final String userToken;
  final String accountToken;

  const CreateAnnouncementForm({
    super.key,
    required this.property,
    required this.userToken,
    required this.accountToken,
  });

  @override
  _CreateAnnouncementFormState createState() => _CreateAnnouncementFormState();
}

class _CreateAnnouncementFormState extends State<CreateAnnouncementForm> {
  final _formKey = GlobalKey<FormState>();
  late String description;
  String? selectedAnnouncementTypeId;
  late double price;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Initialiser le prix avec celui de la propriété
    price = widget.property.propertyPrice;
    // Récupérer les types d'annonces au démarrage avec le token
    final announcementViewModel = Get.find<AnnouncementViewModel>();
    announcementViewModel.fetchAnnouncementTypes(widget.userToken);

    // Log pour vérifier le token
    log("accountToken dans createAnnonceForm: ${widget.accountToken}");
  }

  @override
  Widget build(BuildContext context) {
    // Récupérer le ViewModel avec GetX
    final announcementViewModel = Get.find<AnnouncementViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Créer une annonce",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Afficher un message d'erreur si nécessaire
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),

              // ID de la propriété (readonly)
              _buildReadOnlyField(
                label: "ID de la propriété",
                initialValue: widget.property.propertyId.toString(),
              ),
              const SizedBox(height: 16),

              // Type de propriété (readonly)
              _buildReadOnlyField(
                label: "Type de propriété",
                initialValue:
                    widget.property.propertyType?.propertyTypeName ??
                    "Non spécifié",
              ),
              const SizedBox(height: 16),

              // Localisation (readonly)
              _buildReadOnlyField(
                label: "Localisation",
                initialValue:
                    widget.property.ville?.villeName ?? "Non spécifiée",
              ),
              const SizedBox(height: 16),

              // Prix
              _buildTextField(
                label: "Prix",
                initialValue: price.toString(),
                keyboardType: TextInputType.number,
                onSaved: (value) => price = double.parse(value!),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le prix est obligatoire';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  if (double.parse(value) <= 0) {
                    return 'Le prix doit être supérieur à 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description field
              _buildTextField(
                label: "Description",
                maxLines: 5,
                onSaved: (value) => description = value!,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La description est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Observer les types d'annonces via GetX
              GetX<AnnouncementViewModel>(
                builder: (controller) {
                  if (controller.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.errorMessage != null) {
                    return Center(
                      child: Text(
                        controller.errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final announcementTypes = controller.announcementTypes;
                  if (announcementTypes.isEmpty) {
                    return const Center(
                      child: Text("Aucun type d'annonce disponible"),
                    );
                  }

                  // Initialiser le type d'annonce sélectionné si ce n'est pas déjà fait
                  selectedAnnouncementTypeId ??=
                      announcementTypes.first.announcementTypeId.toString();

                  return _buildDropdownField(
                    label: "Type d'annonce",
                    value: selectedAnnouncementTypeId,
                    items:
                        announcementTypes
                            .map(
                              (type) => {
                                'value': type.announcementTypeId.toString(),
                                'label': type.announcementTypeName,
                              },
                            )
                            .toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedAnnouncementTypeId = newValue;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 20),

              // Submit button
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String initialValue,
  }) {
    return TextFormField(
      initialValue: initialValue,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[200],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    String? initialValue,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    required FormFieldValidator<String> validator,
    required FormFieldSetter<String> onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: validator,
      onSaved: onSaved,
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<Map<String, String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items:
          items.map((item) {
            return DropdownMenuItem<String>(
              value: item['value'],
              child: Text(item['label']!),
            );
          }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Le type d'annonce est obligatoire";
        }
        return null;
      },
    );
  }

  // Bouton de soumission
  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _submitForm,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.color.primaryColor,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Text(
        "Créer l'annonce",
        style: TextStyle(fontSize: 16, color: Colors.white),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        // Vérifier que la propriété est approuvée
        if (!widget.property.propertyApproved) {
          setState(() {
            _errorMessage =
                "Cette propriété n'est pas approuvée. Vous ne pouvez pas créer d'annonce.";
            _isLoading = false;
          });
          return;
        }

        // Vérifier que le token est présent
        if (widget.accountToken.isEmpty) {
          setState(() {
            _errorMessage =
                "Token d'authentification manquant. Veuillez vous reconnecter.";
            _isLoading = false;
          });
          return;
        }

        // Pré-vérification: empêcher les doublons d'annonces pour le même bien
        final existing = await AnnouncementService.getMyAnnouncements(
          widget.accountToken,
        );
        final propertyId = widget.property.propertyId;
        final alreadyAnnounced = existing.any(
          (a) =>
              (a.property.propertyId == propertyId) ||
              (a.announcementProperty == propertyId),
        );
        if (alreadyAnnounced) {
          setState(() {
            _isLoading = false;
          });
          Get.snackbar(
            "Annonce existante",
            "Une annonce existe déjà pour ce bien. Consultez vos annonces.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          return;
        }

        log(
          "Création d'annonce avec token (premiers caractères): ${widget.accountToken.length > 10 ? '${widget.accountToken.substring(0, 10)}...' : widget.accountToken}",
        );

        if (selectedAnnouncementTypeId == null) {
          setState(() {
            _errorMessage = "Veuillez sélectionner un type d'annonce.";
            _isLoading = false;
          });
          return;
        }

        // Appeler le service pour créer l'annonce
        final result = await CreateAnnouncementService.createAnnouncement(
          accountToken: widget.accountToken,
          announcementTypeID: int.parse(selectedAnnouncementTypeId!),
          propertyPrice: price,
          propertyDescription: description,
          announcementProperty: widget.property.propertyId,
        );

        // Afficher un message de succès et retourner à la page précédente
        Get.back();
        Get.snackbar(
          "Succès",
          "Annonce créée avec succès !",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // Rafraîchir la liste des annonces
        Get.toNamed('/announcements');
      } catch (e) {
        log("Erreur lors de la création de l'annonce: $e");
        setState(() {
          // Extraire le message proprement de l'exception
          String msg = e.toString();
          if (msg.startsWith("Exception: ")) {
            msg = msg.substring(11);
          }
          _errorMessage = msg;
          _isLoading = false;
        });
        final msg = e.toString();
        if (msg.contains("existe")) {
          Get.snackbar(
            "Annonce existante",
            "Une annonce existe déjà pour cette propriété",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
          Get.toNamed('/announcements');
        }
      }
    }
  }
}
