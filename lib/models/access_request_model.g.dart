// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'access_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccessRequestModel _$AccessRequestModelFromJson(Map<String, dynamic> json) =>
    AccessRequestModel(
      requestId: json['requestId'] as String,
      doctorDID: json['doctorDID'] as String,
      patientDID: json['patientDID'] as String,
      recordId: json['recordId'] as String,
      reason: json['reason'] as String,
      status: $enumDecode(_$RequestStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      respondedAt: json['respondedAt'] == null
          ? null
          : DateTime.parse(json['respondedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      blockchainTxHash: json['blockchainTxHash'] as String?,
      doctorName: json['doctorName'] as String?,
      patientName: json['patientName'] as String?,
      recordTitle: json['recordTitle'] as String?,
    );

Map<String, dynamic> _$AccessRequestModelToJson(AccessRequestModel instance) =>
    <String, dynamic>{
      'requestId': instance.requestId,
      'doctorDID': instance.doctorDID,
      'patientDID': instance.patientDID,
      'recordId': instance.recordId,
      'reason': instance.reason,
      'status': _$RequestStatusEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'respondedAt': instance.respondedAt?.toIso8601String(),
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'blockchainTxHash': instance.blockchainTxHash,
      'doctorName': instance.doctorName,
      'patientName': instance.patientName,
      'recordTitle': instance.recordTitle,
    };

const _$RequestStatusEnumMap = {
  RequestStatus.PENDING: 'PENDING',
  RequestStatus.APPROVED: 'APPROVED',
  RequestStatus.REJECTED: 'REJECTED',
  RequestStatus.REVOKED: 'REVOKED',
};

AccessGrantModel _$AccessGrantModelFromJson(Map<String, dynamic> json) =>
    AccessGrantModel(
      doctorDID: json['doctorDID'] as String,
      patientDID: json['patientDID'] as String,
      recordId: json['recordId'] as String,
      isActive: json['isActive'] as bool,
      grantedAt: DateTime.parse(json['grantedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      revokedAt: json['revokedAt'] == null
          ? null
          : DateTime.parse(json['revokedAt'] as String),
      encryptedAESKeyForDoctor: json['encryptedAESKeyForDoctor'] as String,
      doctorName: json['doctorName'] as String?,
      recordTitle: json['recordTitle'] as String?,
    );

Map<String, dynamic> _$AccessGrantModelToJson(AccessGrantModel instance) =>
    <String, dynamic>{
      'doctorDID': instance.doctorDID,
      'patientDID': instance.patientDID,
      'recordId': instance.recordId,
      'isActive': instance.isActive,
      'grantedAt': instance.grantedAt.toIso8601String(),
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'revokedAt': instance.revokedAt?.toIso8601String(),
      'encryptedAESKeyForDoctor': instance.encryptedAESKeyForDoctor,
      'doctorName': instance.doctorName,
      'recordTitle': instance.recordTitle,
    };

AccessLogModel _$AccessLogModelFromJson(Map<String, dynamic> json) =>
    AccessLogModel(
      doctorDID: json['doctorDID'] as String,
      patientDID: json['patientDID'] as String,
      recordId: json['recordId'] as String,
      action: json['action'] as String,
      accessedAt: DateTime.parse(json['accessedAt'] as String),
      doctorName: json['doctorName'] as String?,
      recordTitle: json['recordTitle'] as String?,
    );

Map<String, dynamic> _$AccessLogModelToJson(AccessLogModel instance) =>
    <String, dynamic>{
      'doctorDID': instance.doctorDID,
      'patientDID': instance.patientDID,
      'recordId': instance.recordId,
      'action': instance.action,
      'accessedAt': instance.accessedAt.toIso8601String(),
      'doctorName': instance.doctorName,
      'recordTitle': instance.recordTitle,
    };
