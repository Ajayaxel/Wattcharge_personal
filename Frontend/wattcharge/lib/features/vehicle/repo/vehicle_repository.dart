import 'dart:convert';
import 'package:wattcharge/core/api/api_client.dart';
import 'package:wattcharge/core/api/api_constants.dart';
import '../model/vehicle_model.dart';

class VehicleRepository {
  final ApiClient _apiClient;

  VehicleRepository(this._apiClient);

  /// Fetches brand list metadata from backend database.
  Future<List<Map<String, String>>> getBrands() async {
    final response = await _apiClient.get('${ApiConstants.vehicles}/brands');
    final responseData = response.data;

    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final List<dynamic> payloadList = dataMap['data'] as List<dynamic>? ?? [];
    return payloadList.map((item) => {
      'name': (item['name'] as String? ?? ''),
      'logoUrl': (item['logoUrl'] as String? ?? ''),
    }).toList();
  }

  /// Fetches vehicles from the backend database with dynamic filtering.
  Future<List<VehicleModel>> getVehicles({
    String? brand,
    String? type,
    String? search,
  }) async {
    final Map<String, dynamic> queryParameters = {};
    
    if (brand != null && brand.isNotEmpty) {
      queryParameters['brand'] = brand;
    }
    if (type != null && type.isNotEmpty) {
      queryParameters['type'] = type;
    }
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    final response = await _apiClient.get(
      ApiConstants.vehicles,
      queryParameters: queryParameters,
    );

    final responseData = response.data;
    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final List<dynamic> payloadList = dataMap['data'] as List<dynamic>? ?? [];
    return payloadList.map((item) => VehicleModel.fromJson(item)).toList();
  }
}
