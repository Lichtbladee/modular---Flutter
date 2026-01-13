import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class UserRepository {
  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await DioClient.dio.get("/users/me");

      if (response.statusCode == 200) {
        return response.data["profile"];
      } else {
        throw Exception("Failed to fetch user profile");
      }
    } on DioError catch (e) {
      final message = e.response?.data["message"] ?? "Fetch error";
      throw Exception(message);
    }
  }
}
