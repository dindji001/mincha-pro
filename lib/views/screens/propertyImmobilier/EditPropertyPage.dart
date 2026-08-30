import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/property/property.dart';
import '../../../models/propertyType/propertyTypeModel.dart';
import '../../../models/ville/villeModale.dart';
import '../../../models/level/levelModel.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';

class EditPropertyPage extends StatefulWidget {
  final Property property;

  const EditPropertyPage({super.key, required this.property});

  @override
  State<EditPropertyPage> createState() => _EditPropertyPageState();
}

class _EditPropertyPageState extends State<EditPropertyPage> {
  final _formKey = GlobalKey<FormState>();
  final propertyVM = Get.find<PropertyViewModel>();

  late TextEditingController _priceController;
  late TextEditingController _areaController;
  late TextEditingController _addressController;
  late TextEditingController _descriptionController;
  late TextEditingController _bedroomController;
  late TextEditingController _bathroomController;
  late TextEditingController _livingRoomController;
  late TextEditingController _garageController;

  PropertyType? _selectedType;
  Ville? _selectedVille;
  Level? _selectedLevel;
  bool _piscine = false;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.property.propertyPrice.toString(),
    );
    _areaController = TextEditingController(
      text: widget.property.propertyArea.toString(),
    );
    _addressController = TextEditingController(
      text: widget.property.propertyAddress ?? "",
    );
    _descriptionController = TextEditingController(
      text: widget.property.propertyDescription ?? "",
    );
    _bedroomController = TextEditingController(
      text: (widget.property.bedroom ?? 0).toString(),
    );
    _bathroomController = TextEditingController(
      text: (widget.property.bathroom ?? 0).toString(),
    );
    _livingRoomController = TextEditingController(
      text: (widget.property.livingRoom ?? 0).toString(),
    );
    _garageController = TextEditingController(
      text: widget.property.garagePlace.toString(),
    );
    _piscine = widget.property.piscine;

    _initializeData();
  }

  Future<void> _initializeData() async {
    final prefs = await SharedPreferences.getInstance();
    final token =
        prefs.getString('accountToken') ?? prefs.getString('userToken') ?? '';

    await propertyVM.loadPropertyTypes(token);
    await propertyVM.loadVilles(token);
    await propertyVM.loadPropertyLevels(token);

    setState(() {
      if (propertyVM.propertyTypes.isNotEmpty) {
        _selectedType = propertyVM.propertyTypes.firstWhereOrNull(
          (t) => t.propertyTypeId == widget.property.propertyTypeID,
        );
      }
      if (propertyVM.villes.isNotEmpty) {
        _selectedVille = propertyVM.villes.firstWhereOrNull(
          (v) =>
              v.villeId.toString() ==
              widget.property.propertyLocation.toString(),
        );
      }
      if (propertyVM.propertyLevels.isNotEmpty) {
        _selectedLevel = propertyVM.propertyLevels.firstWhereOrNull(
          (l) => l.levelId == widget.property.propertyLevel,
        );
      }
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _bedroomController.dispose();
    _bathroomController.dispose();
    _livingRoomController.dispose();
    _garageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le bien"),
        backgroundColor: AppTheme.color.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Obx(
        () =>
            propertyVM.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDropdown<PropertyType>(
                          label: "Type de bien",
                          value: _selectedType,
                          items: propertyVM.propertyTypes,
                          itemLabel: (t) => t.propertyTypeName,
                          onChanged:
                              (val) => setState(() => _selectedType = val),
                        ),
                        const SizedBox(height: 16),
                        _buildDropdown<Ville>(
                          label: "Ville",
                          value: _selectedVille,
                          items: propertyVM.villes,
                          itemLabel: (v) => v.villeName,
                          onChanged:
                              (val) => setState(() => _selectedVille = val),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          _priceController,
                          "Prix (FCFA)",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(_addressController, "Adresse exacte"),
                        const SizedBox(height: 16),
                        _buildTextField(
                          _descriptionController,
                          "Description du bien",
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          _areaController,
                          "Surface (m²)",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          _bedroomController,
                          "Chambres",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          _bathroomController,
                          "Salles de bain",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: const Text("Piscine"),
                          value: _piscine,
                          activeColor: AppTheme.color.primaryColor,
                          onChanged: (val) => setState(() => _piscine = val),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.color.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Enregistrer les modifications",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: (val) => (val == null || val.isEmpty) ? "Champ requis" : null,
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items:
          items
              .map(
                (item) =>
                    DropdownMenuItem(value: item, child: Text(itemLabel(item))),
              )
              .toList(),
      onChanged: onChanged,
      validator: (val) => val == null ? "Sélection requise" : null,
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    final token =
        prefs.getString('accountToken') ?? prefs.getString('userToken') ?? '';

    final data = {
      'propertyTypeID': _selectedType?.propertyTypeId,
      'propertyLocation': _selectedVille?.villeId,
      'propertyPrice': double.tryParse(_priceController.text) ?? 0,
      'propertyArea': double.tryParse(_areaController.text) ?? 0,
      'bedroom': int.tryParse(_bedroomController.text) ?? 0,
      'bathroom': int.tryParse(_bathroomController.text) ?? 0,
      'piscine': _piscine ? 1 : 0,
      'propertyAddress': _addressController.text,
      'propertyDescription': _descriptionController.text,
      'garagePlace': int.tryParse(_garageController.text) ?? 0,
      'livingRoom': int.tryParse(_livingRoomController.text) ?? 0,
      'propertyLevel': _selectedLevel?.levelId,
    };

    final success = await propertyVM.updatePropertyApi(
      widget.property.propertyId,
      data,
      token,
    );
    if (success) {
      Get.back();
    }
  }
}
