import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';

class CreateEHRScreen extends ConsumerStatefulWidget {
  const CreateEHRScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CreateEHRScreen> createState() => _CreateEHRScreenState();
}

class _CreateEHRScreenState extends ConsumerState<CreateEHRScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientDIDController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _prescriptionController = TextEditingController();
  
  String _recordType = 'checkup';
  DateTime _visitDate = DateTime.now();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _recordTypes = [
    {'value': 'checkup', 'label': 'Khám tổng quát', 'icon': Icons.health_and_safety},
    {'value': 'test_result', 'label': 'Kết quả xét nghiệm', 'icon': Icons.science},
    {'value': 'prescription', 'label': 'Đơn thuốc', 'icon': Icons.medication},
    {'value': 'diagnosis', 'label': 'Chẩn đoán', 'icon': Icons.medical_information},
    {'value': 'surgery', 'label': 'Phẫu thuật', 'icon': Icons.local_hospital},
  ];

  @override
  void dispose() {
    _patientDIDController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _symptomsController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _prescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo hồ sơ bệnh án mới'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Card
                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue.shade700),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Hồ sơ sẽ được mã hóa và lưu trữ an toàn trên blockchain',
                                style: TextStyle(color: Colors.blue.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Patient DID
                    TextFormField(
                      controller: _patientDIDController,
                      decoration: const InputDecoration(
                        labelText: 'Patient DID *',
                        hintText: 'did:ehr:patient001',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập Patient DID';
                        }
                        if (!value.startsWith('did:ehr:patient')) {
                          return 'DID không hợp lệ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Record Type
                    DropdownButtonFormField<String>(
                      value: _recordType,
                      decoration: const InputDecoration(
                        labelText: 'Loại hồ sơ *',
                        prefixIcon: Icon(Icons.category),
                        border: OutlineInputBorder(),
                      ),
                      items: _recordTypes.map((type) {
                        return DropdownMenuItem<String>(
                          value: type['value'] as String,
                          child: Row(
                            children: [
                              Icon(type['icon'] as IconData, size: 20),
                              const SizedBox(width: 8),
                              Text(type['label'] as String),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _recordType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Tiêu đề *',
                        hintText: 'Khám tổng quát định kỳ',
                        prefixIcon: Icon(Icons.title),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập tiêu đề';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Visit Date
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Ngày khám'),
                      subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(_visitDate)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _visitDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(_visitDate),
                          );
                          if (time != null) {
                            setState(() {
                              _visitDate = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả',
                        hintText: 'Mô tả chi tiết về buổi khám...',
                        prefixIcon: Icon(Icons.description),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    // Symptoms
                    TextFormField(
                      controller: _symptomsController,
                      decoration: const InputDecoration(
                        labelText: 'Triệu chứng',
                        hintText: 'Các triệu chứng bệnh nhân gặp phải...',
                        prefixIcon: Icon(Icons.sick),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    // Diagnosis
                    TextFormField(
                      controller: _diagnosisController,
                      decoration: InputDecoration(
                        labelText: 'Chẩn đoán *',
                        hintText: 'Kết quả chẩn đoán...',
                        prefixIcon: const Icon(Icons.medical_information),
                        border: const OutlineInputBorder(),
                        fillColor: Colors.orange.shade50,
                        filled: true,
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập chẩn đoán';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Treatment
                    TextFormField(
                      controller: _treatmentController,
                      decoration: const InputDecoration(
                        labelText: 'Điều trị',
                        hintText: 'Phương pháp điều trị...',
                        prefixIcon: Icon(Icons.healing),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    // Prescription
                    TextFormField(
                      controller: _prescriptionController,
                      decoration: InputDecoration(
                        labelText: 'Đơn thuốc',
                        hintText: 'Các loại thuốc và liều lượng...',
                        prefixIcon: const Icon(Icons.medication),
                        border: const OutlineInputBorder(),
                        fillColor: Colors.green.shade50,
                        filled: true,
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 32),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _createEHR,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Tạo hồ sơ'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _createEHR() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = ref.read(currentUserProvider).value;
      if (currentUser == null) {
        throw Exception('User not logged in');
      }

      // TODO: Integrate with blockchain and Firebase
      // For now, just show success message
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hồ sơ đã được tạo thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
