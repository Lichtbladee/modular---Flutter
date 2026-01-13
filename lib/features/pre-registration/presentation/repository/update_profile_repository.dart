import 'dart:io' show File;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:my_app/core/network/dio_client.dart';
import 'package:my_app/core/utils/users_info.dart';

class UpdateProfileRepository {
  final Dio _dio = DioClient.dio;

  /// 🔹 Update basic info (name, email, gender, etc.)
  Future<void> updateBasicInfo({
    required String firstName,
    required String lastName,
    String? middleName,
    String? suffix,
    required String email,
    String? mobileNumber,
    String? birthDate,
    String? gender,
    String? headline,
    String? aboutMe,
  }) async {
    final response = await _dio.put(
      "/users/profile",
      data: {
        "firstName": firstName,
        "lastName": lastName,
        "middleName": middleName,
        "suffix": suffix,
        "email": email,
        "mobileNumber": mobileNumber,
        "birthDate": birthDate,
        "gender": gender,
        "headline": headline,
        "aboutme": aboutMe,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
          "Failed to update profile info: ${response.statusMessage}");
    }
  }

  /// 🔹 Upload profile & cover photo only
  Future<void> uploadPhotos({
    XFile? profileFile,
    XFile? coverFile,
  }) async {
    FormData formData = FormData();

    if (profileFile != null) {
      if (kIsWeb) {
        formData.files.add(MapEntry(
          "photo",
          MultipartFile.fromBytes(
            await profileFile.readAsBytes(),
            filename: "profile.jpg",
          ),
        ));
      } else {
        formData.files.add(MapEntry(
          "photo",
          await MultipartFile.fromFile(
            profileFile.path,
            filename: "profile.jpg",
          ),
        ));
      }
    }

    if (coverFile != null) {
      if (kIsWeb) {
        formData.files.add(MapEntry(
          "coverPhoto",
          MultipartFile.fromBytes(
            await coverFile.readAsBytes(),
            filename: "cover.jpg",
          ),
        ));
      } else {
        formData.files.add(MapEntry(
          "coverPhoto",
          await MultipartFile.fromFile(
            coverFile.path,
            filename: "cover.jpg",
          ),
        ));
      }
    }

    final response = await _dio.put(
      "/users/profile",
      data: formData,
      options: Options(contentType: "multipart/form-data"),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to upload photos: ${response.statusMessage}");
    }
  }

  /// 🔹 Combined function (info + images in one call)
  Future<void> updateFullProfile({
    required String firstName,
    required String lastName,
    required String email,
    String? middleName,
    String? suffix,
    String? mobileNumber,
    String? birthDate,
    String? gender,
    String? headline,
    String? aboutMe,
    XFile? profileFile,
    XFile? coverFile,
  }) async {
    FormData formData = FormData.fromMap({
      "firstName": firstName,
      "lastName": lastName,
      "middleName": middleName,
      "suffix": suffix,
      "email": email,
      "mobileNumber": mobileNumber,
      "birthDate": birthDate,
      "gender": gender,
      "headline": headline,
      "aboutme": aboutMe,
    });

    if (profileFile != null) {
      if (kIsWeb) {
        formData.files.add(MapEntry(
          "photo",
          MultipartFile.fromBytes(
            await profileFile.readAsBytes(),
            filename: "profile.jpg",
          ),
        ));
      } else {
        formData.files.add(MapEntry(
          "photo",
          await MultipartFile.fromFile(
            profileFile.path,
            filename: "profile.jpg",
          ),
        ));
      }
    }

    if (coverFile != null) {
      if (kIsWeb) {
        formData.files.add(MapEntry(
          "coverPhoto",
          MultipartFile.fromBytes(
            await coverFile.readAsBytes(),
            filename: "cover.jpg",
          ),
        ));
      } else {
        formData.files.add(MapEntry(
          "coverPhoto",
          await MultipartFile.fromFile(
            coverFile.path,
            filename: "cover.jpg",
          ),
        ));
      }
    }

    final response = await _dio.put(
      "/users/profile",
      data: formData,
      options: Options(contentType: "multipart/form-data"),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update profile: ${response.statusMessage}");
    }
  }

  /// 🔹 Fetch the latest logged-in user and update UserSession
  Future<void> fetchCurrentUser() async {
    final response = await _dio.get("/users/me");
    print("🌐 /users/me raw response: ${response.data}");

    if (response.statusCode == 200) {
      // ✅ unwrap "profile" key kung meron
      final data = response.data["profile"] ?? response.data;
      final updatedUser = UsersInfo.fromJson(data);

      UserSession().setUser(updatedUser);
      print("✅ UserSession updated after fetchCurrentUser");
    } else {
      throw Exception("Failed to fetch user: ${response.statusMessage}");
    }
  }
}
