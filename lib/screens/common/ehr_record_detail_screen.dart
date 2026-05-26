import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/ehr_record_model.dart';
import '../../providers/auth_provider.dart';

class EHRRecordDetailScreen extends ConsumerWidget {
  final EHRRecordModel record;

  const EHRRecordDetailScreen({
    Key? key,
    required this.record,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).value;
    final isPatient = currentUser?.role == 'patient';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết hồ sơ bệnh án'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              _shareRecord(context);
            },
          ),
          if (isPatient)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'grant_access') {
                  _showGrantAccessDialog(context);
                } else if (value == 'revoke_access') {
                  _showRevokeAccessDialog(context);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'grant_access',
                  child: Row(
                    children: [
                      Icon(Icons.person_add),
                      SizedBox(width: 8),
                      Text('Cấp quyền truy cập'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'revoke_access',
                  child: Row(
                    children: [
                      Icon(Icons.person_remove),
                      SizedBox(width: 8),
                      Text('Thu hồi quyền truy cập'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _getRecordTypeIcon(record.metadata.recordType),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.metadata.title,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getRecordTypeLabel(record.metadata.recordType),
                                style: TextStyle(
                                  color: _getRecordTypeColor(record.metadata.recordType),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildInfoRow('Ngày khám', DateFormat('dd/MM/yyyy HH:mm').format(record.metadata.visitDate)),
                    _buildInfoRow('Ngày tạo', DateFormat('dd/MM/yyyy HH:mm').format(record.createdAt)),
                    _buildInfoRow('Cập nhật lần cuối', DateFormat('dd/MM/yyyy HH:mm').format(record.updatedAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Blockchain Info
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Thông tin Blockchain',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildCopyableField('Record ID', record.recordId),
                    _buildCopyableField('Patient DID', record.patientDID),
                    _buildCopyableField('Doctor DID', record.doctorDID),
                    _buildCopyableField('Data Hash', record.dataHash),
                    if (record.blockchainTxHash != null)
                      _buildCopyableField('TX Hash', record.blockchainTxHash!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Medical Information
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin y tế',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    
                    if (record.metadata.description != null) ...[
                      _buildSectionTitle('Mô tả'),
                      _buildSectionContent(record.metadata.description!),
                      const SizedBox(height: 16),
                    ],

                    if (record.metadata.symptoms != null) ...[
                      _buildSectionTitle('Triệu chứng'),
                      _buildSectionContent(record.metadata.symptoms!),
                      const SizedBox(height: 16),
                    ],

                    if (record.metadata.diagnosis != null) ...[
                      _buildSectionTitle('Chẩn đoán'),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Text(
                          record.metadata.diagnosis!,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (record.metadata.treatment != null) ...[
                      _buildSectionTitle('Điều trị'),
                      _buildSectionContent(record.metadata.treatment!),
                      const SizedBox(height: 16),
                    ],

                    if (record.metadata.prescription != null) ...[
                      _buildSectionTitle('Đơn thuốc'),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.medication, color: Colors.green.shade700),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                record.metadata.prescription!,
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (record.metadata.attachments != null && record.metadata.attachments!.isNotEmpty) ...[
                      _buildSectionTitle('File đính kèm'),
                      ...record.metadata.attachments!.map((attachment) => 
                        ListTile(
                          leading: const Icon(Icons.attach_file),
                          title: Text(attachment),
                          trailing: const Icon(Icons.download),
                          onTap: () {
                            // TODO: Download attachment
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Storage Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lưu trữ',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.cloud, color: Colors.grey.shade600),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Dữ liệu được mã hóa và lưu trữ an toàn',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'URI: ${record.storageURI}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyableField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  value.length > 40 ? '${value.substring(0, 40)}...' : value,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 16),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSectionContent(String content) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        content,
        style: const TextStyle(fontSize: 15),
      ),
    );
  }

  Widget _getRecordTypeIcon(String type) {
    IconData iconData;
    Color color;

    switch (type) {
      case 'checkup':
        iconData = Icons.health_and_safety;
        color = Colors.blue;
        break;
      case 'test_result':
        iconData = Icons.science;
        color = Colors.purple;
        break;
      case 'prescription':
        iconData = Icons.medication;
        color = Colors.green;
        break;
      case 'diagnosis':
        iconData = Icons.medical_information;
        color = Colors.orange;
        break;
      case 'surgery':
        iconData = Icons.local_hospital;
        color = Colors.red;
        break;
      default:
        iconData = Icons.folder;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(iconData, color: color, size: 32),
    );
  }

  String _getRecordTypeLabel(String type) {
    switch (type) {
      case 'checkup':
        return 'Khám tổng quát';
      case 'test_result':
        return 'Kết quả xét nghiệm';
      case 'prescription':
        return 'Đơn thuốc';
      case 'diagnosis':
        return 'Chẩn đoán';
      case 'surgery':
        return 'Phẫu thuật';
      default:
        return 'Hồ sơ khác';
    }
  }

  Color _getRecordTypeColor(String type) {
    switch (type) {
      case 'checkup':
        return Colors.blue;
      case 'test_result':
        return Colors.purple;
      case 'prescription':
        return Colors.green;
      case 'diagnosis':
        return Colors.orange;
      case 'surgery':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _shareRecord(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chức năng chia sẻ đang được phát triển')),
    );
  }

  void _showGrantAccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cấp quyền truy cập'),
        content: const Text('Chức năng cấp quyền truy cập đang được phát triển'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showRevokeAccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thu hồi quyền truy cập'),
        content: const Text('Chức năng thu hồi quyền đang được phát triển'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
