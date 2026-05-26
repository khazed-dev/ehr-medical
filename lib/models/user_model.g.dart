// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: json['id'] as String,
      did: json['did'] as String,
      email: json['email'] as String,
      publicKey: json['publicKey'] as String,
      role: json['role'] as String,
      displayName: json['displayName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      address: json['address'] as String?,
      cccd: json['cccd'] as String?,
      hospitalName: json['hospitalName'] as String?,
      specialization: json['specialization'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      'id': instance.id,
      'did': instance.did,
      'email': instance.email,
      'publicKey': instance.publicKey,
      'role': instance.role,
      'displayName': instance.displayName,
      'phoneNumber': instance.phoneNumber,
      'address': instance.address,
      'cccd': instance.cccd,
      'hospitalName': instance.hospitalName,
      'specialization': instance.specialization,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'isActive': instance.isActive,
    };
