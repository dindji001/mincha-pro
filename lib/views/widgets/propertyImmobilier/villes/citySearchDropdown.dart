import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../../../models/ville/villeModale.dart';

class CitySearchDropdown extends StatefulWidget {
  final List<Ville> cities; // Liste des villes
  final Ville? selectedCity; // Ville sélectionnée
  final Function(Ville?) onCityChanged; // Fonction callback pour la sélection
  final String errorText; // Texte d'erreur

  const CitySearchDropdown({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onCityChanged,
    required this.errorText,
  });

  @override
  State<CitySearchDropdown> createState() => _CitySearchDropdownState();
}

class _CitySearchDropdownState extends State<CitySearchDropdown> {
  // Ajout d'un contrôleur de texte
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.selectedCity?.villeName ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant CitySearchDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldId = oldWidget.selectedCity?.villeId;
    final newId = widget.selectedCity?.villeId;

    if (oldId != newId && widget.selectedCity != null) {
      _textController.text = widget.selectedCity!.villeName;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sélectionnez une Ville',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        TypeAheadFormField<Ville>(
          textFieldConfiguration: TextFieldConfiguration(
            controller: _textController,
            decoration: InputDecoration(
              hintText: 'Rechercher une ville',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              errorText: widget.errorText.isEmpty ? null : widget.errorText,
              prefixIcon: Icon(Icons.location_city),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          suggestionsCallback: (pattern) {
            return widget.cities.where((city) {
              return city.villeName.toLowerCase().contains(
                pattern.toLowerCase(),
              );
            }).toList();
          },
          itemBuilder: (context, Ville suggestion) {
            return ListTile(title: Text(suggestion.villeName));
          },
          onSuggestionSelected: (Ville suggestion) {
            _textController.text = suggestion.villeName;
            widget.onCityChanged(suggestion);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez sélectionner une ville';
            }
            return null;
          },
          getImmediateSuggestions: true,
          hideOnEmpty: false,
          debounceDuration: Duration(milliseconds: 300),
        ),
      ],
    );
  }
}
