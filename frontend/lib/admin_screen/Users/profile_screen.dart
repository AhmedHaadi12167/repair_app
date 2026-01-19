import 'package:flutter/material.dart';
import '../../models/API/api_service.dart';
import '../../models/users_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _middleNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  bool _isLoading = false;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  final List<String> _userTypes = ['Customer', 'Admin', 'Technician'];
  late String _selectedUserType;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with empty values
    _firstNameController = TextEditingController();
    _middleNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _selectedUserType = _userTypes[0]; // Default to 'Customer'
    // Load user data
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');

      if (userId == null) {
        throw Exception('No user ID found. User might not be logged in.');
      }
      final user = await APIService().getUserById(userId);

      // Update controllers with user data
      _firstNameController.text = user.firstname;
      _middleNameController.text = user.middlename ?? '';
      _lastNameController.text = user.lastname;
      _emailController.text = user.email;
      _usernameController.text = user.username;
      _passwordController.text = '';
      _selectedUserType = user.type;
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');
      final updatedUser = UserModel(
        id: userId!,
        firstname: _firstNameController.text,
        middlename: _middleNameController.text.isEmpty
            ? null
            : _middleNameController.text,
        lastname: _lastNameController.text,
        email: _emailController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        type: _selectedUserType,
        status: 1,
        dateAdded: DateTime.now(),
      );

      await APIService().updateUser(updatedUser);
      setState(() => _isEditing = false);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    // Navigate to login screen or root
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                // Reset to original values
                _loadUserData();
              }
              setState(() => _isEditing = !_isEditing);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Header
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        _firstNameController.text.isNotEmpty
                            ? _firstNameController.text[0].toUpperCase()
                            : '?',
                        style:
                            const TextStyle(fontSize: 40, color: Colors.blue),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${_firstNameController.text} '
                              '${_middleNameController.text} '
                              '${_lastNameController.text}'
                          .trim(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 24),

                    // Editable Fields
                    _buildEditableTextField(
                      label: 'First Name',
                      controller: _firstNameController,
                    ),
                    _buildEditableTextField(
                      label: 'Middle Name',
                      controller: _middleNameController,
                      required: false,
                    ),
                    _buildEditableTextField(
                      label: 'Last Name',
                      controller: _lastNameController,
                    ),
                    _buildEditableTextField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _buildEditableTextField(
                      label: 'Username',
                      controller: _usernameController,
                    ),
                    _buildEditableTextField(
                      label: !_isEditing
                          ? 'Password is hidden'
                          : 'Enter New Password',
                      controller: _passwordController,
                      obscureText: !_isEditing,
                      required: false,
                    ),

                    // Update Button (only shows in edit mode)
                    if (_isEditing) ...[
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _updateProfile,
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : const Text('Save Changes'),
                        ),
                      ),
                    ],

                    // Logout Button (only shows for customers not in edit mode)
                    if (!_isEditing && _selectedUserType == 'Customer') ...[
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _logout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 2,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.logout, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Logout',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEditableTextField({
    required String label,
    required TextEditingController controller,
    bool required = true,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: _isEditing ? null : const Icon(Icons.lock_outline),
        ),
        readOnly: !_isEditing,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: required
            ? (value) =>
                value == null || value.isEmpty ? 'Required field' : null
            : null,
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
