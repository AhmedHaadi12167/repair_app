import 'package:flutter/material.dart';
import 'package:frontend/auth/otp_page.dart';

import '../models/API/api_service.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();
  bool isLoading = false;
  String errorMessage = '';

  Future<void> sendOTP() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        errorMessage = "Please enter a valid email address.";
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final response = await APIService.sendOtp(email); // You'll build this

      if (response['success'] == true) {
        // Go to Verify OTP screen with the email passed
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OTPPage(email: email),
          ),
        );
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'Something went wrong.';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to send OTP.';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Enter your email to receive a verification code."),
            const SizedBox(height: 20),
            TextFormField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (errorMessage.isNotEmpty)
              Text(errorMessage, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: isLoading ? null : sendOTP,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Send Code"),
            )
          ],
        ),
      ),
    );
  }
}
