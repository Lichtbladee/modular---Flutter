import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class AddressRepository {
  final Dio _dio = DioClient.dio;

  /// ✅ Add new address
  Future<void> addAddress({
    required String addressType,
    required String blkLotNumber,
    required String streetName,
    required String cityId,
    required String barangayId,
    required String zipCode,
    required String displayAddress,
  }) async {
    final response = await _dio.post(
      "/users/addresses",
      data: {
        "addressType": addressType,
        "blkLotNumber": blkLotNumber,
        "streetName": streetName,
        "cityId": cityId,
        "barangayId": barangayId,
        "zipCode": zipCode,
        "displayAddress": displayAddress,
      },
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Failed to add address: ${response.statusMessage}");
    }
  }

  /// ✅ Get addresses
  Future<List<Map<String, dynamic>>> getAddresses() async {
    final response = await _dio.get("/users/addresses");
    if (response.statusCode == 200) {
      final data = response.data['addresses'] as List;
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception("Failed to fetch addresses");
    }
  }

  /// ✅ Update address
  Future<void> updateAddress(String addressId, Map<String, dynamic> updates) async {
    final response = await _dio.put("/users/addresses/$addressId", data: updates);
    if (response.statusCode != 200) {
      throw Exception("Failed to update address");
    }
  }

  /// ✅ Delete address
  Future<void> deleteAddress(String addressId) async {
    final response = await _dio.delete("/users/addresses/$addressId");
    if (response.statusCode != 200) {
      throw Exception("Failed to delete address");
    }
  }
}
