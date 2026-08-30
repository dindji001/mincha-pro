import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ServicePropertyCreation {
  /// Compresser une image avant l'upload
  static Future<File> _compressImage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return file;

      // Redimensionner si trop large (max 1200px)
      if (image.width > 1200) {
        image = img.copyResize(image, width: 1200);
      }

      // Compresser en JPEG avec une qualité de 80%
      final compressedBytes = img.encodeJpg(image, quality: 80);

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(compressedBytes);

      print(
        'Image compressée: ${file.lengthSync()} -> ${tempFile.lengthSync()} bytes',
      );
      return tempFile;
    } catch (e) {
      print('Erreur lors de la compression: $e');
      return file;
    }
  }

  static Future<Map<String, dynamic>> createProperty({
    required String userToken,
    required int propertyTypeId,
    required int selectedLevel,
    required int propertyLocation,
    required String address,
    required double area,
    required double price,
    required String description,
    required int bedrooms,
    required int bathrooms,
    required int livingRoom,
    required int parkingPlaces,
    required int isSwimmingPool,
    required List<String> imagePaths,
  }) async {
    final url = Uri.parse('${Config.apiUrl}${Endpoints.createProperty}');

    try {
      var request = http.MultipartRequest('POST', url);

      // Ajouter les headers
      request.headers.addAll({
        'Authorization': 'Bearer $userToken',
        'x-access-token': userToken,
        'Accept': 'application/json',
      });

      // Ajouter les champs texte
      request.fields['propertyTypeID'] = propertyTypeId.toString();
      request.fields['propertyLevel'] = selectedLevel.toString();
      request.fields['propertyLocation'] = propertyLocation.toString();
      request.fields['propertyAddress'] = address;
      request.fields['propertyArea'] = area.toString();
      request.fields['propertyPrice'] = price.toString();
      request.fields['propertyDescription'] = description;
      request.fields['bedroom'] = bedrooms.toString();
      request.fields['bathroom'] = bathrooms.toString();
      request.fields['livingRoom'] = livingRoom.toString();
      request.fields['garagePlace'] = parkingPlaces.toString();
      request.fields['piscine'] = isSwimmingPool.toString();

      // Ajouter les images (AVEC COMPRESSION)
      for (int i = 0; i < imagePaths.length; i++) {
        File file = File(imagePaths[i]);
        if (await file.exists()) {
          // Compresser l'image si elle fait plus de 1Mo
          if (await file.length() > 1024 * 1024) {
            file = await _compressImage(file);
          }

          request.files.add(
            await http.MultipartFile.fromPath(
              'property_photo[]', // Correspondance avec le backend Laravel
              file.path,
              contentType: MediaType('image', 'jpeg'),
            ),
          );
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decodedBody = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Propriété créée avec succès',
          'data': decodedBody,
        };
      } else {
        String message = 'Erreur lors de la création';
        dynamic errorData;
        try {
          errorData = jsonDecode(response.body);
          if (errorData is Map && errorData.containsKey('message')) {
            message = errorData['message'];
          }
        } catch (_) {}

        return {'success': false, 'message': message, 'data': errorData};
      }
    } catch (e) {
      print('Exception in createProperty: $e');
      return {'success': false, 'message': e.toString()};
    }
  }
}
