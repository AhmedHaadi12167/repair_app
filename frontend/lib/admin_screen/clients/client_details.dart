import 'package:flutter/material.dart';
import '../../models/clients_model.dart';
import '../../models/API/api_service.dart';

class ClientEditScreen extends StatefulWidget {
  final ClientModel client;
  final Function(ClientModel) onUpdate;

  const ClientEditScreen({
    super.key,
    required this.client,
    required this.onUpdate,
  });

  @override
  State<ClientEditScreen> createState() => _ClientEditScreenState();
}

class _ClientEditScreenState extends State<ClientEditScreen> {
  late final _formKey = GlobalKey<FormState>();
  late final _firstNameController =
      TextEditingController(text: widget.client.firstname);
  late final _middleNameController =
      TextEditingController(text: widget.client.middlename);
  late final _lastNameController =
      TextEditingController(text: widget.client.lastname);
  late final _contactController =
      TextEditingController(text: widget.client.contact);
  late final _emailController =
      TextEditingController(text: widget.client.email);
  late final _addressController =
      TextEditingController(text: widget.client.address);

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      try {
        final success = await APIService().updateClient(
          id: widget.client.id,
          firstname: _firstNameController.text,
          middlename: _middleNameController.text.isEmpty
              ? null
              : _middleNameController.text,
          lastname: _lastNameController.text,
          contact: _contactController.text,
          email: _emailController.text,
          address: _addressController.text,
        );

        if (!mounted) return;

        if (success) {
          // Update local client data
          final updatedClient = ClientModel(
            id: widget.client.id,
            firstname: _firstNameController.text,
            middlename: _middleNameController.text.isEmpty
                ? null
                : _middleNameController.text,
            lastname: _lastNameController.text,
            name:
                '${_firstNameController.text} ${_middleNameController.text} ${_lastNameController.text}',
            contact: _contactController.text,
            email: _emailController.text,
            address: _addressController.text,
            deleteFlag: 0,
            dateCreated: widget.client.dateCreated,
            dateUpdated: DateTime.now(),
          );

          widget.onUpdate(updatedClient);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Client updated successfully')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update client')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      } finally {
        if (mounted) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit ${widget.client.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Read-only info
              _buildReadOnlyField('Client ID', widget.client.id.toString()),
              const SizedBox(height: 8),
              _buildReadOnlyField(
                'Date Created',
                _dateFormat(widget.client.dateCreated),
              ),
              const SizedBox(height: 8),
              _buildReadOnlyField(
                'Last Updated',
                widget.client.dateUpdated != null
                    ? _dateFormat(widget.client.dateUpdated!)
                    : 'Never',
              ),
              const Divider(height: 32),

              // Editable fields
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'First Name *'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'First name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _middleNameController,
                decoration: const InputDecoration(labelText: 'Middle Name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(labelText: 'Contact *'),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Contact is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email *'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email is required';
                  }
                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address *'),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Address is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text('Save Changes'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _dateFormat(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
