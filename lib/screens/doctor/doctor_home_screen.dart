import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ehr_provider.dart';
import '../../providers/access_provider.dart';
import '../../services/auth_service.dart';
import 'package:intl/intl.dart';
import '../common/ehr_record_detail_screen.dart';
import 'create_ehr_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({Key? key}) : super(key: key);

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _DashboardTab(),
    const _PatientsTab(),
    const _CreateRecordTab(),
    const _ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EHR - Doctor Portal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Patients',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Dashboard Tab
class _DashboardTab extends ConsumerWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final records = ref.watch(doctorRecordsProvider);
    final requests = ref.watch(doctorAccessRequestsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Welcome Card
        user.when(
          data: (userData) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Dr. ${userData?.displayName ?? "Doctor"}!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage patient records securely on blockchain',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  if (userData?.specialization != null) ...[
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(userData!.specialization!),
                      avatar: Icon(Icons.medical_services, size: 16),
                      backgroundColor: Colors.blue.shade50,
                    ),
                  ],
                ],
              ),
            ),
          ),
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 16),
        
        // Stats Row
        Row(
          children: [
            Expanded(
              child: records.when(
                data: (recordsList) {
                  // Count unique patients
                  final uniquePatients = recordsList
                      .map((r) => r.patientDID)
                      .toSet()
                      .length;
                  return _StatCard(
                    icon: Icons.people,
                    title: 'Patients',
                    value: uniquePatients.toString(),
                    color: Colors.blue,
                  );
                },
                loading: () => _StatCard(
                  icon: Icons.people,
                  title: 'Patients',
                  value: '...',
                  color: Colors.blue,
                ),
                error: (_, __) => _StatCard(
                  icon: Icons.people,
                  title: 'Patients',
                  value: '0',
                  color: Colors.blue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: records.when(
                data: (recordsList) => _StatCard(
                  icon: Icons.folder,
                  title: 'Records',
                  value: recordsList.length.toString(),
                  color: Colors.green,
                ),
                loading: () => _StatCard(
                  icon: Icons.folder,
                  title: 'Records',
                  value: '...',
                  color: Colors.green,
                ),
                error: (_, __) => _StatCard(
                  icon: Icons.folder,
                  title: 'Records',
                  value: '0',
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: requests.when(
                data: (requestsList) {
                  final pendingCount = requestsList
                      .where((r) => r.status == 'pending')
                      .length;
                  return _StatCard(
                    icon: Icons.pending_actions,
                    title: 'Pending',
                    value: pendingCount.toString(),
                    color: Colors.orange,
                  );
                },
                loading: () => _StatCard(
                  icon: Icons.pending_actions,
                  title: 'Pending',
                  value: '...',
                  color: Colors.orange,
                ),
                error: (_, __) => _StatCard(
                  icon: Icons.pending_actions,
                  title: 'Pending',
                  value: '0',
                  color: Colors.orange,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: requests.when(
                data: (requestsList) {
                  final approvedCount = requestsList
                      .where((r) => r.status == 'approved')
                      .length;
                  return _StatCard(
                    icon: Icons.check_circle,
                    title: 'Approved',
                    value: approvedCount.toString(),
                    color: Colors.purple,
                  );
                },
                loading: () => _StatCard(
                  icon: Icons.check_circle,
                  title: 'Approved',
                  value: '...',
                  color: Colors.purple,
                ),
                error: (_, __) => _StatCard(
                  icon: Icons.check_circle,
                  title: 'Approved',
                  value: '0',
                  color: Colors.purple,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Recent Records
        Text(
          'Recent Records',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        records.when(
          data: (recordsList) {
            if (recordsList.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.folder_open, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'No records created yet',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            
            return Column(
              children: recordsList.take(3).map((record) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Icon(Icons.folder, color: Colors.green),
                    ),
                    title: Text(record.metadata.title),
                    subtitle: Text(
                      'Patient: ${record.patientDID.length > 15 ? record.patientDID.substring(0, 15) : record.patientDID}...\n'
                      '${DateFormat('MMM dd, yyyy').format(record.createdAt)}',
                    ),
                    trailing: Icon(Icons.chevron_right),
                    isThreeLine: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EHRRecordDetailScreen(record: record),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error loading records: $error'),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// Patients Tab
class _PatientsTab extends StatelessWidget {
  const _PatientsTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search patients...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No patients yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Request access to view patient records',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Create Record Tab
class _CreateRecordTab extends StatelessWidget {
  const _CreateRecordTab();

  @override
  Widget build(BuildContext context) {
    return const CreateEHRScreen();
  }
}

// Profile Tab
class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return user.when(
      data: (userData) {
        if (userData == null) {
          return const Center(child: Text('No user data'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.blue.shade100,
                      child: Icon(Icons.medical_services, size: 40, color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Dr. ${userData.displayName ?? "Doctor"}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userData.email,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(userData.role.toUpperCase()),
                      avatar: Icon(Icons.medical_services, size: 16),
                      backgroundColor: Colors.blue.shade50,
                    ),
                    if (userData.specialization != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Specialization: ${userData.specialization}',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // User Info
            if (userData.phoneNumber != null) ...[
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Phone'),
                subtitle: Text(userData.phoneNumber!),
              ),
            ],
            if (userData.address != null) ...[
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Hospital Address'),
                subtitle: Text(userData.address!),
              ),
            ],
            
            const Divider(),
            
            // Menu Items
            ListTile(
              leading: const Icon(Icons.key),
              title: const Text('My DID'),
              subtitle: Text(
                userData.did.length > 30 
                    ? '${userData.did.substring(0, 30)}...' 
                    : userData.did,
                style: TextStyle(fontSize: 12, fontFamily: 'monospace'),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  // TODO: Copy to clipboard
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('DID copied to clipboard')),
                  );
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.local_hospital),
              title: const Text('Hospital Info'),
              subtitle: const Text('Update hospital details'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Edit hospital info
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Navigate to settings
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                await AuthService().logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
    );
  }
}
