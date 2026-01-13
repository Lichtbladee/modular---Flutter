import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class ProfileRepository {
  final Dio _dio = DioClient.dio;

  /// ✅ Update About Me
  Future<void> updateAboutMe(String aboutMe) async {
    final response = await _dio.put(
      "/users/edit/forms",
      data: {"aboutme": aboutMe},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update About Me: ${response.statusMessage}");
    }
  }

  // update headline
}
