import 'package:equatable/equatable.dart';

enum UserRole {
  buyer,
  seller,
  admin,
  delivery_agent,
  employer,
  job_seeker;

  String get value => name;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.buyer,
    );
  }

  bool get canSell => this == seller || this == admin;
  bool get canBuy => this == buyer || this == admin;
  bool get isAdmin => this == admin;
}

class WeAfricaUser extends Equatable {
  final String uid;
  final String phoneNumber;
  final String? displayName;
  final String? photoUrl;
  final String? email;
  final UserRole role;
  final String countryCode;
  final String currencyCode;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isVerified;
  final String? fcmToken;
  final int verificationLevel;
  final List<String> activeRoles;

  const WeAfricaUser({
    required this.uid,
    required this.phoneNumber,
    this.displayName,
    this.photoUrl,
    this.email,
    this.role = UserRole.buyer,
    this.countryCode = 'KE',
    this.currencyCode = 'KES',
    required this.createdAt,
    this.lastLoginAt,
    this.isVerified = false,
    this.fcmToken,
    this.verificationLevel = 0,
    this.activeRoles = const ['buyer'],
  });

  WeAfricaUser copyWith({
    String? uid,
    String? phoneNumber,
    String? displayName,
    String? photoUrl,
    String? email,
    UserRole? role,
    String? countryCode,
    String? currencyCode,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isVerified,
    String? fcmToken,
    int? verificationLevel,
    List<String>? activeRoles,
  }) {
    return WeAfricaUser(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      email: email ?? this.email,
      role: role ?? this.role,
      countryCode: countryCode ?? this.countryCode,
      currencyCode: currencyCode ?? this.currencyCode,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isVerified: isVerified ?? this.isVerified,
      fcmToken: fcmToken ?? this.fcmToken,
      verificationLevel: verificationLevel ?? this.verificationLevel,
      activeRoles: activeRoles ?? this.activeRoles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'email': email,
      'role': role.name,
      'countryCode': countryCode,
      'currencyCode': currencyCode,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isVerified': isVerified,
      'fcmToken': fcmToken,
      'verificationLevel': verificationLevel,
      'activeRoles': activeRoles,
    };
  }

  factory WeAfricaUser.fromJson(Map<String, dynamic> json) {
    return WeAfricaUser(
      uid: json['uid'] as String,
      phoneNumber: json['phoneNumber'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      email: json['email'] as String?,
      role: UserRole.fromString(json['role'] as String? ?? 'buyer'),
      countryCode: json['countryCode'] as String? ?? 'KE',
      currencyCode: json['currencyCode'] as String? ?? 'KES',
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      isVerified: json['isVerified'] as bool? ?? false,
      fcmToken: json['fcmToken'] as String?,
      verificationLevel: (json['verificationLevel'] as num?)?.toInt() ?? 0,
      activeRoles: (json['activeRoles'] as List<dynamic>?)?.cast<String>() ?? ['buyer'],
    );
  }

  @override
  List<Object?> get props => [
        uid,
        phoneNumber,
        displayName,
        role,
        countryCode,
        isVerified,
        verificationLevel,
        activeRoles,
      ];
}