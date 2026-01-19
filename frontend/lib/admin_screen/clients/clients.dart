import '/admin_screen/clients/client_details.dart';
import '/models/API/api_service.dart';
import 'package:flutter/material.dart';

import '../../models/clients_model.dart';

class ClientsList extends StatefulWidget {
  const ClientsList({super.key});

  @override
  State<ClientsList> createState() => _ClientsListState();
}

class _ClientsListState extends State<ClientsList> {
  List<ClientModel> _clients = [];
  List<ClientModel> _filteredClients = [];

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadClients();
    _searchController.addListener(_filterClients);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClients() async {
    final clients = await APIService().fetchClients();
    setState(() {
      _clients = clients;
      _filteredClients = clients;
    });
  }

  void _filterClients() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredClients = _clients.where((client) {
        return client.name.toString().toLowerCase().contains(query) ||
            client.contact.toString().contains(query) ||
            client.email.toString().toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Client List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddClientDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search clients...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredClients.length,
              itemBuilder: (context, index) {
                if (_filteredClients.isEmpty ||
                    index >= _filteredClients.length) {
                  return SizedBox.shrink(); // or any fallback widget
                }
                final client = _filteredClients[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      child: Text(client.name.isNotEmpty
                          ? client.name[0]
                          : '?'), // First letter of name
                    ),
                    title: Text(
                      client.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(client.contact),
                        Text(client.email),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () => _showClientActions(context, client.id),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Showing ${_filteredClients.length} of ${_clients.length} clients',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  void _showClientActions(BuildContext context, int clientId) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Client'),
              onTap: () {
                Navigator.pop(context);
                _editClient(clientId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Client',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteClient(context, clientId);
              },
            ),
          ],
        );
      },
    );
  }

  void _editClient(int clientId) async {
    // Fetch the full client details
    final client = await APIService().getClientById(clientId);

    if (client != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ClientEditScreen(
            client: client,
            onUpdate: (updatedClient) {
              setState(() {
                final index =
                    _clients.indexWhere((c) => c.id == updatedClient.id);
                if (index != -1) {
                  _clients[index] = updatedClient;
                  _filteredClients = _clients;
                }
              });
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load client details')),
      );
    }
  }

  void _confirmDeleteClient(BuildContext context, int clientId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete client $clientId?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteClient(clientId);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _deleteClient(int clientId) async {
    await APIService().deleteClient(clientId);
    setState(() {
      _clients.removeWhere((client) => client.id == clientId);
      _filteredClients = _clients;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Client $clientId deleted')),
    );
  }

  void _showAddClientDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final contactController = TextEditingController();
    final emailController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Client'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name is required';
                    }
                    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                      return 'first name must contain only letters';
                    }
                    final parts = value.trim().split(' ');
                    if (parts.length < 2) {
                      return 'Please enter at least two names';
                    }
                    if (RegExp(r'[0-9]').hasMatch(value)) {
                      return 'Full name cannot contain numbers';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: contactController,
                  decoration:
                      const InputDecoration(labelText: 'Contact Number'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Contact number is required';
                    }
                    final digits = value.replaceAll(RegExp(r'\D'), '');
                    if (digits.length < 9 || digits.length > 10) {
                      return 'Contact number must be 9–10 digits';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Invalid email format';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  keyboardType: TextInputType.streetAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Address is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final fullName = nameController.text.trim();
                  final contact = contactController.text.trim();
                  final email = emailController.text.trim();
                  final address = addressController.text.trim();

                  final newClient = await APIService().addClient(
                    fullName: fullName,
                    contact: contact,
                    email: email,
                    address: address,
                  );

                  if (newClient != null) {
                    setState(() {
                      _clients.add(newClient);
                      _filteredClients = _clients;
                    });

                    Navigator.pop(context);
                    _loadClients();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("❌ Failed to add client")),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
