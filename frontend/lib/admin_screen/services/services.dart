import 'package:frontend/models/services_model.dart';
import '../../models/API/api_service.dart';
import 'package:flutter/material.dart';

import 'service_edit.dart';

class ServicesList extends StatefulWidget {
  const ServicesList({super.key});

  @override
  State<ServicesList> createState() => _ServicesListState();
}

class _ServicesListState extends State<ServicesList> {
  // ignore: unused_field
  bool _isLoading = false;
  List<ServicesModel> _services = [];

  List<ServicesModel> _filteredServices = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadServices();
    _searchController.addListener(_filterServices);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadServices() async {
    final services = await APIService().getServices();
    setState(() {
      _services = services;
      _filteredServices = services;
    });
  }

  void _filterServices() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredServices = _services.where((service) {
        return service.service.toString().toLowerCase().contains(query) ||
            service.dateCreated.toString().toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddServiceDialog(context),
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
                hintText: 'Search services...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredServices.length,
              itemBuilder: (context, index) {
                final service = _filteredServices[index];

                final formattedDate = service.dateCreated != null
                    ? service.dateCreated.toString().split(' ')[0]
                    : 'N/A';

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.miscellaneous_services,
                        color: Colors.blue,
                      ),
                    ),
                    title: Text(
                      service.service,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('\$${service.cost.toStringAsFixed(2)}'),
                        Text('Date: $formattedDate'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () => _showServiceActions(context, service),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Showing ${_filteredServices.length} of ${_services.length} services',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  void _showServiceActions(BuildContext context, ServicesModel service) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Service'),
              onTap: () {
                Navigator.pop(context);
                _editService(service);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Service',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteService(context, service);
              },
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteService(BuildContext context, ServicesModel service) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content:
              Text('Are you sure you want to delete service ${service.id}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteService(service.id);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _editService(ServicesModel service) async {
    // Show loading indicator
    setState(() => _isLoading = true);

    try {
      // Get the service details
      final services = await APIService().getServiceById(service);

      // ignore: unnecessary_null_comparison
      if (services == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load service details')),
          );
        }
        return;
      }

      // Navigate to edit screen
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceEditScreen(
              service: service, // Pass the ServiceModel object
              onUpdate: (updatedService) {
                // Update local state
                setState(() {
                  final index = _services.indexWhere((s) => s.id == service.id);
                  if (index != -1) {
                    _services[index] = updatedService;
                  }
                });
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteService(int id) async {
    setState(() => _isLoading = true);

    try {
      final success = await APIService().deleteService(id);

      if (!mounted) return;

      if (success) {
        setState(() {
          _services.removeWhere((s) => s.id == id);
          _filteredServices = _services;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Service "$id" deleted')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete service')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _addService({
    required int id,
    required String name,
    required String description,
    required double cost,
  }) async {
    setState(() => _isLoading = true);

    try {
      final newService = await APIService().addService(
        id: id,
        service: name,
        description: description,
        cost: cost,
      );

      if (!mounted) return;

      if (newService != null) {
        setState(() {
          _services.add(newService);
          _filteredServices = _services;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service added successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add New service')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Add service dialog
  void _showAddServiceDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();

    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final costController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Service'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Service Name Field
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Service Name *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Service name is required';
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                        return 'Only letters are allowed';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Description Field (optional)
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),

                  // Cost Field
                  TextFormField(
                    controller: costController,
                    decoration: const InputDecoration(
                      labelText: 'Cost *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Cost is required';
                      }
                      if (double.tryParse(value.trim()) == null) {
                        return 'Enter a valid cost';
                      }
                      if (double.parse(value.trim()) < 0) {
                        return 'Cost cannot be negative';
                      }
                      return null;
                    },
                  ),
                ],
              ),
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
                  Navigator.pop(context);
                  await _addService(
                    id: _services.length + 1,
                    name: nameController.text.trim(),
                    description: descriptionController.text.trim(),
                    cost: double.parse(costController.text.trim()),
                  );
                }
              },
              child: const Text('Add Service'),
            ),
          ],
        );
      },
    );
  }
}
