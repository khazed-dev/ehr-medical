import '../models/record_classification_model.dart';
import '../services/ai_classification_service.dart';
import '../config/app_config.dart';

/// Helper class để tích hợp AI classification vào quy trình tạo/cập nhật hồ sơ
class AIClassificationHelper {
  late final AIClassificationService _aiService;
  
  AIClassificationHelper() {
    _aiService = AIClassificationService(apiKey: AppConfig.geminiApiKey);
  }

  /// Phân loại hồ sơ trước khi lưu
  Future<RecordClassification?> classifyBeforeSave({
    required String title,
    required String description,
    String? diagnosis,
    String? symptoms,
    String? treatment,
    String? prescription,
  }) async {
    // Kiểm tra xem AI classification có được bật không
    if (!AppConfig.enableAutoClassification || !AppConfig.isGeminiConfigured) {
      print('AI Classification is disabled or not configured');
      return null;
    }

    try {
      // Xây dựng context bổ sung từ các trường khác
      final additionalContext = _buildAdditionalContext(
        diagnosis: diagnosis,
        symptoms: symptoms,
        treatment: treatment,
        prescription: prescription,
      );

      // Gọi AI service để phân loại
      final classification = await _aiService.classifyRecord(
        title: title,
        description: description,
        additionalContext: additionalContext,
      );

      // Kiểm tra ngưỡng tin cậy
      if (classification.confidence < AppConfig.minimumConfidenceThreshold) {
        print('Classification confidence too low: ${classification.confidence}');
        return classification.copyWith(
          reasoning: '${classification.reasoning} (Độ tin cậy thấp)',
        );
      }

      return classification;
    } catch (e) {
      print('Error in AI classification: $e');
      return null;
    }
  }

  /// Xây dựng context bổ sung từ các trường metadata
  String _buildAdditionalContext({
    String? diagnosis,
    String? symptoms,
    String? treatment,
    String? prescription,
  }) {
    final parts = <String>[];
    
    if (diagnosis != null && diagnosis.isNotEmpty) {
      parts.add('Chẩn đoán: $diagnosis');
    }
    if (symptoms != null && symptoms.isNotEmpty) {
      parts.add('Triệu chứng: $symptoms');
    }
    if (treatment != null && treatment.isNotEmpty) {
      parts.add('Điều trị: $treatment');
    }
    if (prescription != null && prescription.isNotEmpty) {
      parts.add('Đơn thuốc: $prescription');
    }
    
    return parts.join('. ');
  }

  /// Lấy màu sắc hiển thị theo loại hồ sơ
  static String getColorForRecordType(RecordType type) {
    switch (type) {
      case RecordType.bloodTest:
        return '#E74C3C'; // Đỏ
      case RecordType.imagingDiagnosis:
        return '#3498DB'; // Xanh dương
      case RecordType.prescription:
        return '#2ECC71'; // Xanh lá
      case RecordType.generalCheckup:
        return '#F39C12'; // Cam
      case RecordType.hospitalization:
        return '#9B59B6'; // Tím
      case RecordType.unknown:
        return '#95A5A6'; // Xám
    }
  }

  /// Lấy icon cho loại hồ sơ
  static String getIconForRecordType(RecordType type) {
    switch (type) {
      case RecordType.bloodTest:
        return '🩸'; // Máu
      case RecordType.imagingDiagnosis:
        return '🔬'; // Kính hiển vi
      case RecordType.prescription:
        return '💊'; // Thuốc
      case RecordType.generalCheckup:
        return '🏥'; // Bệnh viện
      case RecordType.hospitalization:
        return '🛏️'; // Giường bệnh
      case RecordType.unknown:
        return '📋'; // Clipboard
    }
  }

  /// Validate classification result
  static bool isValidClassification(RecordClassification? classification) {
    if (classification == null) return false;
    
    return classification.recordType != RecordType.unknown &&
           classification.confidence >= AppConfig.minimumConfidenceThreshold;
  }

  /// Lấy thông báo cho người dùng về kết quả phân loại
  static String getClassificationMessage(RecordClassification classification) {
    final confidence = (classification.confidence * 100).toStringAsFixed(0);
    return 'Hồ sơ được phân loại: ${classification.recordType.displayName} '
           '(Độ tin cậy: $confidence%)';
  }
}

/// Example usage
class AIClassificationExample {
  static Future<void> demonstrateUsage() async {
    final helper = AIClassificationHelper();

    // Ví dụ 1: Phân loại hồ sơ xét nghiệm máu
    print('=== Ví dụ 1: Xét nghiệm máu ===');
    final bloodTest = await helper.classifyBeforeSave(
      title: 'Kết quả xét nghiệm máu tổng quát',
      description: 'Xét nghiệm công thức máu, sinh hóa máu',
      diagnosis: 'Thiếu máu nhẹ',
      symptoms: 'Mệt mỏi, chóng mặt',
    );
    
    if (bloodTest != null) {
      print(bloodTest.toString());
      print('Lý do: ${bloodTest.reasoning}');
      print('Icon: ${AIClassificationHelper.getIconForRecordType(bloodTest.recordType)}');
    }

    print('\n=== Ví dụ 2: Chẩn đoán hình ảnh ===');
    final imaging = await helper.classifyBeforeSave(
      title: 'Kết quả chụp X-quang ngực',
      description: 'Chụp X-quang phổi, kiểm tra tình trạng hô hấp',
      diagnosis: 'Viêm phổi nhẹ',
    );
    
    if (imaging != null) {
      print(imaging.toString());
      print('Lý do: ${imaging.reasoning}');
      print('Icon: ${AIClassificationHelper.getIconForRecordType(imaging.recordType)}');
    }

    print('\n=== Ví dụ 3: Toa thuốc ===');
    final prescription = await helper.classifyBeforeSave(
      title: 'Đơn thuốc điều trị',
      description: 'Kê đơn thuốc kháng sinh và thuốc giảm đau',
      prescription: 'Amoxicillin 500mg, uống 3 lần/ngày. Paracetamol 500mg khi sốt.',
    );
    
    if (prescription != null) {
      print(prescription.toString());
      print('Lý do: ${prescription.reasoning}');
      print('Icon: ${AIClassificationHelper.getIconForRecordType(prescription.recordType)}');
    }

    print('\n=== Ví dụ 4: Khám tổng quát ===');
    final checkup = await helper.classifyBeforeSave(
      title: 'Khám sức khỏe định kỳ',
      description: 'Khám tổng quát, đo huyết áp, cân nặng',
      diagnosis: 'Sức khỏe tốt',
      symptoms: 'Không có triệu chứng bất thường',
    );
    
    if (checkup != null) {
      print(checkup.toString());
      print('Lý do: ${checkup.reasoning}');
      print('Icon: ${AIClassificationHelper.getIconForRecordType(checkup.recordType)}');
    }
  }
}
