import '/auth/forgot_password.dart';
import '/auth/signup_page.dart';
import '../Customers/screens/main_customer_screen.dart';
import '../models/API/api_service.dart';
import 'package:flutter/material.dart';
import '../admin_screen/admin_dashboard.dart';
import 'auth_common.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';

import 'google_sign_in.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isLoading = false;

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  String errorMessage = '';

  void _login() async {
    final username = usernameController.text.trim();
    final email =
        usernameController.text.trim(); // Use both username or email for login
    final password = passwordController.text;

    // Basic validation
    if (email.isEmpty || username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Please enter both email/username and password.';
      });
      return;
    }

    setState(() {
      errorMessage = '';
      isLoading = true; // Optional: show loading indicator
    });

    try {
      final user = await APIService.login(email, username, password);
      final prefs = await SharedPreferences.getInstance();
      if (user != null) await prefs.setInt('userId', user.id);

      // Check if user is null
      if (user == null) {
        setState(() {
          errorMessage = "Invalid username or password.";
          isLoading = false;
        });
        return;
      }

      // Route based on user type
      switch (user.type) {
        case "Admin":
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => AdminDashboard()),
            (route) => false,
          );
          break;
        case "Technician":
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => AdminDashboard()),
            (route) => false,
          );
          break;
        case "Customer":
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => MainCustomerScreen()),
            (route) => false,
          );
          break;
        default:
          if (mounted) {
            setState(() {
              errorMessage = "Unknown user type.";
              isLoading = false;
            });
          }
      }

      //After successful login, update the user's last_login and make it now()
      await APIService().updateUserLastLogin(user.id);
    } catch (e) {
      // Catch network or unexpected errors
      if (mounted) {
        setState(() {
          errorMessage = "Something went wrong. Please try again later.";
          isLoading = false;
        });
      }
      debugPrint("Login error: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false; // Stop loading regardless
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    authHeader("Welcome Back"),
                    const SizedBox(height: 30),
                    authInputField("email or username",
                        controller: usernameController),
                    const SizedBox(height: 15),
                    authInputField("password",
                        isPassword: true, controller: passwordController),
                    const SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: horizontalPadding),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const ForgotPasswordPage()),
                          ),
                          child: const Text(
                            "Forgot password?",
                            style: TextStyle(
                              fontSize: 14,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    if (errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          errorMessage,
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    authButton("Sign In", onPressed: _login),
                    const SizedBox(height: 20),
                    dividerWithText("Or continue with"),
                    const SizedBox(height: 20),
                    FloatingActionButton.extended(
                      onPressed: () {
                        GoogleSignController.signInWithGoogle(context);
                      },
                      icon: Image.asset("assets/images/google__logo.png",
                          height: 32, width: 32),
                      label: const Text("Sign in with Google"),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                    ),
                    const Spacer(),
                    authFooter(
                      "Don't have an account? ",
                      "Sign up",
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SignupPage()),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
