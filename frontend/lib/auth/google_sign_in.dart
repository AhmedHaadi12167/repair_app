import 'package:flutter/material.dart';
import 'package:frontend/auth/create_password.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignController {
  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  static Future<void> signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account == null) {
        // User canceled
        return;
      }

      final String name =
          account.displayName ?? _extractNameFromEmail(account.email);
      final String email = account.email;

      // Navigate to CreatePasswordPage with name and email
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CreatePasswordPage(name: name, email: email),
        ),
      );
    } catch (e) {
      debugPrint("❌ Google sign-in failed: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Google Sign-In failed. Try again.")),
      );
    }
  }

  static String _extractNameFromEmail(String email) {
    return email.split('@')[0].replaceAll('.', ' ').replaceAll('_', ' ');
  }
}
