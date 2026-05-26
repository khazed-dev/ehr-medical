import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/record_classification_model.dart';

/// Service để phân loại hồ sơ y tế sử dụng Gemini AI API
class AIClassificationService {
  final String apiKey;
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String _model = 'gemini-1.5-flash';

  AIClassificationService({required this.apiKey});

  /// Phân loại hồ sơ y tế dựa trên tiêu đề và nội dung
  Future<RecordClassification> classifyRecord({
    required String title,
    required String description,
    String? additionalContext,
  }) async {
    try {
      // Tạo prompt để gửi đến Gemini API
      final prompt = _buildPrompt(
        title: title,
        description: description,
        additionalContext: additionalContext,
      );

      // Gọi Gemini API
      final response = await _callGeminiAPI(prompt);

      // Parse kết quả
      final classification = _parseResponse(response);

      return classification;
    } catch (e) {
      print('Error classifying record: $e');
      // Trả về kết quả mặc định nếu có lỗi
      return RecordClassification(
        recordType: RecordType.unknown,
        confidence: 0.0,
        reasoning: 'Lỗi khi phân loại: $e',
        isAutoClassified: true,
      );
    }
  }

  /// Xây dựng prompt để gửi đến AI
  String _buildPrompt({
    required String title,
    required String description,
    String? additionalContext,
  }) {
    final contextPart = additionalContext != null && additionalContext.isNotEmpty
        ? '\nThông tin bổ sung: $additionalContext'
        : '';

    return '''
Bạn là một chuyên gia y tế có nhiệm vụ phân loại hồ sơ bệnh án điện tử.

Hãy phân tích hồ sơ y tế dưới đây và xác định loại hồ sơ thuộc nhóm nào trong các nhóm sau:

1. **Xét nghiệm máu** (blood_test): Kết quả xét nghiệm máu, sinh hóa máu, công thức máu, xét nghiệm huyết học
2. **Chẩn đoán hình ảnh** (imaging_diagnosis): Chụp X-quang, CT scan, MRI, siêu âm, nội soi
3. **Toa thuốc** (prescription): Đơn thuốc, kê đơn, hướng dẫn sử dụng thuốc
4. **Khám tổng quát** (general_checkup): Khám sức khỏe tổng quát, khám định kỳ, khám ngoại trú
5. **Hồ sơ nhập viện** (hospitalization): Hồ sơ nhập viện, điều trị nội trú, phẫu thuật

Thông tin hồ sơ:
- Tiêu đề: $title
- Nội dung: $description$contextPart

Hãy trả lời theo định dạng JSON chính xác như sau (không thêm bất kỳ văn bản nào khác):
{
  "recordType": "blood_test|imaging_diagnosis|prescription|general_checkup|hospitalization",
  "confidence": 0.95,
  "reasoning": "Giải thích ngắn gọn tại sao phân loại như vậy"
}

Lưu ý:
- recordType phải là một trong các giá trị: blood_test, imaging_diagnosis, prescription, general_checkup, hospitalization
- confidence là số từ 0.0 đến 1.0 thể hiện độ tin cậy
- reasoning là giải thích ngắn gọn bằng tiếng Việt (tối đa 200 ký tự)
- Chỉ trả về JSON, không thêm markdown code block hay văn bản khác
''';
  }

  /// Gọi Gemini API
  Future<String> _callGeminiAPI(String prompt) async {
    final url = Uri.parse('$_baseUrl/models/$_model:generateContent?key=$apiKey');

    final requestBody = {
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.2, // Giảm temperature để có kết quả nhất quán hơn
        'topK': 1,
        'topP': 0.8,
        'maxOutputTokens': 200,
      },
      'safetySettings': [
        {
          'category': 'HARM_CATEGORY_HARASSMENT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          'category': 'HARM_CATEGORY_HATE_SPEECH',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
      ],
    };

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      
      // Trích xuất text từ response
      if (jsonResponse['candidates'] != null && 
          jsonResponse['candidates'].isNotEmpty) {
        final candidate = jsonResponse['candidates'][0];
        if (candidate['content'] != null && 
            candidate['content']['parts'] != null &&
            candidate['content']['parts'].isNotEmpty) {
          return candidate['content']['parts'][0]['text'] ?? '';
        }
      }
      
      throw Exception('Invalid response format from Gemini API');
    } else {
      throw Exception('Failed to call Gemini API: ${response.statusCode} - ${response.body}');
    }
  }

  /// Parse response từ AI
  RecordClassification _parseResponse(String response) {
    try {
      // Loại bỏ markdown code block nếu có
      String cleanedResponse = response.trim();
      if (cleanedResponse.startsWith('```json')) {
        cleanedResponse = cleanedResponse.substring(7);
      }
      if (cleanedResponse.startsWith('```')) {
        cleanedResponse = cleanedResponse.substring(3);
      }
      if (cleanedResponse.endsWith('```')) {
        cleanedResponse = cleanedResponse.substring(0, cleanedResponse.length - 3);
      }
      cleanedResponse = cleanedResponse.trim();

      final jsonResponse = jsonDecode(cleanedResponse);

      // Parse recordType
      final recordTypeString = jsonResponse['recordType'] as String?;
      RecordType recordType;
      
      switch (recordTypeString?.toLowerCase()) {
        case 'blood_test':
          recordType = RecordType.bloodTest;
          break;
        case 'imaging_diagnosis':
          recordType = RecordType.imagingDiagnosis;
          break;
        case 'prescription':
          recordType = RecordType.prescription;
          break;
        case 'general_checkup':
          recordType = RecordType.generalCheckup;
          break;
        case 'hospitalization':
          recordType = RecordType.hospitalization;
          break;
        default:
          recordType = RecordType.unknown;
      }

      // Parse confidence
      final confidence = (jsonResponse['confidence'] as num?)?.toDouble() ?? 0.0;

      // Parse reasoning
      final reasoning = jsonResponse['reasoning'] as String?;

      return RecordClassification(
        recordType: recordType,
        confidence: confidence.clamp(0.0, 1.0),
        reasoning: reasoning,
        isAutoClassified: true,
      );
    } catch (e) {
      print('Error parsing AI response: $e');
      print('Response was: $response');
      
      // Fallback: Thử phân loại dựa trên từ khóa đơn giản
      return _fallbackClassification(response);
    }
  }

  /// Phân loại dự phòng dựa trên từ khóa đơn giản
  RecordClassification _fallbackClassification(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('xét nghiệm') && lowerText.contains('máu')) {
      return RecordClassification(
        recordType: RecordType.bloodTest,
        confidence: 0.6,
        reasoning: 'Phân loại dự phòng dựa trên từ khóa',
        isAutoClassified: true,
      );
    } else if (lowerText.contains('x-quang') || 
               lowerText.contains('ct') || 
               lowerText.contains('mri') ||
               lowerText.contains('siêu âm')) {
      return RecordClassification(
        recordType: RecordType.imagingDiagnosis,
        confidence: 0.6,
        reasoning: 'Phân loại dự phòng dựa trên từ khóa',
        isAutoClassified: true,
      );
    } else if (lowerText.contains('thuốc') || lowerText.contains('đơn')) {
      return RecordClassification(
        recordType: RecordType.prescription,
        confidence: 0.6,
        reasoning: 'Phân loại dự phòng dựa trên từ khóa',
        isAutoClassified: true,
      );
    } else if (lowerText.contains('nhập viện') || lowerText.contains('nội trú')) {
      return RecordClassification(
        recordType: RecordType.hospitalization,
        confidence: 0.6,
        reasoning: 'Phân loại dự phòng dựa trên từ khóa',
        isAutoClassified: true,
      );
    } else if (lowerText.contains('khám')) {
      return RecordClassification(
        recordType: RecordType.generalCheckup,
        confidence: 0.6,
        reasoning: 'Phân loại dự phòng dựa trên từ khóa',
        isAutoClassified: true,
      );
    }
    
    return RecordClassification(
      recordType: RecordType.unknown,
      confidence: 0.0,
      reasoning: 'Không thể phân loại',
      isAutoClassified: true,
    );
  }

  /// Phân loại nhiều hồ sơ cùng lúc
  Future<List<RecordClassification>> classifyMultipleRecords(
    List<Map<String, String>> records,
  ) async {
    final results = <RecordClassification>[];
    
    for (final record in records) {
      final classification = await classifyRecord(
        title: record['title'] ?? '',
        description: record['description'] ?? '',
        additionalContext: record['additionalContext'],
      );
      results.add(classification);
    }
    
    return results;
  }
}
