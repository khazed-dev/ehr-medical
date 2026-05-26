import 'package:flutter/material.dart';
import '../models/record_classification_model.dart';
import '../utils/ai_classification_helper.dart';
import '../config/app_config.dart';

/// Demo screen để test chức năng AI Classification
class AIClassificationDemoScreen extends StatefulWidget {
  const AIClassificationDemoScreen({Key? key}) : super(key: key);

  @override
  State<AIClassificationDemoScreen> createState() => _AIClassificationDemoScreenState();
}

class _AIClassificationDemoScreenState extends State<AIClassificationDemoScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _symptomsController = TextEditingController();
  
  final _helper = AIClassificationHelper();
  RecordClassification? _classification;
  bool _isClassifying = false;
  String? _errorMessage;

  // Sample data để test nhanh
  final List<Map<String, String>> _sampleData = [
    {
      'title': 'Kết quả xét nghiệm máu tổng quát',
      'description': 'Xét nghiệm công thức máu, sinh hóa máu, đường huyết',
      'diagnosis': 'Thiếu máu nhẹ',
      'symptoms': 'Mệt mỏi, chóng mặt',
    },
    {
      'title': 'Chụp X-quang tim phổi',
      'description': 'Chụp X-quang ngực để kiểm tra tình trạng phổi và tim',
      'diagnosis': 'Viêm phổi nhẹ',
      'symptoms': 'Ho khan, sốt nhẹ',
    },
    {
      'title': 'Đơn thuốc điều trị viêm họng',
      'description': 'Kê đơn thuốc kháng sinh và thuốc giảm đau',
      'diagnosis': 'Viêm họng cấp',
      'symptoms': 'Đau họng, khó nuốt',
    },
    {
      'title': 'Khám sức khỏe định kỳ',
      'description': 'Khám tổng quát, đo huyết áp, cân nặng, chiều cao',
      'diagnosis': 'Sức khỏe tốt',
      'symptoms': 'Không có triệu chứng bất thường',
    },
    {
      'title': 'Nhập viện điều trị viêm phổi',
      'description': 'Bệnh nhân nhập viện để điều trị viêm phổi nặng, cần theo dõi sát',
      'diagnosis': 'Viêm phổi nặng',
      'symptoms': 'Sốt cao, khó thở, đau ngực',
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _diagnosisController.dispose();
    _symptomsController.dispose();
    super.dispose();
  }

  Future<void> _classifyRecord() async {
    if (_titleController.text.isEmpty || _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tiêu đề và mô tả'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isClassifying = true;
      _errorMessage = null;
      _classification = null;
    });

    try {
      final classification = await _helper.classifyBeforeSave(
        title: _titleController.text,
        description: _descriptionController.text,
        diagnosis: _diagnosisController.text.isEmpty ? null : _diagnosisController.text,
        symptoms: _symptomsController.text.isEmpty ? null : _symptomsController.text,
      );

      setState(() {
        _classification = classification;
        _isClassifying = false;
      });

      if (classification != null && 
          AIClassificationHelper.isValidClassification(classification)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AIClassificationHelper.getClassificationMessage(classification),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isClassifying = false;
        _errorMessage = 'Lỗi khi phân loại: $e';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _loadSampleData(int index) {
    if (index >= 0 && index < _sampleData.length) {
      final sample = _sampleData[index];
      setState(() {
        _titleController.text = sample['title'] ?? '';
        _descriptionController.text = sample['description'] ?? '';
        _diagnosisController.text = sample['diagnosis'] ?? '';
        _symptomsController.text = sample['symptoms'] ?? '';
        _classification = null;
        _errorMessage = null;
      });
    }
  }

  void _clearForm() {
    setState(() {
      _titleController.clear();
      _descriptionController.clear();
      _diagnosisController.clear();
      _symptomsController.clear();
      _classification = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Classification Demo'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearForm,
            tooltip: 'Xóa form',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status card
            _buildStatusCard(),
            const SizedBox(height: 16),

            // Sample data buttons
            _buildSampleDataSection(),
            const SizedBox(height: 24),

            // Input form
            _buildInputForm(),
            const SizedBox(height: 24),

            // Classify button
            _buildClassifyButton(),
            const SizedBox(height: 24),

            // Result card
            if (_classification != null) _buildResultCard(),
            
            // Error message
            if (_errorMessage != null) _buildErrorCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      color: AppConfig.isGeminiConfigured ? Colors.green[50] : Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              AppConfig.isGeminiConfigured ? Icons.check_circle : Icons.warning,
              color: AppConfig.isGeminiConfigured ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConfig.isGeminiConfigured
                        ? 'Gemini API đã được cấu hình'
                        : 'Gemini API chưa được cấu hình',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (!AppConfig.isGeminiConfigured)
                    const Text(
                      'Vui lòng cấu hình GEMINI_API_KEY',
                      style: TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSampleDataSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dữ liệu mẫu:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < _sampleData.length; i++)
              ElevatedButton(
                onPressed: () => _loadSampleData(i),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[100],
                  foregroundColor: Colors.blue[900],
                ),
                child: Text(_getSampleButtonLabel(i)),
              ),
          ],
        ),
      ],
    );
  }

  String _getSampleButtonLabel(int index) {
    switch (index) {
      case 0: return '🩸 Xét nghiệm máu';
      case 1: return '🔬 Chẩn đoán hình ảnh';
      case 2: return '💊 Toa thuốc';
      case 3: return '🏥 Khám tổng quát';
      case 4: return '🛏️ Nhập viện';
      default: return 'Sample $index';
    }
  }

  Widget _buildInputForm() {
    return Column(
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Tiêu đề *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.title),
          ),
          maxLines: 1,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Mô tả *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _diagnosisController,
          decoration: const InputDecoration(
            labelText: 'Chẩn đoán (tùy chọn)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.medical_services),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _symptomsController,
          decoration: const InputDecoration(
            labelText: 'Triệu chứng (tùy chọn)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.sick),
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildClassifyButton() {
    return ElevatedButton.icon(
      onPressed: (_isClassifying || !AppConfig.isGeminiConfigured) 
          ? null 
          : _classifyRecord,
      icon: _isClassifying
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.auto_awesome),
      label: Text(
        _isClassifying ? 'Đang phân loại...' : 'Phân loại tự động với AI',
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(16),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildResultCard() {
    final classification = _classification!;
    final icon = AIClassificationHelper.getIconForRecordType(classification.recordType);
    final colorHex = AIClassificationHelper.getColorForRecordType(classification.recordType);
    final color = _parseColor(colorHex);

    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: color, width: 6),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    icon,
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kết quả phân loại:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          classification.recordType.displayName,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildInfoRow(
                'Độ tin cậy:',
                '${(classification.confidence * 100).toStringAsFixed(1)}%',
                icon: Icons.verified,
              ),
              const SizedBox(height: 8),
              _buildInfoRow(
                'Mô tả:',
                classification.recordType.description,
                icon: Icons.info_outline,
              ),
              if (classification.reasoning != null) ...[
                const SizedBox(height: 8),
                _buildInfoRow(
                  'Lý do:',
                  classification.reasoning!,
                  icon: Icons.lightbulb_outline,
                ),
              ],
              const SizedBox(height: 8),
              _buildInfoRow(
                'Thời gian:',
                _formatDateTime(classification.classifiedAt),
                icon: Icons.access_time,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {required IconData icon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
           '${dateTime.hour.toString().padLeft(2, '0')}:'
           '${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
