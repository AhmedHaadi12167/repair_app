import 'package:flutter/material.dart';
import '../models/API/api_service.dart';
import '../models/stats_model.dart';
import '../models/users_model.dart';
import '../widgets/shared_dashboard.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<StatsModel> futureStats;
  UserModel? loggedInUser;
  bool isLoadingUser = true;
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    futureStats = fetchStats();
    _loadLoggedInUser();
  }

  Future<void> _loadLoggedInUser() async {
    final user = await APIService().getLoggedInUser();
    setState(() {
      loggedInUser = user;
      isLoadingUser = false;
      isAdmin = loggedInUser!.type.toLowerCase() == 'admin' ? true : false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoadingUser
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<StatsModel>(
              future: futureStats,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData) {
                  return const Center(child: Text('No data available'));
                }

                return SharedDashboard(
                  data: snapshot.data!,
                  onServicesTap: () =>
                      Navigator.pushNamed(context, '/services'),
                  onClientsTap: () => Navigator.pushNamed(context, '/clients'),
                  onRepairsTap: () => Navigator.pushNamed(context, '/repairs'),
                  isAdmin: loggedInUser!.type.toLowerCase() == 'admin'
                      ? true
                      : false, // ✅ Dynamic
                  scaffoldKey: _scaffoldKey,
                );
              },
            ),
    );
  }
}
