// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'record_classification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecordClassification _$RecordClassificationFromJson(
        Map<String, dynamic> json) =>
    RecordClassification(
      recordType: $enumDecode(_$RecordTypeEnumMap, json['recordType']),
      confidence: (json['confidence'] as num).toDouble(),
      reasoning: json['reasoning'] as String?,
      classifiedAt: json['classifiedAt'] == null
          ? null
          : DateTime.parse(json['classifiedAt'] as String),
      isAutoClassified: json['isAutoClassified'] as bool? ?? true,
    );

Map<String, dynamic> _$RecordClassificationToJson(
        RecordClassification instance) =>
    <String, dynamic>{
      'recordType': _$RecordTypeEnumMap[instance.recordType]!,
      'confidence': instance.confidence,
      'reasoning': instance.reasoning,
      'classifiedAt': instance.classifiedAt.toIso8601String(),
      'isAutoClassified': instance.isAutoClassified,
    };

const _$RecordTypeEnumMap = {
  RecordType.bloodTest: 'blood_test',
  RecordType.imagingDiagnosis: 'imaging_diagnosis',
  RecordType.prescription: 'prescription',
  RecordType.generalCheckup: 'general_checkup',
  RecordType.hospitalization: 'hospitalization',
  RecordType.unknown: 'unknown',
};
