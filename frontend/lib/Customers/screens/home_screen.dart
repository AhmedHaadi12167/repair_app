import 'package:flutter/material.dart';
import 'package:frontend/models/API/api_service.dart';
import 'package:frontend/models/services_model.dart';
import 'package:frontend/models/users_model.dart';
import '../../models/notificationsModel.dart';
import '../widgets/service_card.dart';
import '../styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

IconData getServiceIcon(String name) {
  switch (name.toLowerCase()) {
    case 'network troubleshooting':
      return Icons.network_cell_sharp;
    case 'fixing screens and ink':
      return Icons.phone_android;
    case 'charging & battery issues':
      return Icons.battery_charging_full;
    case 'wi-fi connectivity problems':
      return Icons.wifi_sharp;
    default:
      return Icons.miscellaneous_services; // Default icon if no match found
  }
}

class _HomeScreenState extends State<HomeScreen> {
  List<ServicesModel> services = [];
  bool isLoading = true;
  UserModel? user;

  List<NotificationsModel> userNotifications = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  int unreadCount = 0;

  Future<void> _loadInitialData() async {
    final fetchedServices = await APIService().getServices();
    final fetchedUser = await APIService().getLoggedInUser();
    final notifications =
        await APIService().getNotificationByUserId(fetchedUser!.id);

    setState(() {
      services = fetchedServices;
      user = fetchedUser;
      userNotifications = notifications;
      unreadCount = notifications.where((n) => n.isRead == 0).length;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      body: Column(
        children: [
          // Beautiful Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 50,
              left: 24,
              right: 24,
              bottom: 24,
            ),
            decoration: BoxDecoration(
              gradient: CustomerStyles.headerGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${user?.firstname}!',
                          style: CustomerStyles.headerTextStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'What service do you need today?',
                          style: CustomerStyles.headerSubtitleStyle,
                        ),
                      ],
                    ),
                    Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications,
                              color: Colors.white),
                          onPressed: () async {
                            // final prefs = await SharedPreferences.getInstance();
                            final userId = await APIService().getLoggedInUser();

                            if (userId != null) {
                              await APIService.markAllNotificationsAsRead(
                                  userId.toString());
                              setState(() {
                                unreadCount = 0;
                              });

                              _showNotifications(context);
                            }
                          },
                        ),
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
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search services...',
                      hintStyle: const TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Colors.white),
                      suffixIcon: Icon(Icons.tune, color: Colors.white),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          // Services Section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'Our Services',
                    style: CustomerStyles.titleStyle.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.9,
                      children: services.map((service) {
                        return ServiceCard(
                          title: service.service,
                          description:
                              service.description ?? 'No description available',
                          icon: getServiceIcon(service.service),
                          iconColor: Colors.blue,
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) async {
    // Mark as read in backend
    if (user != null) {
      await APIService().markNotificationsAsRead(user!.id);
    }

    // Reset unread count and refresh state
    setState(() {
      unreadCount = 0;
      for (var n in userNotifications) {
        n.isRead = 1; // Local update
      }
    });

    showModalBottomSheet(
      // ignore: use_build_context_synchronously
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Notifications',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: userNotifications.isEmpty
                  ? const Center(child: Text('No notifications found.'))
                  : ListView.builder(
                      itemCount: userNotifications.length,
                      itemBuilder: (context, index) {
                        final n = userNotifications[index];
                        return ListTile(
                          leading: Icon(Icons.notifications,
                              color: n.isRead != 0 ? Colors.grey : Colors.blue),
                          title: Text(n.message!),
                          subtitle: Text(_formatDate(n.createdAt)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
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
