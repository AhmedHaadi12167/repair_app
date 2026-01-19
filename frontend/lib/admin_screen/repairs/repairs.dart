import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/API/api_service.dart';
import '../../models/repair_model.dart';
import '../../models/repairs_model.dart';
import 'repair_details.dart';
import 'repair_edit.dart';

class RepairsList extends StatefulWidget {
  const RepairsList({super.key});

  @override
  State<RepairsList> createState() => _RepairsListState();
}

class _RepairsListState extends State<RepairsList> {
  List<RepairModel> _repairs = [];
  List<RepairModel> _filteredRepairs = [];
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController clientIdController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  // Filter variables
  DateTime? _fromDate;
  DateTime? _toDate;
  String _selectedStatus = 'All';
  final List<String> _statusOptions = [
    'All',
    'Pending',
    'Approved',
    'In Progress',
    'Checking',
    'Done',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    loadRepairs();
    _searchController.addListener(_filterRepairs);
  }

  void loadRepairs() async {
    final data = await fetchRepairs();
    setState(() {
      _repairs = data;
      _filteredRepairs = data;
      _applyFilters();
    });
  }

  void _filterRepairs() {
    _applyFilters();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredRepairs = _repairs.where((repair) {
        // Search filter
        final matchesSearch = query.isEmpty ||
            repair.code.toLowerCase().contains(query) ||
            repair.client!.toLowerCase().contains(query) ||
            repair.status.toLowerCase().contains(query) ||
            repair.userId.toString().contains(query);

        // Status filter
        final matchesStatus =
            _selectedStatus == 'All' || repair.status == _selectedStatus;

        // Date range filter
        final repairDate = DateTime.tryParse(repair.date) ?? DateTime.now();
        final matchesFromDate = _fromDate == null ||
            repairDate.isAfter(_fromDate!.subtract(const Duration(days: 1)));
        final matchesToDate = _toDate == null ||
            repairDate.isBefore(_toDate!.add(const Duration(days: 1)));

        return matchesSearch &&
            matchesStatus &&
            matchesFromDate &&
            matchesToDate;
      }).toList();
    });
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
        _applyFilters();
      });
    }
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Repairs'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Status filter
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: _statusOptions.map((status) {
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Date range filter
                const Text('Date Range',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(context, true),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'From Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _fromDate != null
                                    ? DateFormat('yyyy-MM-dd')
                                        .format(_fromDate!)
                                    : 'Select date',
                              ),
                              const Icon(Icons.calendar_today, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(context, false),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'To Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _toDate != null
                                    ? DateFormat('yyyy-MM-dd').format(_toDate!)
                                    : 'Select date',
                              ),
                              const Icon(Icons.calendar_today, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _fromDate = null;
                  _toDate = null;
                  _selectedStatus = 'All';
                });
                _applyFilters();
                Navigator.pop(context);
              },
              child: const Text('Reset'),
            ),
            TextButton(
              onPressed: () {
                _applyFilters();
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Repair List'),
        backgroundColor: Colors.grey[400],
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddRepairDialog(context),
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
                hintText: 'Search repairs...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.filter_alt),
                  onPressed: () => _showFilterDialog(context),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          // Filter indicators
          if (_fromDate != null || _toDate != null || _selectedStatus != 'All')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_selectedStatus != 'All')
                    Chip(
                      label: Text('Status: $_selectedStatus'),
                      onDeleted: () {
                        setState(() {
                          _selectedStatus = 'All';
                          _applyFilters();
                        });
                      },
                    ),
                  if (_fromDate != null)
                    Chip(
                      label: Text(
                          'From: ${DateFormat('yyyy-MM-dd').format(_fromDate!)}'),
                      onDeleted: () {
                        setState(() {
                          _fromDate = null;
                          _applyFilters();
                        });
                      },
                    ),
                  if (_toDate != null)
                    Chip(
                      label: Text(
                          'To: ${DateFormat('yyyy-MM-dd').format(_toDate!)}'),
                      onDeleted: () {
                        setState(() {
                          _toDate = null;
                          _applyFilters();
                        });
                      },
                    ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredRepairs.length,
              itemBuilder: (context, index) {
                final repair = _filteredRepairs[index];
                DateTime parsedDate =
                    DateTime.tryParse(repair.date)?.toLocal() ?? DateTime.now();
                String formattedDate =
                    DateFormat('yyyy-MM-dd').format(parsedDate);
                String formattedTime = DateFormat('hh:mm a').format(parsedDate);

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 80,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            formattedDate,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            formattedTime,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    title: Text(repair.code),
                    subtitle: Text(repair.client!),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: repair.statusColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            repair.status,
                            style: TextStyle(
                                color: repair.statusColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () => _showActionMenu(context, repair),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Showing ${_filteredRepairs.length} of ${_repairs.length} repairs',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  void _showActionMenu(BuildContext context, RepairModel repair) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.view_array_outlined, color: Colors.grey),
              title: const Text('View Details'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        RepairDetailsPage(repairId: repair.repairId),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Repair'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        UpdateRepairPage(repairId: repair.repairId),
                  ),
                );
                loadRepairs();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Repair',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteRepair(context, repair.repairId);
              },
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteRepair(BuildContext context, String repairId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete repair $repairId?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteRepair(repairId);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _deleteRepair(String repairId) async {
    try {
      await APIService.deleteRepair(repairId);

      setState(() {
        _repairs.removeWhere((repair) => repair.repairId == repairId);
        _filteredRepairs = _repairs;
      });

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Repair $repairId deleted')),
      );
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete repair: $e')),
      );
    }
  }

  void _showAddRepairDialog(BuildContext context) {
    void clearFields() {
      clientIdController.clear();
      detailsController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        String? clientIdError;
        String? detailsError;

        return StatefulBuilder(
          builder: (context, setState) {
            // Validation function
            bool validateInputs(String id, String details) {
              bool isValid = true;

              if (id.isEmpty) {
                clientIdError = 'Client ID is required.';
                isValid = false;
              } else if (int.tryParse(id) == null) {
                clientIdError = 'Client ID must be a number.';
                isValid = false;
              } else {
                clientIdError = null;
              }

              if (details.isEmpty) {
                detailsError = 'Details are required.';
                isValid = false;
              } else {
                detailsError = null;
              }

              setState(() {}); // update the UI
              return isValid;
            }

            // Submit handler
            Future<void> handleAddRepair() async {
              final clientId = clientIdController.text.trim();
              final details = detailsController.text.trim();

              if (!validateInputs(clientId, details)) return;

              final repair = NewRepairModel(
                clientId: clientId,
                remarks: details,
              );

              try {
                await APIService.addRepair(repair);
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // close dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Repair added successfully')),
                );
                loadRepairs(); // refresh list
                clearFields();
              } catch (e) {
                // ignore: use_build_context_synchronously
                showErrorDialog(context, e.toString());
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to add repair: $e')),
                );
              }
            }

            return AlertDialog(
              title: const Text('Add New Repair'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: clientIdController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Client ID',
                      errorText: clientIdError,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: detailsController,
                    decoration: InputDecoration(
                      labelText: 'Details',
                      errorText: detailsError,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: handleAddRepair,
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

void showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Error'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
