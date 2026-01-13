import 'package:dio/dio.dart';
import 'package:my_app/core/network/dio_client.dart';

class VerificationResult {
  final bool success;
  final String message;

  VerificationResult({required this.success, required this.message});
}

class VerificationRepository {
  final Dio _dio = DioClient.dio;

  /// ✅ Send verification email (requires email)
  Future<VerificationResult> sendVerificationEmail(String email) async {
    try {
      final response = await _dio.post(
        '/users/send-code',
        data: {"email": email},
      );

      return VerificationResult(
        success: response.statusCode == 200,
        message: response.data['message'] ?? 'Verification email sent!',
      );
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        return VerificationResult(
          success: false,
          message: e.response?.data['message'] ?? 'Failed to send email',
        );
      }
      return VerificationResult(success: false, message: 'Network error. Please try again.');
    } catch (_) {
      return VerificationResult(success: false, message: 'Something went wrong. Please try again.');
    }
  }

  /// ✅ Resend verification email (requires email)
  Future<VerificationResult> resendVerificationEmail(String email) async {
    try {
      final response = await _dio.post(
        '/users/resend-code',
        data: {"email": email},
      );

      return VerificationResult(
        success: response.statusCode == 200,
        message: response.data['message'] ?? 'Verification email resent!',
      );
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        return VerificationResult(
          success: false,
          message: e.response?.data['message'] ?? 'Failed to resend email',
        );
      }
      return VerificationResult(success: false, message: 'Network error. Please try again.');
    } catch (_) {
      return VerificationResult(success: false, message: 'Something went wrong. Please try again.');
    }
  }

  /// ✅ Verify email with code (requires email + code)
  Future<VerificationResult> verifyCode(String email, String code) async {
    try {
      final response = await _dio.post(
        '/users/verify-code',
        data: {"email": email, "code": code},
      );

      return VerificationResult(
        success: response.statusCode == 200,
        message: response.data['message'] ?? 'Verification successful',
      );
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        return VerificationResult(
          success: false,
          message: e.response?.data['message'] ?? 'Verification failed',
        );
      }
      return VerificationResult(success: false, message: 'Network error. Please try again.');
    } catch (_) {
      return VerificationResult(success: false, message: 'Something went wrong. Please try again.');
    }
  }
}
