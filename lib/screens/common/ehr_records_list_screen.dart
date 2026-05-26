import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/ehr_record_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firebase_service.dart';
import 'ehr_record_detail_screen.dart';

class EHRRecordsListScreen extends ConsumerStatefulWidget {
  const EHRRecordsListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EHRRecordsListScreen> createState() => _EHRRecordsListScreenState();
}

class _EHRRecordsListScreenState extends ConsumerState<EHRRecordsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'all';
  
  final List<Map<String, dynamic>> _recordTypes = [
    {'value': 'all', 'label': 'Tất cả', 'icon': Icons.all_inclusive},
    {'value': 'checkup', 'label': 'Khám tổng quát', 'icon': Icons.health_and_safety},
    {'value': 'test_result', 'label': 'Xét nghiệm', 'icon': Icons.science},
    {'value': 'prescription', 'label': 'Đơn thuốc', 'icon': Icons.medication},
    {'value': 'diagnosis', 'label': 'Chẩn đoán', 'icon': Icons.medical_information},
    {'value': 'surgery', 'label': 'Phẫu thuật', 'icon': Icons.local_hospital},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).value;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ bệnh án'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterDialog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm hồ sơ...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // Filter Chips
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _recordTypes.length,
              itemBuilder: (context, index) {
                final type = _recordTypes[index];
                final isSelected = _selectedType == type['value'];
                
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(type['label']),
                    avatar: Icon(
                      type['icon'],
                      size: 18,
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = type['value'];
                      });
                    },
                    selectedColor: _getTypeColor(type['value']),
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Records List
          Expanded(
            child: currentUser == null
                ? const Center(child: CircularProgressIndicator())
                : StreamBuilder<List<EHRRecordModel>>(
                    stream: FirebaseService().getPatientRecordsStream(currentUser.did),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, size: 48, color: Colors.red),
                              const SizedBox(height: 16),
                              Text('Lỗi: ${snapshot.error}'),
                            ],
                          ),
                        );
                      }

                      var records = snapshot.data ?? [];

                      // Filter by type
                      if (_selectedType != 'all') {
                        records = records.where((r) => r.metadata.recordType == _selectedType).toList();
                      }

                      // Filter by search query
                      if (_searchQuery.isNotEmpty) {
                        records = records.where((r) {
                          return r.metadata.title.toLowerCase().contains(_searchQuery) ||
                              (r.metadata.description?.toLowerCase().contains(_searchQuery) ?? false) ||
                              (r.metadata.diagnosis?.toLowerCase().contains(_searchQuery) ?? false);
                        }).toList();
                      }

                      if (records.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder_open, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isNotEmpty || _selectedType != 'all'
                                    ? 'Không tìm thấy hồ sơ'
                                    : 'Chưa có hồ sơ bệnh án',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Group records by type
                      final groupedRecords = <String, List<EHRRecordModel>>{};
                      for (var record in records) {
                        final type = record.metadata.recordType;
                        if (!groupedRecords.containsKey(type)) {
                          groupedRecords[type] = [];
                        }
                        groupedRecords[type]!.add(record);
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: groupedRecords.length,
                        itemBuilder: (context, index) {
                          final type = groupedRecords.keys.elementAt(index);
                          final typeRecords = groupedRecords[type]!;
                          
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (index > 0) const SizedBox(height: 16),
                              
                              // Section Header
                              Padding(
                                padding: const EdgeInsets.only(left: 4, bottom: 8),
                                child: Row(
                                  children: [
                                    Icon(
                                      _getTypeIcon(type),
                                      color: _getTypeColor(type),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _getTypeLabel(type),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: _getTypeColor(type),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _getTypeColor(type).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${typeRecords.length}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: _getTypeColor(type),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Records in this category
                              ...typeRecords.map((record) => _buildRecordCard(context, record)),
                            ],
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, EHRRecordModel record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EHRRecordDetailScreen(record: record),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTypeColor(record.metadata.recordType).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTypeIcon(record.metadata.recordType),
                      color: _getTypeColor(record.metadata.recordType),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.metadata.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd/MM/yyyy HH:mm').format(record.metadata.visitDate),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              
              if (record.metadata.description != null) ...[
                const SizedBox(height: 12),
                Text(
                  record.metadata.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],

              if (record.metadata.diagnosis != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Chẩn đoán: ${record.metadata.diagnosis}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bộ lọc'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Chọn loại hồ sơ:'),
            const SizedBox(height: 16),
            ..._recordTypes.map((type) => RadioListTile<String>(
              title: Row(
                children: [
                  Icon(type['icon'], size: 20),
                  const SizedBox(width: 8),
                  Text(type['label']),
                ],
              ),
              value: type['value'],
              groupValue: _selectedType,
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
                Navigator.pop(context);
              },
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'checkup':
        return Icons.health_and_safety;
      case 'test_result':
        return Icons.science;
      case 'prescription':
        return Icons.medication;
      case 'diagnosis':
        return Icons.medical_information;
      case 'surgery':
        return Icons.local_hospital;
      default:
        return Icons.folder;
    }
  }

  String _getTypeLabel(String type) {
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

  Color _getTypeColor(String type) {
    switch (type) {
      case 'checkup':
      case 'all':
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
}
