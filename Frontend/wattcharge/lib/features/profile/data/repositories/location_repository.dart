import 'dart:convert';
import 'package:wattcharge/core/api/api_client.dart';
import 'package:wattcharge/core/api/api_constants.dart';
import 'package:wattcharge/features/profile/data/models/address_model.dart';

class LocationRepository {
  final ApiClient _apiClient;

  LocationRepository(this._apiClient);

  /// Fetches the user's active locations.
  Future<List<AddressItem>> getLocations() async {
    final response = await _apiClient.get(ApiConstants.locations);
    final responseData = response.data;
    
    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final List<dynamic> payloadList = dataMap['data'] as List<dynamic>? ?? [];
    return payloadList.map((item) => AddressItem.fromJson(item)).toList();
  }

  /// Adds a new location for the user.
  Future<AddressItem> addLocation(AddressItem item) async {
    final response = await _apiClient.post(
      ApiConstants.locations,
      data: item.toJson(),
    );

    final responseData = response.data;
    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final payload = dataMap['data'];
    return AddressItem.fromJson(payload);
  }

  /// Deletes a location by its ID.
  Future<void> deleteLocation(String id) async {
    await _apiClient.delete('${ApiConstants.locations}/$id');
  }
}
