import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/doctypeModel/doctypeModel.dart';
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class DocTypeService {
  final String baseUrl;

  DocTypeService() : baseUrl = Config.apiUrl;

  Future<List<DocType>> getDocTypes() async {
    try {
      final url = Uri.parse('$baseUrl${Endpoints.docType}');
      print("Chargement des types de documents depuis: $url");
      
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        
        // Vérifier la structure de la réponse
        if (jsonData is Map && jsonData.containsKey('docType')) {
          // Si la réponse contient une clé 'docType'
          final docTypeList = jsonData['docType'] as List;
          return docTypeList.map((item) => DocType.fromJson(item)).toList();
        } else if (jsonData is List) {
          // Si la réponse est directement une liste
          return jsonData.map((item) => DocType.fromJson(item)).toList();
        } else if (jsonData is Map && jsonData.containsKey('data') && jsonData['data'] is Map && (jsonData['data'] as Map).containsKey('docType')) {
          final docTypeList = (jsonData['data']['docType'] as List);
          return docTypeList.map((item) => DocType.fromJson(item)).toList();
        } else {
          // Afficher la structure de la réponse pour le débogage
          print("Structure de la réponse: ${jsonData.runtimeType}");
          print("Contenu de la réponse: $jsonData");
          return _fallbackDocTypes();
        }
      } else {
        print("Erreur HTTP: ${response.statusCode}, ${response.body}");
        return _fallbackDocTypes();
      }
    } catch (e) {
      print("Exception lors du chargement des types de documents: $e");
      return _fallbackDocTypes();
    }
  }
  
  List<DocType> _fallbackDocTypes() {
    print("Utilisation de la liste de secours des types de documents");
    return [
      DocType(accountDocTypeId: 1, accountDocTypeName: 'Carte Nationale d’Identité'),
      DocType(accountDocTypeId: 2, accountDocTypeName: 'Passeport'),
      DocType(accountDocTypeId: 3, accountDocTypeName: 'Permis de conduire'),
    ];
  }
}
