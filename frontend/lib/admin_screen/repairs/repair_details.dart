// STEP 1: Create Repair Details Page with placeholders
import '../../models/users_model.dart';
import '/admin_screen/repairs/repair_edit.dart';
import 'package:flutter/material.dart';

import '../../models/API/api_service.dart';

class RepairDetailsPage extends StatefulWidget {
  final String repairId;

  const RepairDetailsPage({super.key, required this.repairId});

  @override
  State<RepairDetailsPage> createState() => _RepairDetailsPageState();
}

class _RepairDetailsPageState extends State<RepairDetailsPage> {
  UserModel? loggedInUser;
  double totalAmount = 0.0;
  late Future<Map<String, dynamic>> futureRepairData;

  @override
  void initState() {
    super.initState();
    futureRepairData = fetchRepairData(widget.repairId);
    _loadInitialData();
  }

  void _loadInitialData() async {
    final user = await APIService().getLoggedInUser();
    setState(() {
      loggedInUser = user;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Repair Details'),
        backgroundColor: Colors.grey[400],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: futureRepairData,
        builder: (context, snapshot) {
          if (loggedInUser == null ||
              snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data found.'));
          }

          final data = snapshot.data!;
          final details = data['details'];
          final services = data['services'] as List<dynamic>;
          final materials = data['materials'] as List<dynamic>;

          //Calculate Total amount
          double servicesTotal = services.fold(0.0, (sum, s) {
            final fee = double.tryParse(s['fee'].toString().trim()) ?? 0.0;
            return sum + fee;
          });

          double materialsTotal = materials.fold(0.0, (sum, m) {
            final cost = double.tryParse(m['cost'].toString().trim()) ?? 0.0;
            return sum + cost;
          });

          totalAmount = servicesTotal + materialsTotal;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Code', details['code']),
                _buildInfoRow('Client Name', details['client']),
                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: _buildTable(
                      'Services',
                      ['Service', 'Fee'],
                      ['service', 'fee'],
                      services,
                    )),
                    Expanded(
                        child: _buildTable(
                      'Materials',
                      ['Material Name', 'Cost'],
                      ['material', 'cost'],
                      materials,
                    )),
                  ],
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    const Icon(Icons.attach_money,
                        color: Colors.green, size: 28),
                    const SizedBox(width: 8),
                    Text(
                      'Total Payable Amount:',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '\$${totalAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.green[800],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

// 📝 Remarks
                Text(
                  'Remarks:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Text(
                    details['remarks'] ?? 'No remarks provided.',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),

                const SizedBox(height: 16),

                // 📌 Chips for Payment + Status
                Wrap(
                  spacing: 10,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.payment,
                          size: 16, color: Colors.blue),
                      label: Text('Payment: ${details['payment_status']}'),
                      backgroundColor: Colors.blue.shade50,
                    ),
                    Chip(
                      avatar: const Icon(Icons.settings,
                          size: 16, color: Colors.purple),
                      label: Text('Status: ${details['status']}'),
                      backgroundColor: Colors.purple.shade50,
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                Row(
                  children: [
                    if (loggedInUser!.type.toLowerCase() == 'customer') ...[
                      ElevatedButton.icon(
                        onPressed: () async {
                          final success = await APIService().makePayment(
                            repairId: widget.repairId,
                            amount: totalAmount,
                            note: 'Paid via mobile app',
                            method: 'EVC', // or 'EVC'
                            createdAt: DateTime.now(),
                          );

                          if (success) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Payment successful!')),
                            );
                            setState(() {
                              futureRepairData = fetchRepairData(
                                  widget.repairId); // Refresh the data
                            });
                          } else {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Payment failed. Try again.')),
                            );
                          }
                        },
                        icon: const Icon(Icons.payment,
                            color: Colors.white, size: 16),
                        label: const Text('Pay Now',
                            style:
                                TextStyle(fontSize: 16, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                      ),
                    ] else ...[
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  UpdateRepairPage(repairId: widget.repairId),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          _confirmDeleteRepair(context, widget.repairId);
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                      ),
                    ],
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to List'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(String title, List<String> headers, List<String> keys,
      List<dynamic> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Table(
          border: TableBorder.all(color: Colors.grey.shade300),
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(1),
          },
          children: [
            TableRow(
              decoration: const BoxDecoration(color: Colors.grey),
              children: headers
                  .map((header) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(header,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ))
                  .toList(),
            ),
            ...items.map((item) => TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(item[keys[0]]?.toString() ?? ''),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(item[keys[1]]?.toString() ?? ''),
                    ),
                  ],
                )),
          ],
        ),
      ],
    );
  }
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
              _deleteRepair(context, repairId);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
}

Future<void> _deleteRepair(BuildContext context, String repairId) async {
  try {
    await APIService.deleteRepair(repairId);

    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Repair deleted successfully!')),
    );

    // ignore: use_build_context_synchronously
    Navigator.pop(context); // Go back to the previous screen
  } catch (e) {
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to delete repair: $e')),
    );
  }
}
