import 'package:get/get.dart';

import '../../services/propertyType/propertyTypeService.dart';

class PropertyTypeViewModel extends GetxController {
  var propertyTypes = <Map<String, dynamic>>[].obs;

  var isLoading = false.obs;

  var errorMessage = ''.obs;

  Future<void> fetchPropertyTypes(String userToken) async {
    try {
      isLoading.value = true; 
      errorMessage.value = ''; 
      final types = await ServicePropertyType.getPropertyTypes(userToken);

      propertyTypes.value = types;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false; 
    }
  }
}
