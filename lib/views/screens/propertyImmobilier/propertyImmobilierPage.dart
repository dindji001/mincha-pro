import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:minchapro/services/propertyType/propertyTypeService.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/appTheme.dart';
import 'package:minchapro/viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';
import 'package:minchapro/views/screens/propertyImmobilier/detailPropertyImmobilerPage.dart';
import 'package:minchapro/views/screens/propertyImmobilier/registerPropertyImmobilier.dart';
import 'package:minchapro/views/widgets/propertyImmobilier/propertyWidget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:minchapro/models/property/property.dart';
import 'package:minchapro/views/screens/auth/authPage.dart';

class PropertyPage extends StatefulWidget {
  final String userToken;
  const PropertyPage({super.key, required this.userToken});

  @override
  _PropertyPageState createState() => _PropertyPageState();
}

class _PropertyPageState extends State<PropertyPage> {
  final PropertyViewModel _propertyViewModel = Get.find<PropertyViewModel>();
  String? _token;
  String? _accountToken;
  String _selectedType = "Tous";
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isDisposed) return;
      _loadTokenAndProperties();
    });
  }

  Future<void> _loadTokenAndProperties() async {
    if (_isDisposed) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (_isDisposed) return;

      final userToken = prefs.getString('userToken');
      final accountToken = prefs.getString('accountToken');

      if (!mounted || _isDisposed) return;

      setState(() {
        _token = userToken;
        _accountToken = accountToken;
      });

      log("userToken dans propertyImmobilierPage: $userToken");
      log("accountToken dans propertyImmobilierPage: $accountToken");

      final effectiveToken =
          (accountToken != null && accountToken.isNotEmpty)
              ? accountToken
              : userToken;

      if (effectiveToken == null || effectiveToken.isEmpty) {
        if (!mounted || _isDisposed) return;
        Get.offAll(() => AuthPage());
        return;
      }

      await _propertyViewModel.loadPropertyTypes(effectiveToken);
      log(
        "Types de propriétés chargés: ${_propertyViewModel.propertyTypes.length}",
      );

      await _propertyViewModel.loadProperties(effectiveToken);
      log("Propriétés chargées: ${_propertyViewModel.properties.length}");
    } catch (e) {
      if (!_isDisposed) {
        log("Erreur lors du chargement des données: $e");
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Biens Immobiliers'),
        backgroundColor: AppTheme.color.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Section des filtres de type de propriété
          _buildPropertyTypeFilters(),

          // Liste des propriétés filtrées
          Expanded(child: _buildFilteredPropertyList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Récupérer le type de propriété actuellement sélectionné
          String selectedType = _selectedType;
          // Si "Tous" est sélectionné, utiliser le premier type disponible comme valeur par défaut
          if (selectedType == "Tous" &&
              _propertyViewModel.propertyTypes.isNotEmpty) {
            selectedType =
                _propertyViewModel.propertyTypes.first.propertyTypeName;
          }

          // Récupérer le token effectif (accountToken s'il existe, sinon userToken)
          final effectiveToken =
              (_accountToken != null && _accountToken!.isNotEmpty)
                  ? _accountToken
                  : _token;

          // Passer le type sélectionné à la page d'enregistrement
          Get.to(
            () => RegisterPropertyPage(
              propertyTypeName: selectedType,
              accountToken: effectiveToken ?? '',
            ),
          );
        },
        backgroundColor: AppTheme.color.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPropertyTypeFilters() {
    return Obx(() {
      if (_propertyViewModel.isLoading.value) {
        return const SizedBox(
          height: 60,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      // Créer la liste des types avec "Tous" en premier
      final List<String> types = ["Tous"];
      types.addAll(
        _propertyViewModel.propertyTypes
            .map((type) => type.propertyTypeName)
            .toList(),
      );

      return Container(
        height: 60,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: types.length,
          itemBuilder: (context, index) {
            final type = types[index];
            final isSelected = type == _selectedType;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                selected: isSelected,
                label: Text(type),
                onSelected: (selected) {
                  setState(() {
                    _selectedType = type;
                  });
                },
                backgroundColor: Colors.grey[200],
                selectedColor: AppTheme.color.primaryColor.withOpacity(0.2),
                checkmarkColor: AppTheme.color.primaryColor,
                labelStyle: TextStyle(
                  color:
                      isSelected ? AppTheme.color.primaryColor : Colors.black,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color:
                        isSelected
                            ? AppTheme.color.primaryColor
                            : Colors.transparent,
                    width: 1,
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildFilteredPropertyList() {
    return Obx(() {
      if (_propertyViewModel.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (_propertyViewModel.errorMessage.value.isNotEmpty) {
        return Center(
          child: Text(
            _propertyViewModel.errorMessage.value,
            style: const TextStyle(color: Colors.red),
          ),
        );
      }

      // Filtrer les propriétés par type
      final List<Property> filteredProperties;
      if (_selectedType == "Tous") {
        filteredProperties = _propertyViewModel.properties;
      } else {
        filteredProperties =
            _propertyViewModel.properties
                .where(
                  (property) =>
                      property.propertyType != null &&
                      property.propertyType!.propertyTypeName == _selectedType,
                )
                .toList();
      }

      if (filteredProperties.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.home_work, size: 70, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                _selectedType == "Tous"
                    ? 'Aucun bien immobilier trouvé'
                    : 'Aucun bien de type $_selectedType trouvé',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Get.to(
                    () => RegisterPropertyPage(
                      propertyTypeName:
                          _selectedType == "Tous" &&
                                  _propertyViewModel.propertyTypes.isNotEmpty
                              ? _propertyViewModel
                                  .propertyTypes
                                  .first
                                  .propertyTypeName
                              : _selectedType,
                      accountToken: _accountToken ?? '',
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: Text(
                  'Ajouter un bien ${_selectedType == "Tous" ? "" : "de type $_selectedType"}',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredProperties.length,
        itemBuilder: (context, index) {
          final property = filteredProperties[index];
          return PropertyCard(
            property: property,
            onTap: () {
              Get.to(
                () => DetailPropertyPage(
                  property: property,
                  userToken: _token ?? '',
                  accountToken: _accountToken ?? '',
                ),
              );
            },
          );
        },
      );
    });
  }
}
