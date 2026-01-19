import 'package:flutter/material.dart';
import 'package:frontend/models/users_model.dart';

import '../models/API/api_service.dart';

class CreatePasswordPage extends StatefulWidget {
  final String name;
  final String email;

  const CreatePasswordPage(
      {super.key, required this.name, required this.email});

  @override
  State<CreatePasswordPage> createState() => _CreatePasswordPageState();
}

class _CreatePasswordPageState extends State<CreatePasswordPage> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String errorMessage = '';

  void _submit() async {
    final password = passwordController.text.trim();
    final confirm = confirmPasswordController.text.trim();

    if (password.isEmpty || confirm.isEmpty) {
      setState(() {
        errorMessage = 'Please fill both fields';
      });
      return;
    }

    if (password != confirm) {
      setState(() {
        errorMessage = 'Passwords do not match';
      });
      return;
    }

    final nameParts = splitName(widget.name);

    final UserModel newUser = UserModel(
      id: 0,
      firstname: nameParts['firstname']!,
      middlename: null,
      lastname: nameParts['lastname']!,
      username: widget.email,
      email: widget.email,
      password: password,
      type: 'Customer',
      status: 1,
      dateAdded: DateTime.now(),
    );

    print("✅ Sending user data: $newUser");

    await APIService().createUser(newUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Password')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👤 ${widget.name}",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("📧 ${widget.email}",
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 30),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm Password'),
            ),
            if (errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(errorMessage,
                    style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _submit,
              child: const Text("Create Account"),
            )
          ],
        ),
      ),
    );
  }

  Map<String, String> splitName(String fullName) {
    final parts = fullName.trim().split(' ');

    String firstName = parts.isNotEmpty ? parts.first : '';
    String lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    return {
      'firstname': firstName,
      'lastname': lastName,
    };
  }
}
