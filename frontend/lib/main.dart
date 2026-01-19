import 'package:flutter/material.dart';
import 'package:frontend/admin_screen/Users/profile_screen.dart';
import 'package:frontend/admin_screen/requests/repair_requests.dart';
import 'admin_screen/Users/users_screen.dart';
import 'admin_screen/analytics_page.dart';
import 'admin_screen/clients/clients.dart';
import 'admin_screen/materials/materials.dart';
import 'admin_screen/materials/variants/material_variants.dart';
import 'admin_screen/repairs/repairs.dart';
import 'admin_screen/services/services.dart';
import 'auth/login_page.dart';
import 'auth/signup_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        '/repairs': (context) => RepairsList(),
        '/clients': (context) => ClientsList(),
        '/services': (context) => ServicesList(),
        '/materials': (context) => MaterialListPage(),
        '/variants': (context) => VariantsPage(),
        '/request': (context) => RepairRequestsPage(),
        '/analytics': (context) => AnalyticsPage(),
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/users': (context) => UsersListScreen(),
        '/profile': (context) => ProfilePage(),
      },
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}
