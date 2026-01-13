import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_app/core/network/dio_client.dart';
import 'package:my_app/core/storage/token_storage.dart';
import 'package:my_app/core/storage/pref_helper.dart';
import 'package:my_app/core/utils/users_info.dart';

class LoginRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// ✅ Email + Password login
  Future<void> login(String email, String password) async {
    try {
      final response = await DioClient.dio.post(
        "/auth/login",
        data: {
          "email": email,
          "password": password,
        },
      );

      if (response.statusCode == 200) {
        final token = response.data["accessToken"];
        await TokenStorage.saveToken(token);

        // ✅ Fetch user profile
        final profileResponse = await DioClient.dio.get("/users/me");
        final profile = profileResponse.data["profile"];

        // ✅ Save to SharedPreferences
        await PrefHelper.saveUserProfile(
          email: profile["email"] ?? "",
          firstName: profile["firstName"] ?? "",
          middleName: profile["middleName"],
          lastName: profile["lastName"] ?? "",
          suffix: profile["suffix"],
          isEmailVerified: profile["isemailverified"] ?? false,
          profilePhoto: profile["profilePhoto"],
          coverPhoto: profile["coverPhoto"],
          headline: profile["headline"],
          aboutMe: profile["aboutme"],
          mobileNumber: profile["mobileNumber"],
          birthDate: profile["birthDate"],
        );

        // ✅ Save to UserSession
        UserSession().setUser(UsersInfo.fromJson(profile));
        
        print("✅ Login successful (Email/Password). User session set.");
      } else {
        throw Exception("Login failed");
      }
    } on DioError catch (e) {
      final message = e.response?.data["message"] ?? "Login error";
      throw Exception(message);
    }
  }

  /// ✅ Google Sign-In (Web + App)
  Future<void> loginWithGoogle() async {
    try {
      UserCredential userCredential;

      if (_isWeb) {
        // 🔹 Web
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        // 🔹 Android/iOS
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) throw Exception("Google sign-in aborted");

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user == null) throw Exception("Google sign-in failed");

      // 🔑 Send Google ID Token to backend
      final idToken = await user.getIdToken();
      final response = await DioClient.dio.post(
        "/auth/social-login",
        data: {"idToken": idToken},
      );

      if (response.statusCode == 200) {
        final token = response.data["accessToken"];
        await TokenStorage.saveToken(token);

        // ✅ Fetch user profile from backend
        final profileResponse = await DioClient.dio.get("/users/me");
        final profile = profileResponse.data["profile"];

        await PrefHelper.saveUserProfile(
          email: profile["email"] ?? user.email ?? "",
          firstName: profile["firstName"] ??
              user.displayName?.split(" ").first ??
              "",
          middleName: profile["middleName"],
          lastName:
          profile["lastName"] ?? user.displayName?.split(" ").last ?? "",
          suffix: profile["suffix"],
          isEmailVerified: profile["isemailverified"] ?? user.emailVerified,
          profilePhoto: profile["profilePhoto"] ?? user.photoURL,
          coverPhoto: profile["coverPhoto"],
          headline: profile["headline"],
          aboutMe: profile["aboutme"],
          mobileNumber: profile["mobileNumber"],
          birthDate: profile["birthDate"],
        );

        // ✅ Save to UserSession
        UserSession().setUser(UsersInfo.fromJson(profile));

        print("✅ Login successful (Google). User session set.");
      } else {
        throw Exception("Google login failed");
      }
    } catch (e) {
      print("Google Sign-In Error: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await DioClient.dio.get("/users/me");
    return response.data;
  }

  bool get _isWeb => identical(0, 0.0); // quick platform check
}
