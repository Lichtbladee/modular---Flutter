import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class ExperienceRepository {
  final Dio _dio = DioClient.dio;

  /// ✅ Add new experience
  Future<void> addExperience({
    required String companyName,
    required String position,
    required String description,
    required String workPlace,
    required String startDate,
    dynamic endDate, // string or "Present"
    List<File>? proofFiles, // for mobile/desktop
    List<Uint8List>? proofBytes, // for web
    List<String>? proofFileNames, // for web
  }) async {
    try {
      final formData = FormData.fromMap({
        "companyName": companyName,
        "position": position,
        "description": description,
        "workPlace": workPlace,
        "startDate": startDate,
        "endDate": endDate,
      });

      // 📤 Handle multi-file upload
      if (kIsWeb) {
        if (proofBytes != null && proofFileNames != null) {
          for (int i = 0; i < proofBytes.length; i++) {
            formData.files.add(MapEntry(
              "proofFiles",
              MultipartFile.fromBytes(proofBytes[i], filename: proofFileNames[i]),
            ));
          }
        }
      } else {
        if (proofFiles != null) {
          for (final file in proofFiles) {
            formData.files.add(MapEntry(
              "proofFiles",
              await MultipartFile.fromFile(file.path,
                  filename: file.path.split("/").last),
            ));
          }
        }
      }

      final response = await _dio.post(
        "/users/experience",
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      if (response.statusCode != 201) {
        throw Exception("Failed to add experience: ${response.statusMessage}");
      }
    } catch (e) {
      throw Exception("❌ Error adding experience: $e");
    }
  }

  /// ✅ Get all experiences
  Future<List<dynamic>> getExperience() async {
    try {
      final response = await _dio.get("/users/experience");
      if (response.statusCode == 200) {
        return response.data["experience"] as List<dynamic>;
      } else {
        throw Exception("Failed to fetch experiences");
      }
    } catch (e) {
      throw Exception("❌ Error fetching experience: $e");
    }
  }

  /// ✅ Delete specific experience
  Future<void> deleteExperience(String id) async {
    try {
      final response = await _dio.delete("/users/experience/$id");
      if (response.statusCode != 200) {
        throw Exception("Failed to delete experience");
      }
    } catch (e) {
      throw Exception("❌ Error deleting experience: $e");
    }
  }

  /// ✅ Update experience
  Future<void> updateExperience({
    required String id,
    required String companyName,
    required String position,
    required String description,
    required String workPlace,
    required String startDate,
    dynamic endDate,
    List<File>? proofFiles, // for mobile/desktop
    List<Uint8List>? proofBytes, // for web
    List<String>? proofFileNames, // for web
  }) async {
    try {
      final formData = FormData.fromMap({
        "companyName": companyName,
        "position": position,
        "description": description,
        "workPlace": workPlace,
        "startDate": startDate,
        "endDate": endDate,
      });

      // 📤 Handle proof replacement
      if (kIsWeb) {
        if (proofBytes != null && proofFileNames != null) {
          for (int i = 0; i < proofBytes.length; i++) {
            formData.files.add(MapEntry(
              "proofFiles",
              MultipartFile.fromBytes(proofBytes[i], filename: proofFileNames[i]),
            ));
          }
        }
      } else {
        if (proofFiles != null) {
          for (final file in proofFiles) {
            formData.files.add(MapEntry(
              "proofFiles",
              await MultipartFile.fromFile(file.path,
                  filename: file.path.split("/").last),
            ));
          }
        }
      }

      final response = await _dio.put(
        "/users/experience/$id",
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      if (response.statusCode != 200) {
        throw Exception("Failed to update experience: ${response.statusMessage}");
      }
    } catch (e) {
      throw Exception("❌ Error updating experience: $e");
    }
  }
}
