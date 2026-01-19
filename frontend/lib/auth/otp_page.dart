import 'package:flutter/material.dart';
import '../models/API/api_service.dart';
import 'reset_password.dart'; // You'll create this next

class OTPPage extends StatefulWidget {
  final String email;
  const OTPPage({super.key, required this.email});

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  final otpController = TextEditingController();
  bool isLoading = false;
  String errorMessage = '';

  Future<void> verifyOTP() async {
    final otp = otpController.text.trim();

    print("Verifying with email: '${widget.email}' and code: '$otp'");

    if (otp.length != 6) {
      setState(() => errorMessage = "Enter a 6-digit code");
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final response = await APIService.verifyOtp(widget.email, otp);

      if (response['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => ResetPasswordPage(email: widget.email)),
        );
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'Invalid or expired OTP';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Failed to verify OTP. Try again.";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Code")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("A 6-digit code has been sent to ${widget.email}"),
            const SizedBox(height: 20),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: "Enter OTP",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            if (errorMessage.isNotEmpty)
              Text(errorMessage, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: isLoading ? null : verifyOTP,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Verify"),
            ),
          ],
        ),
      ),
    );
  }
}
