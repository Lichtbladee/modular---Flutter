import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class RegisterRepository {
  Future<void> register({
    required String email,
    required String password,
    required String firstname,
    required String lastname,
    String? referralCode,
  }) async {
    final payload = {
      "email": email,
      "password": password,
      "firstName": firstname,
      "lastName": lastname,
      if (referralCode != null) "referralCode": referralCode,
    };

    try {
      print("📤 Sending registration payload: $payload");

      final response = await DioClient.dio.post(
        "/users/register",
        data: payload,
      );

      print("✅ Server response: ${response.statusCode} → ${response.data}");

      if (response.statusCode != 201) {
        throw Exception("Registration failed");
      }
    } on DioError catch (e) {
      print("❌ DioError during registration");
      print("➡️ Request data: $payload");
      print("➡️ Response status: ${e.response?.statusCode}");
      print("➡️ Response data: ${e.response?.data}");
      print("➡️ Error message: ${e.message}");

      final message = e.response?.data["message"] ?? "Registration error";
      throw Exception(message);
    }
  }
}

