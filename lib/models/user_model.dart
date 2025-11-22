import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User {
  final String uid;
  final String email;
  final String? displayName;
  final String? phoneNumber;
  final String? photoURL;
  final bool? emailVerified;
  final bool? isActive;
  final String? dateOfBirth;
  final String? nationality;
  final String? citizenId;
  final double? balance;  // ✅ ADD balance field
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  User({
    required this.uid,
    required this.email,
    this.displayName,
    this.phoneNumber,
    this.photoURL,
    this.emailVerified,
    this.isActive,
    this.dateOfBirth,
    this.nationality,
    this.citizenId,
    this.balance,  // ✅ ADD
    this.createdAt,
    this.lastLoginAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? photoURL,
    bool? emailVerified,
    bool? isActive,
    String? dateOfBirth,
    String? nationality,
    String? citizenId,
    double? balance,  // ✅ ADD
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoURL: photoURL ?? this.photoURL,
      emailVerified: emailVerified ?? this.emailVerified,
      isActive: isActive ?? this.isActive,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      nationality: nationality ?? this.nationality,
      citizenId: citizenId ?? this.citizenId,
      balance: balance ?? this.balance,  // ✅ ADD
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
