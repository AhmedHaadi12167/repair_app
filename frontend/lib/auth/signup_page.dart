import 'package:frontend/models/users_model.dart';

import '../models/API/api_service.dart';
import '/auth/login_page.dart';
import 'package:flutter/material.dart';
import 'auth_common.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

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
                    authHeader("Let's Get Started",
                        subtitle: "create an account to get all features"),
                    const SizedBox(height: 30),
                    authInputField("enter your full name!",
                        controller: fullNameController),
                    const SizedBox(height: 15),
                    authInputField("enter your email",
                        controller: emailController),
                    const SizedBox(height: 15),
                    authInputField("password",
                        isPassword: true, controller: passwordController),
                    const SizedBox(height: 15),
                    authInputField("confirm password",
                        isPassword: true,
                        controller: confirmPasswordController),
                    const SizedBox(height: 20),
                    authButton("Sign Up", onPressed: () async {
                      try {
                        if (passwordController.text.trim() !=
                            confirmPasswordController.text.trim()) {
                          throw Exception("Passwords do not match");
                        }

                        final fullName =
                            fullNameController.text.trim().split(' ');

                        String firstname =
                            fullName.isNotEmpty ? fullName[0] : '';
                        String middlename =
                            fullName.length >= 3 ? fullName[1] : '';
                        String lastname = fullName.length >= 3
                            ? fullName.sublist(2).join(' ')
                            : (fullName.length == 2 ? fullName[1] : '');

                        await APIService().createUser(UserModel(
                            id: 0,
                            firstname: firstname,
                            middlename: middlename.isNotEmpty ? middlename : '',
                            lastname: lastname.isNotEmpty ? lastname : '',
                            username: emailController.text.trim(),
                            password: passwordController.text.trim(),
                            email: emailController.text.trim(),
                            type: 'Customer',
                            status: 1,
                            dateAdded: DateTime.now()));

                        // Show success message
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Account created successfully!",
                              style: TextStyle(color: Colors.green),
                            ),
                          ),
                        );

                        //Clear text fields after successful signup
                        fullNameController.clear();
                        emailController.clear();
                        passwordController.clear();
                        confirmPasswordController.clear();

                        // Navigate to login page
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginPage()),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString(),
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );
                        return;
                      }
                    }),
                    const SizedBox(height: 20),
                    dividerWithText("You can Connect with"),
                    const SizedBox(height: 20),
                    googleButton("Sign Up with Google"),
                    const Spacer(),
                    authFooter(
                      "Already have account? ",
                      "Sign in",
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()),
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
