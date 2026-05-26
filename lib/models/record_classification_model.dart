import 'package:json_annotation/json_annotation.dart';

part 'record_classification_model.g.dart';

/// Enum cho các loại hồ sơ y tế
enum RecordType {
  @JsonValue('blood_test')
  bloodTest, // Xét nghiệm máu
  
  @JsonValue('imaging_diagnosis')
  imagingDiagnosis, // Chẩn đoán hình ảnh
  
  @JsonValue('prescription')
  prescription, // Toa thuốc
  
  @JsonValue('general_checkup')
  generalCheckup, // Khám tổng quát
  
  @JsonValue('hospitalization')
  hospitalization, // Hồ sơ nhập viện
  
  @JsonValue('unknown')
  unknown, // Không xác định
}

/// Extension để lấy tên hiển thị tiếng Việt
extension RecordTypeExtension on RecordType {
  String get displayName {
    switch (this) {
      case RecordType.bloodTest:
        return 'Xét nghiệm máu';
      case RecordType.imagingDiagnosis:
        return 'Chẩn đoán hình ảnh';
      case RecordType.prescription:
        return 'Toa thuốc';
      case RecordType.generalCheckup:
        return 'Khám tổng quát';
      case RecordType.hospitalization:
        return 'Hồ sơ nhập viện';
      case RecordType.unknown:
        return 'Không xác định';
    }
  }

  String get description {
    switch (this) {
      case RecordType.bloodTest:
        return 'Kết quả xét nghiệm máu, sinh hóa, huyết học';
      case RecordType.imagingDiagnosis:
        return 'Chụp X-quang, CT, MRI, siêu âm';
      case RecordType.prescription:
        return 'Đơn thuốc, hướng dẫn sử dụng thuốc';
      case RecordType.generalCheckup:
        return 'Khám sức khỏe tổng quát, định kỳ';
      case RecordType.hospitalization:
        return 'Hồ sơ nhập viện, điều trị nội trú';
      case RecordType.unknown:
        return 'Loại hồ sơ chưa được xác định';
    }
  }
}

@JsonSerializable()
class RecordClassification {
  /// Loại hồ sơ được phân loại
  final RecordType recordType;
  
  /// Độ tin cậy của kết quả phân loại (0.0 - 1.0)
  final double confidence;
  
  /// Lý do phân loại (từ AI)
  final String? reasoning;
  
  /// Thời gian phân loại
  final DateTime classifiedAt;
  
  /// Có phải được phân loại bởi AI hay không
  final bool isAutoClassified;

  RecordClassification({
    required this.recordType,
    required this.confidence,
    this.reasoning,
    DateTime? classifiedAt,
    this.isAutoClassified = true,
  }) : classifiedAt = classifiedAt ?? DateTime.now();

  /// Factory constructor từ JSON
  factory RecordClassification.fromJson(Map<String, dynamic> json) =>
      _$RecordClassificationFromJson(json);

  /// Chuyển đổi sang JSON
  Map<String, dynamic> toJson() => _$RecordClassificationToJson(this);

  /// Copy with method
  RecordClassification copyWith({
    RecordType? recordType,
    double? confidence,
    String? reasoning,
    DateTime? classifiedAt,
    bool? isAutoClassified,
  }) {
    return RecordClassification(
      recordType: recordType ?? this.recordType,
      confidence: confidence ?? this.confidence,
      reasoning: reasoning ?? this.reasoning,
      classifiedAt: classifiedAt ?? this.classifiedAt,
      isAutoClassified: isAutoClassified ?? this.isAutoClassified,
    );
  }

  @override
  String toString() {
    return 'RecordClassification(type: ${recordType.displayName}, confidence: ${(confidence * 100).toStringAsFixed(1)}%)';
  }
}
