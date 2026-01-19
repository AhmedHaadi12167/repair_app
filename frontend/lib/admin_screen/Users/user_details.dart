import 'package:flutter/material.dart';
import '../../models/API/api_service.dart';
import '../../models/users_model.dart';

class UserDetailScreen extends StatefulWidget {
  final UserModel user;
  final Function(UserModel) onUpdate;

  const UserDetailScreen({
    super.key,
    required this.user,
    required this.onUpdate,
  });

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late final _formKey = GlobalKey<FormState>();
  late final _firstNameController = TextEditingController();
  late final _middleNameController = TextEditingController();
  late final _lastNameController = TextEditingController();
  late final _emailController = TextEditingController();
  late final _userTypeController = TextEditingController();
  late final _usernameController = TextEditingController();
  late final _passwordController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _firstNameController.text = widget.user.firstname;
    _middleNameController.text = widget.user.middlename ?? '';
    _lastNameController.text = widget.user.lastname;
    _emailController.text = widget.user.email;
    _userTypeController.text = widget.user.type;
    _usernameController.text = widget.user.username;
    _passwordController.text = ''; // Hide password for security
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.fullName!),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveChanges,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue.shade100,
                child: Text(
                  widget.user.fullName != null &&
                          widget.user.fullName!.isNotEmpty
                      ? widget.user.fullName![0].toUpperCase()
                      : '?',
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(labelText: 'First Name'),
                    validator: (value) =>
                        value!.isEmpty ? 'Required field' : null,
                  ),
                  TextFormField(
                    controller: _middleNameController,
                    decoration: const InputDecoration(labelText: 'Middle Name'),
                  ),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(labelText: 'Last Name'),
                    validator: (value) =>
                        value!.isEmpty ? 'Required field' : null,
                  ),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) =>
                        value!.isEmpty ? 'Required field' : null,
                  ),
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                    keyboardType: TextInputType.text,
                    validator: (value) =>
                        value!.isEmpty ? 'Required field' : null,
                  ),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    validator: (value) =>
                        value!.isEmpty ? 'Required field' : null,
                  ),
                  DropdownButtonFormField<String>(
                    value: _userTypeController.text.isEmpty
                        ? 'Customer'
                        : _userTypeController.text,
                    items: ['Admin', 'Customer', 'Technician']
                        .map((type) => DropdownMenuItem(
                              value: type,
                              child: Text(type.toUpperCase()),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _userTypeController.text = value;
                      }
                    },
                    decoration: const InputDecoration(labelText: 'User Type'),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Date Added: ${_formatDate(widget.user.dateAdded)}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      try {
        final updatedUser = UserModel(
          id: widget.user.id,
          firstname: _firstNameController.text,
          middlename: _middleNameController.text.isEmpty
              ? null
              : _middleNameController.text,
          lastname: _lastNameController.text,
          fullName:
              '${_firstNameController.text} ${_middleNameController.text} ${_lastNameController.text}'
                  .trim(),
          email: _emailController.text,
          type: _userTypeController.text,
          dateAdded: widget.user.dateAdded,
          dateUpdated: DateTime.now(),
          username: widget.user.username,
          password: widget.user.password,
          status: widget.user.status,
        );

        // Call API to update user
        final success = await APIService().updateUser(updatedUser);

        if (!mounted) return;

        if (success) {
          widget.onUpdate(updatedUser);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User updated successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update user')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
