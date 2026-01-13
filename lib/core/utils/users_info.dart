import 'package:flutter/foundation.dart';

class UsersInfo {
  final String email;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String? suffix;
  final bool isEmailVerified;
  final String? profilePhoto;
  final String? coverPhoto;
  final String? headline;
  final String? aboutMe;
  final String? mobileNumber;
  final String? birthDate;
  final String? gender;

  UsersInfo({
    required this.email,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.suffix,
    this.isEmailVerified = false,
    this.profilePhoto,
    this.coverPhoto,
    this.headline,
    this.aboutMe,
    this.mobileNumber,
    this.birthDate,
    this.gender,
  });

  /// ✅ Create object from JSON (database response)
  factory UsersInfo.fromJson(Map<String, dynamic> json) {
    return UsersInfo(
      email: json["email"] ?? "",
      firstName: json["firstName"] ?? "",
      middleName: json["middleName"],
      lastName: json["lastName"] ?? "",
      suffix: json["suffix"],
      isEmailVerified: json["isemailverified"] ?? false,
      profilePhoto: json["profilePhoto"],
      coverPhoto: json["coverPhoto"],
      headline: json["headline"],
      aboutMe: json["aboutme"],
      mobileNumber: json["mobileNumber"],
      birthDate: json["birthDate"],
      gender: json["gender"],
    );
  }

  /// ✅ Convert object to JSON (for API payloads if needed)
  Map<String, dynamic> toJson() {
    return {
      "email": email,
      "firstName": firstName,
      "middleName": middleName,
      "lastName": lastName,
      "suffix": suffix,
      "isemailverified": isEmailVerified,
      "profilePhoto": profilePhoto,
      "coverPhoto": coverPhoto,
      "headline": headline,
      "aboutme": aboutMe,
      "mobileNumber": mobileNumber,
      "birthDate": birthDate,
      "gender": gender,
    };
  }

  /// ✅ Full name helper
  String get fullName =>
      [firstName, middleName, lastName, suffix]
          .where((e) => e != null && e.isNotEmpty)
          .join(" ");

  /// ✅ copyWith for merging values (if needed)
  UsersInfo copyWith({
    String? email,
    String? firstName,
    String? middleName,
    String? lastName,
    String? suffix,
    bool? isEmailVerified,
    String? profilePhoto,
    String? coverPhoto,
    String? headline,
    String? aboutMe,
    String? mobileNumber,
    String? birthDate,
    String? gender,
  }) {
    return UsersInfo(
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      suffix: suffix ?? this.suffix,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      coverPhoto: coverPhoto ?? this.coverPhoto,
      headline: headline ?? this.headline,
      aboutMe: aboutMe ?? this.aboutMe,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
    );
  }
}

/// ✅ Reactive UserSession (singleton + notifier)
class UserSession extends ChangeNotifier {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => _instance;
  UserSession._internal();

  UsersInfo? _currentUser;
  UsersInfo? get currentUser => _currentUser;

  /// ✅ Always replace with fresh data from DB
  void setUser(UsersInfo user) {
    _currentUser = user;
    notifyListeners(); // 🔔 refresh UI
  }

  void clear() {
    _currentUser = null;
    notifyListeners();
  }
}
