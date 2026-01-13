import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class EducationRepository {
  final Dio _dio = DioClient.dio;

  /// ✅ Add new education record with file upload
  Future<void> addEducation({
    required String level,
    required String schoolName,
    required int yearStart,
    dynamic yearEnd, // int or "Present"
    File? proofFile, // for mobile/desktop
    Uint8List? proofBytes, // for web
    String? proofFileName, // for web
  }) async {
    try {
      MultipartFile? multipartFile;

      if (kIsWeb) {
        if (proofBytes == null || proofFileName == null) {
          throw Exception("Missing proof file for web upload");
        }
        multipartFile = MultipartFile.fromBytes(
          proofBytes,
          filename: proofFileName,
        );
      } else {
        if (proofFile == null) {
          throw Exception("Missing proof file for mobile upload");
        }
        multipartFile = await MultipartFile.fromFile(
          proofFile.path,
          filename: proofFile.path.split('/').last,
        );
      }

      final formData = FormData.fromMap({
        "level": level,
        "schoolName": schoolName,
        "yearStart": yearStart,
        "yearEnd": yearEnd,
        "proofFile": multipartFile,
      });

      final response = await _dio.post(
        "/users/education",
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception("Failed to add education: ${response.statusMessage}");
      }
    } catch (e) {
      throw Exception("❌ Error adding education: $e");
    }
  }

  /// ✅ Get all education records of current user
  Future<List<dynamic>> getEducation() async {
    try {
      final response = await _dio.get("/users/education");
      if (response.statusCode == 200) {
        return response.data["education"] as List<dynamic>;
      } else {
        throw Exception("Failed to fetch education records");
      }
    } catch (e) {
      throw Exception("❌ Error fetching education: $e");
    }
  }

  /// ✅ Update specific education record
 /// ✅ Update specific education record (with optional proof file)
Future<void> updateEducation({
  required String id,
  required String level,
  required String schoolName,
  required int yearStart,
  dynamic yearEnd,
  File? proofFile,        // ✅ for mobile/desktop
  Uint8List? proofBytes,  // ✅ for web
  String? proofFileName,  // ✅ for web
}) async {
  try {
    MultipartFile? multipartFile;

    if (kIsWeb && proofBytes != null && proofFileName != null) {
      multipartFile = MultipartFile.fromBytes(proofBytes, filename: proofFileName);
    } else if (!kIsWeb && proofFile != null) {
      multipartFile = await MultipartFile.fromFile(
        proofFile.path,
        filename: proofFile.path.split('/').last,
      );
    }

    final formData = FormData.fromMap({
      "level": level,
      "schoolName": schoolName,
      "yearStart": yearStart,
      "yearEnd": yearEnd,
      if (multipartFile != null) "proofFile": multipartFile,
    });

    final response = await _dio.put(
      "/users/education/$id",
      data: formData,
      options: Options(headers: {"Content-Type": "multipart/form-data"}),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update education record");
    }
  } catch (e) {
    throw Exception("❌ Error updating education: $e");
  }
}

  
  
  /// ✅ Delete specific education record
  Future<void> deleteEducation(String id) async {
    try {
      final response = await _dio.delete("/users/education/$id");
      if (response.statusCode != 200) {
        throw Exception("Failed to delete education record");
      }
    } catch (e) {
      throw Exception("❌ Error deleting education: $e");
    }
  }
}
