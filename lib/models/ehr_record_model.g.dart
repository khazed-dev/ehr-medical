// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ehr_record_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EHRRecordModel _$EHRRecordModelFromJson(Map<String, dynamic> json) =>
    EHRRecordModel(
      recordId: json['recordId'] as String,
      patientDID: json['patientDID'] as String,
      doctorDID: json['doctorDID'] as String,
      dataHash: json['dataHash'] as String,
      storageURI: json['storageURI'] as String,
      metadata: EHRMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
      blockchainTxHash: json['blockchainTxHash'] as String?,
    );

Map<String, dynamic> _$EHRRecordModelToJson(EHRRecordModel instance) =>
    <String, dynamic>{
      'recordId': instance.recordId,
      'patientDID': instance.patientDID,
      'doctorDID': instance.doctorDID,
      'dataHash': instance.dataHash,
      'storageURI': instance.storageURI,
      'metadata': instance.metadata,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isActive': instance.isActive,
      'blockchainTxHash': instance.blockchainTxHash,
    };

EHRMetadata _$EHRMetadataFromJson(Map<String, dynamic> json) => EHRMetadata(
      title: json['title'] as String,
      recordType: json['recordType'] as String,
      description: json['description'] as String?,
      visitDate: DateTime.parse(json['visitDate'] as String),
      diagnosis: json['diagnosis'] as String?,
      symptoms: json['symptoms'] as String?,
      treatment: json['treatment'] as String?,
      prescription: json['prescription'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      additionalData: json['additionalData'] as Map<String, dynamic>?,
      aiClassification: json['aiClassification'] == null
          ? null
          : RecordClassification.fromJson(
              json['aiClassification'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$EHRMetadataToJson(EHRMetadata instance) =>
    <String, dynamic>{
      'title': instance.title,
      'recordType': instance.recordType,
      'description': instance.description,
      'visitDate': instance.visitDate.toIso8601String(),
      'diagnosis': instance.diagnosis,
      'symptoms': instance.symptoms,
      'treatment': instance.treatment,
      'prescription': instance.prescription,
      'attachments': instance.attachments,
      'additionalData': instance.additionalData,
      'aiClassification': instance.aiClassification,
    };

EHRData _$EHRDataFromJson(Map<String, dynamic> json) => EHRData(
      patientName: json['patientName'] as String,
      patientCCCD: json['patientCCCD'] as String,
      doctorName: json['doctorName'] as String,
      hospitalName: json['hospitalName'] as String,
      visitDate: DateTime.parse(json['visitDate'] as String),
      chiefComplaint: json['chiefComplaint'] as String,
      diagnosis: json['diagnosis'] as String,
      treatment: json['treatment'] as String,
      prescription: json['prescription'] as String,
      vitalSigns: (json['vitalSigns'] as List<dynamic>?)
          ?.map((e) => VitalSigns.fromJson(e as Map<String, dynamic>))
          .toList(),
      labResults: (json['labResults'] as List<dynamic>?)
          ?.map((e) => LabResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$EHRDataToJson(EHRData instance) => <String, dynamic>{
      'patientName': instance.patientName,
      'patientCCCD': instance.patientCCCD,
      'doctorName': instance.doctorName,
      'hospitalName': instance.hospitalName,
      'visitDate': instance.visitDate.toIso8601String(),
      'chiefComplaint': instance.chiefComplaint,
      'diagnosis': instance.diagnosis,
      'treatment': instance.treatment,
      'prescription': instance.prescription,
      'vitalSigns': instance.vitalSigns,
      'labResults': instance.labResults,
      'notes': instance.notes,
    };

VitalSigns _$VitalSignsFromJson(Map<String, dynamic> json) => VitalSigns(
      type: json['type'] as String,
      value: json['value'] as String,
      unit: json['unit'] as String,
      measuredAt: DateTime.parse(json['measuredAt'] as String),
    );

Map<String, dynamic> _$VitalSignsToJson(VitalSigns instance) =>
    <String, dynamic>{
      'type': instance.type,
      'value': instance.value,
      'unit': instance.unit,
      'measuredAt': instance.measuredAt.toIso8601String(),
    };

LabResult _$LabResultFromJson(Map<String, dynamic> json) => LabResult(
      testName: json['testName'] as String,
      result: json['result'] as String,
      normalRange: json['normalRange'] as String,
      unit: json['unit'] as String,
      testedAt: DateTime.parse(json['testedAt'] as String),
    );

Map<String, dynamic> _$LabResultToJson(LabResult instance) => <String, dynamic>{
      'testName': instance.testName,
      'result': instance.result,
      'normalRange': instance.normalRange,
      'unit': instance.unit,
      'testedAt': instance.testedAt.toIso8601String(),
    };
