// lib/widgets/shared_dashboard.dart
import 'package:flutter/material.dart';
import '../models/notificationsModel.dart';
import '../models/stats_model.dart';
import '../models/users_model.dart';
import '../models/API/api_service.dart';
import '../../auth/login_page.dart';

class SharedDashboard extends StatefulWidget {
  final StatsModel data;
  final VoidCallback onServicesTap;
  final VoidCallback onClientsTap;
  final VoidCallback onRepairsTap;
  final bool isAdmin;
  final GlobalKey<ScaffoldState> scaffoldKey;

  SharedDashboard({
    super.key,
    required this.data,
    required this.onServicesTap,
    required this.onClientsTap,
    required this.onRepairsTap,
    required this.isAdmin,
    required this.scaffoldKey,
  });

  @override
  State<SharedDashboard> createState() => _SharedDashboardState();
}

class _SharedDashboardState extends State<SharedDashboard> {
  @override
  void initState() {
    super.initState();
    loadUnreadCount();
  }

  int unreadCount = 0;

  Future<void> loadUnreadCount() async {
    final count = await APIService.fetchUnreadNotificationCount('null');
    print('✅ count is: $count');
    setState(() {
      unreadCount = count;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: widget.scaffoldKey,
      appBar: AppBar(
        title: const Text(
          'Repair Shop Dashboard',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
        backgroundColor: Colors.blue[400],
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu,
                color: Colors.white, size: 28), // style it here
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                  icon: const Icon(
                    Icons.notifications,
                    color: Colors.white,
                  ),
                  onPressed: () async {
                    await APIService.markAllNotificationsAsRead('null');
                    setState(() {
                      unreadCount = 0;
                    });

                    _showNotifications(context);
                  }),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          )
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildStatCard(
                    'Services', widget.data.totalServices, Colors.blue),
                _buildStatCard(
                    'Total Clients', widget.data.totalClients, Colors.green),
                _buildStatCard('Pending Repairs', widget.data.pendingRepairs,
                    Colors.orange),
                _buildStatCard('Approved Repairs', widget.data.approvedRepairs,
                    Colors.teal),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Quick Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(Icons.add, 'New Service',
                    onPressed: widget.onServicesTap),
                _buildActionButton(Icons.people, 'Clients',
                    onPressed: widget.onClientsTap),
                _buildActionButton(Icons.build, 'Repairs',
                    onPressed: widget.onRepairsTap),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Repair Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildStatusCard(
                    'In-Progress', widget.data.inProgressRepairs, Colors.amber),
                _buildStatusCard(
                    'Checking', widget.data.checkingRepairs, Colors.purple),
                _buildStatusCard('Done', widget.data.doneRepairs, Colors.green),
                _buildStatusCard(
                    'Cancelled', widget.data.cancelledRepairs, Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text('$count',
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String status, int count, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                    width: 12,
                    height: 12,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(status,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 8),
            Text('$count',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label,
      {required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          CircleAvatar(
              radius: 24,
              backgroundColor: Colors.blue.shade50,
              child: Icon(icon, color: Colors.blue)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: FutureBuilder<UserModel?>(
        future: APIService().getLoggedInUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('User data not available'));
          }

          final user = snapshot.data!;
          final fullName =
              '${user.firstname} ${user.middlename} ${user.lastname}';

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.blue.shade700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.blue,
                      child: user.firstname.isNotEmpty
                          ? Text(
                              user.firstname[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 24),
                            )
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Text(fullName,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 18)),
                    Text(user.type,
                        style: TextStyle(color: Colors.white.withOpacity(0.8))),
                  ],
                ),
              ),
              _drawerItem(Icons.person, 'Profile', '/profile', context),
              if (widget.isAdmin)
                _drawerItem(Icons.people_outline, 'Users', '/users', context),
              _drawerItem(Icons.build, 'Repair List', '/repairs', context),
              _drawerItem(Icons.miscellaneous_services, 'Services', '/services',
                  context),
              _drawerItem(Icons.handyman, 'Materials', '/materials', context),
              _drawerItem(Icons.category, 'Variants', '/variants', context),
              _drawerItem(Icons.people, 'Client List', '/clients', context),
              _drawerItem(Icons.request_quote_sharp, 'Repair Requests',
                  '/request', context),
              if (widget.isAdmin)
                _drawerItem(
                    Icons.analytics, 'Analytics', '/analytics', context),
              const Divider(),
              _drawerItem(Icons.logout, 'Logout', '/logout', context,
                  isLogout: true),
            ],
          );
        },
      ),
    );
  }

  Widget _drawerItem(
      IconData icon, String title, String route, BuildContext context,
      {bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.red : null),
      title: Text(title, style: TextStyle(color: isLogout ? Colors.red : null)),
      onTap: () => isLogout ? _logout(context) : _navigateTo(context, route),
    );
  }

  void _navigateTo(BuildContext context, String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const LoginPage()));
            },
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, scrollController) {
          return FutureBuilder<List<NotificationsModel>>(
            future: APIService().fetchNotifications(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No notifications found.'));
              }

              final notifications = snapshot.data!;

              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];

                  return ListTile(
                    leading: Icon(
                      _getIconForMessage(notif.message!),
                      color: Colors.blueAccent,
                    ),
                    title: Text(notif.message!),
                    subtitle: Text(_formatDate(notif.createdAt!)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  IconData _getIconForMessage(String message) {
    if (message.toLowerCase().contains('payment')) return Icons.payment;
    if (message.toLowerCase().contains('repair') &&
        message.toLowerCase().contains('completed')) {
      return Icons.verified;
    }
    if (message.toLowerCase().contains('new repair')) {
      return Icons.notification_important;
    }
    return Icons.notifications; // default
  }

  String _formatDate(String? date) {
    if (date == null) return 'Unknown date';
    final parsedDate =
        DateTime.parse(date).toLocal(); // Or .toLocal() if needed
    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}  '
        '${parsedDate.hour.toString().padLeft(2, '0')}:'
        '${parsedDate.minute.toString().padLeft(2, '0')}:'
        '${parsedDate.second.toString().padLeft(2, '0')}';
  }
}
