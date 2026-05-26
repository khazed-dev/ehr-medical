import 'package:json_annotation/json_annotation.dart';
import 'record_classification_model.dart';

part 'ehr_record_model.g.dart';

@JsonSerializable()
class EHRRecordModel {
  final String recordId;
  final String patientDID;
  final String doctorDID;
  final String dataHash;
  final String storageURI;
  final EHRMetadata metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final String? blockchainTxHash;
  
  EHRRecordModel({
    required this.recordId,
    required this.patientDID,
    required this.doctorDID,
    required this.dataHash,
    required this.storageURI,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.blockchainTxHash,
  });
  
  factory EHRRecordModel.fromJson(Map<String, dynamic> json) => _$EHRRecordModelFromJson(json);
  Map<String, dynamic> toJson() => _$EHRRecordModelToJson(this);
  
  EHRRecordModel copyWith({
    String? recordId,
    String? patientDID,
    String? doctorDID,
    String? dataHash,
    String? storageURI,
    EHRMetadata? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? blockchainTxHash,
  }) {
    return EHRRecordModel(
      recordId: recordId ?? this.recordId,
      patientDID: patientDID ?? this.patientDID,
      doctorDID: doctorDID ?? this.doctorDID,
      dataHash: dataHash ?? this.dataHash,
      storageURI: storageURI ?? this.storageURI,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      blockchainTxHash: blockchainTxHash ?? this.blockchainTxHash,
    );
  }
}

@JsonSerializable()
class EHRMetadata {
  final String title;
  final String recordType; // 'checkup', 'test_result', 'prescription', 'diagnosis', 'surgery'
  final String? description;
  final DateTime visitDate;
  final String? diagnosis;
  final String? symptoms;
  final String? treatment;
  final String? prescription;
  final List<String>? attachments;
  final Map<String, dynamic>? additionalData;
  
  /// Kết quả phân loại tự động bởi AI (nếu có)
  final RecordClassification? aiClassification;
  
  EHRMetadata({
    required this.title,
    required this.recordType,
    this.description,
    required this.visitDate,
    this.diagnosis,
    this.symptoms,
    this.treatment,
    this.prescription,
    this.attachments,
    this.additionalData,
    this.aiClassification,
  });
  
  factory EHRMetadata.fromJson(Map<String, dynamic> json) => _$EHRMetadataFromJson(json);
  Map<String, dynamic> toJson() => _$EHRMetadataToJson(this);
}

@JsonSerializable()
class EHRData {
  final String patientName;
  final String patientCCCD;
  final String doctorName;
  final String hospitalName;
  final DateTime visitDate;
  final String chiefComplaint;
  final String diagnosis;
  final String treatment;
  final String prescription;
  final List<VitalSigns>? vitalSigns;
  final List<LabResult>? labResults;
  final String? notes;
  
  EHRData({
    required this.patientName,
    required this.patientCCCD,
    required this.doctorName,
    required this.hospitalName,
    required this.visitDate,
    required this.chiefComplaint,
    required this.diagnosis,
    required this.treatment,
    required this.prescription,
    this.vitalSigns,
    this.labResults,
    this.notes,
  });
  
  factory EHRData.fromJson(Map<String, dynamic> json) => _$EHRDataFromJson(json);
  Map<String, dynamic> toJson() => _$EHRDataToJson(this);
}

@JsonSerializable()
class VitalSigns {
  final String type;
  final String value;
  final String unit;
  final DateTime measuredAt;
  
  VitalSigns({
    required this.type,
    required this.value,
    required this.unit,
    required this.measuredAt,
  });
  
  factory VitalSigns.fromJson(Map<String, dynamic> json) => _$VitalSignsFromJson(json);
  Map<String, dynamic> toJson() => _$VitalSignsToJson(this);
}

@JsonSerializable()
class LabResult {
  final String testName;
  final String result;
  final String normalRange;
  final String unit;
  final DateTime testedAt;
  
  LabResult({
    required this.testName,
    required this.result,
    required this.normalRange,
    required this.unit,
    required this.testedAt,
  });
  
  factory LabResult.fromJson(Map<String, dynamic> json) => _$LabResultFromJson(json);
  Map<String, dynamic> toJson() => _$LabResultToJson(this);
}
