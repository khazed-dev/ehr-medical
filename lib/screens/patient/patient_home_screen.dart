import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ehr_provider.dart';
import '../../providers/access_provider.dart';
import '../../services/auth_service.dart';
import 'package:intl/intl.dart';
import '../common/ehr_record_detail_screen.dart';
import '../common/ehr_records_list_screen.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({Key? key}) : super(key: key);

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _DashboardTab(),
    const _RecordsTab(),
    const _AccessTab(),
    const _ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EHR - Patient Portal'),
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
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Records',
          ),
          NavigationDestination(
            icon: Icon(Icons.security_outlined),
            selectedIcon: Icon(Icons.security),
            label: 'Access',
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
    final records = ref.watch(patientRecordsProvider);
    final requests = ref.watch(patientAccessRequestsProvider);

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
                    'Welcome Back, ${userData?.displayName ?? "User"}!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your medical records are secure on blockchain',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  if (userData?.did != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'DID: ${userData!.did.length > 20 ? userData.did.substring(0, 20) : userData.did}...',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                        fontFamily: 'monospace',
                      ),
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
                data: (recordsList) => _StatCard(
                  icon: Icons.folder,
                  title: 'Records',
                  value: recordsList.length.toString(),
                  color: Colors.blue,
                ),
                loading: () => _StatCard(
                  icon: Icons.folder,
                  title: 'Records',
                  value: '...',
                  color: Colors.blue,
                ),
                error: (_, __) => _StatCard(
                  icon: Icons.folder,
                  title: 'Records',
                  value: '0',
                  color: Colors.blue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: requests.when(
                data: (requestsList) => _StatCard(
                  icon: Icons.pending_actions,
                  title: 'Requests',
                  value: requestsList.length.toString(),
                  color: Colors.orange,
                ),
                loading: () => _StatCard(
                  icon: Icons.pending_actions,
                  title: 'Requests',
                  value: '...',
                  color: Colors.orange,
                ),
                error: (_, __) => _StatCard(
                  icon: Icons.pending_actions,
                  title: 'Requests',
                  value: '0',
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Recent Records
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Records',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EHRRecordsListScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Xem tất cả'),
            ),
          ],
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
                        Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'No medical records yet',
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
                      child: Icon(Icons.folder_outlined),
                    ),
                    title: Text(record.metadata.title),
                    subtitle: Text(
                      DateFormat('MMM dd, yyyy').format(record.createdAt),
                    ),
                    trailing: Icon(Icons.chevron_right),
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

// Records Tab
class _RecordsTab extends ConsumerWidget {
  const _RecordsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(patientRecordsProvider);

    return records.when(
      data: (recordsList) {
        if (recordsList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No medical records yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Records created by doctors will appear here',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: recordsList.length,
          itemBuilder: (context, index) {
            final record = recordsList[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Icon(Icons.folder_outlined, color: Colors.blue),
                ),
                title: Text(
                  record.metadata.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Type: ${record.metadata.recordType}'),
                    Text(
                      'Created: ${DateFormat('MMM dd, yyyy HH:mm').format(record.createdAt)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: Icon(Icons.chevron_right),
                isThreeLine: true,
                onTap: () {
                  // TODO: Navigate to record detail
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error loading records'),
            Text(error.toString(), style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// Access Tab
class _AccessTab extends ConsumerWidget {
  const _AccessTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(patientAccessRequestsProvider);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Requests'),
              Tab(text: 'Grants'),
            ],
          ),
          Expanded(
            child: requests.when(
              data: (requestsList) {
                final pendingRequests = requestsList
                    .where((req) => req.status == 'pending')
                    .toList();
                final grantedRequests = requestsList
                    .where((req) => req.status == 'approved')
                    .toList();

                return TabBarView(
                  children: [
                    // Requests
                    _buildRequestsList(context, pendingRequests, true),
                    // Grants
                    _buildRequestsList(context, grantedRequests, false),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text('Error loading requests'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList(BuildContext context, List requests, bool isPending) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPending ? Icons.inbox_outlined : Icons.check_circle_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isPending ? 'No access requests' : 'No active grants',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isPending ? Colors.orange.shade100 : Colors.green.shade100,
              child: Icon(
                isPending ? Icons.pending_actions : Icons.check_circle,
                color: isPending ? Colors.orange : Colors.green,
              ),
            ),
            title: Text(isPending ? 'Access Request' : 'Granted Access'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Doctor: ${request.doctorDID.length > 15 ? request.doctorDID.substring(0, 15) : request.doctorDID}...'),
                if (request.purpose != null)
                  Text('Purpose: ${request.purpose}'),
                Text(
                  isPending
                      ? DateFormat('MMM dd, yyyy').format(request.requestedAt)
                      : request.expiresAt != null
                          ? 'Expires: ${DateFormat('MMM dd, yyyy').format(request.expiresAt!)}'
                          : '',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            trailing: isPending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.check, color: Colors.green),
                        onPressed: () {
                          // TODO: Approve request
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.red),
                        onPressed: () {
                          // TODO: Reject request
                        },
                      ),
                    ],
                  )
                : IconButton(
                    icon: Icon(Icons.block, color: Colors.red),
                    onPressed: () {
                      // TODO: Revoke access
                    },
                  ),
            isThreeLine: true,
          ),
        );
      },
    );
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
                      child: Icon(Icons.person, size: 40, color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      userData.displayName ?? 'Patient',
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
                      avatar: Icon(Icons.person, size: 16),
                      backgroundColor: Colors.blue.shade50,
                    ),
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
                title: const Text('Address'),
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
              leading: const Icon(Icons.qr_code),
              title: const Text('QR Code'),
              subtitle: const Text('Show your QR code'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Show QR code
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
