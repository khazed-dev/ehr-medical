import 'package:json_annotation/json_annotation.dart';

part 'access_request_model.g.dart';

enum RequestStatus { PENDING, APPROVED, REJECTED, REVOKED }

@JsonSerializable()
class AccessRequestModel {
  final String requestId;
  final String doctorDID;
  final String patientDID;
  final String recordId;
  final String reason;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final DateTime? expiresAt;
  final String? blockchainTxHash;
  
  // Additional info
  final String? doctorName;
  final String? patientName;
  final String? recordTitle;
  
  AccessRequestModel({
    required this.requestId,
    required this.doctorDID,
    required this.patientDID,
    required this.recordId,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.respondedAt,
    this.expiresAt,
    this.blockchainTxHash,
    this.doctorName,
    this.patientName,
    this.recordTitle,
  });
  
  factory AccessRequestModel.fromJson(Map<String, dynamic> json) => _$AccessRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$AccessRequestModelToJson(this);
  
  AccessRequestModel copyWith({
    String? requestId,
    String? doctorDID,
    String? patientDID,
    String? recordId,
    String? reason,
    RequestStatus? status,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? expiresAt,
    String? blockchainTxHash,
    String? doctorName,
    String? patientName,
    String? recordTitle,
  }) {
    return AccessRequestModel(
      requestId: requestId ?? this.requestId,
      doctorDID: doctorDID ?? this.doctorDID,
      patientDID: patientDID ?? this.patientDID,
      recordId: recordId ?? this.recordId,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      blockchainTxHash: blockchainTxHash ?? this.blockchainTxHash,
      doctorName: doctorName ?? this.doctorName,
      patientName: patientName ?? this.patientName,
      recordTitle: recordTitle ?? this.recordTitle,
    );
  }
  
  bool get isPending => status == RequestStatus.PENDING;
  bool get isApproved => status == RequestStatus.APPROVED;
  bool get isRejected => status == RequestStatus.REJECTED;
  bool get isRevoked => status == RequestStatus.REVOKED;
}

@JsonSerializable()
class AccessGrantModel {
  final String doctorDID;
  final String patientDID;
  final String recordId;
  final bool isActive;
  final DateTime grantedAt;
  final DateTime? expiresAt;
  final DateTime? revokedAt;
  final String encryptedAESKeyForDoctor;
  
  // Additional info
  final String? doctorName;
  final String? recordTitle;
  
  AccessGrantModel({
    required this.doctorDID,
    required this.patientDID,
    required this.recordId,
    required this.isActive,
    required this.grantedAt,
    this.expiresAt,
    this.revokedAt,
    required this.encryptedAESKeyForDoctor,
    this.doctorName,
    this.recordTitle,
  });
  
  factory AccessGrantModel.fromJson(Map<String, dynamic> json) => _$AccessGrantModelFromJson(json);
  Map<String, dynamic> toJson() => _$AccessGrantModelToJson(this);
  
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
  
  bool get isValidAccess => isActive && !isExpired;
}

@JsonSerializable()
class AccessLogModel {
  final String doctorDID;
  final String patientDID;
  final String recordId;
  final String action; // 'view', 'download'
  final DateTime accessedAt;
  
  // Additional info
  final String? doctorName;
  final String? recordTitle;
  
  AccessLogModel({
    required this.doctorDID,
    required this.patientDID,
    required this.recordId,
    required this.action,
    required this.accessedAt,
    this.doctorName,
    this.recordTitle,
  });
  
  factory AccessLogModel.fromJson(Map<String, dynamic> json) => _$AccessLogModelFromJson(json);
  Map<String, dynamic> toJson() => _$AccessLogModelToJson(this);
}
