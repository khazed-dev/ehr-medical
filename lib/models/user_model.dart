import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String did;
  final String email;
  final String publicKey;
  final String role; // 'patient' or 'doctor'
  final String? displayName;
  final String? phoneNumber;
  final String? address;
  final String? cccd; // CCCD for Vietnam
  final String? hospitalName; // For doctors
  final String? specialization; // For doctors
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  
  UserModel({
    required this.id,
    required this.did,
    required this.email,
    required this.publicKey,
    required this.role,
    this.displayName,
    this.phoneNumber,
    this.address,
    this.cccd,
    this.hospitalName,
    this.specialization,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
  
  UserModel copyWith({
    String? id,
    String? did,
    String? email,
    String? publicKey,
    String? role,
    String? displayName,
    String? phoneNumber,
    String? address,
    String? cccd,
    String? hospitalName,
    String? specialization,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      did: did ?? this.did,
      email: email ?? this.email,
      publicKey: publicKey ?? this.publicKey,
      role: role ?? this.role,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      cccd: cccd ?? this.cccd,
      hospitalName: hospitalName ?? this.hospitalName,
      specialization: specialization ?? this.specialization,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
  
  bool get isPatient => role == 'patient';
  bool get isDoctor => role == 'doctor';
}
