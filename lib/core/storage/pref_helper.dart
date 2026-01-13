import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/core/utils/users_info.dart';

class PrefHelper {
  /// ✅ Save user profile to SharedPreferences
  static Future<void> saveUserProfile({
    required String email,
    required String firstName,
    String? middleName,
    required String lastName,
    String? suffix,
    bool isEmailVerified = false,
    String? profilePhoto,
    String? coverPhoto,
    String? headline,
    String? aboutMe,
    String? mobileNumber,
    String? birthDate,
    String? gender,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("email", email);
    await prefs.setString("firstName", firstName);
    if (middleName != null) await prefs.setString("middleName", middleName);
    await prefs.setString("lastName", lastName);
    if (suffix != null) await prefs.setString("suffix", suffix);
    await prefs.setBool("isEmailVerified", isEmailVerified);
    if (profilePhoto != null) await prefs.setString("profilePhoto", profilePhoto);
    if (coverPhoto != null) await prefs.setString("coverPhoto", coverPhoto);
    if (headline != null) await prefs.setString("headline", headline);
    if (aboutMe != null) await prefs.setString("aboutMe", aboutMe);
    if (mobileNumber != null) await prefs.setString("mobileNumber", mobileNumber);
    if (birthDate != null) await prefs.setString("birthDate", birthDate);
    if (gender != null) await prefs.setString("gender", gender);
  }

  /// ✅ Load user profile from SharedPreferences & sync to UserSession
  static Future<UsersInfo?> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("email");
    if (email == null || email.isEmpty) return null;

    final user = UsersInfo(
      email: email,
      firstName: prefs.getString("firstName") ?? "",
      middleName: prefs.getString("middleName"),
      lastName: prefs.getString("lastName") ?? "",
      suffix: prefs.getString("suffix"),
      isEmailVerified: prefs.getBool("isEmailVerified") ?? false,
      profilePhoto: prefs.getString("profilePhoto"),
      coverPhoto: prefs.getString("coverPhoto"),
      headline: prefs.getString("headline"),
      aboutMe: prefs.getString("aboutMe"),
      mobileNumber: prefs.getString("mobileNumber"),
      birthDate: prefs.getString("birthDate"),
      gender: prefs.getString("gender"),
    );

    UserSession().setUser(user); // ✅ Sync to session
    return user;
  }

  /// ✅ Clear user profile (for logout)
  static Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    UserSession().clear();
  }
}
