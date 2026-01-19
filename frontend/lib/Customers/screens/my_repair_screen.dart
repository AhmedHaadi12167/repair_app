import 'package:flutter/material.dart';
import '../../models/API/api_service.dart';
import '../../models/repairs_model.dart';
import '../styles.dart';
import '/admin_screen/repairs/repair_details.dart';

class MyRepairsScreen extends StatefulWidget {
  const MyRepairsScreen({super.key});

  @override
  State<MyRepairsScreen> createState() => _MyRepairsScreenState();
}

class _MyRepairsScreenState extends State<MyRepairsScreen> {
  late Future<List<RepairModel>> repairList;

  @override
  void initState() {
    super.initState();
    repairList = _loadUserRepairs();
  }

  Future<List<RepairModel>> _loadUserRepairs() async {
    try {
      final userId = await APIService().getLoggedInUser();
      final repairs = await APIService().getRepairByUserId(userId);
      return repairs;
    } catch (e) {
      print('Error fetching repairs: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Repair History'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<RepairModel>>(
        future: repairList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final repairs = snapshot.data ?? [];
            if (repairs.isEmpty) {
              return Center(child: Text('No repairs found.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: repairs.length,
              itemBuilder: (context, index) {
                final repair = repairs[index];
                return _buildRepairCard(repair);
              },
            );
          }
        },
      ),
    );
  }

  //Helper function to format the date
  String _formatDate(String date) {
    final dateTime = DateTime.parse(date);
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Widget _buildRepairCard(RepairModel repair) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: CustomerStyles.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title
          Text(
            repair.remarks,
            style: CustomerStyles.cardTitleStyle,
          ),

          const SizedBox(height: 12),

          /// Date with icon
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 16, color: CustomerStyles.lightTextColor),
              const SizedBox(width: 6),
              Text(
                _formatDate(repair.date),
                style: CustomerStyles.cardSubtitleStyle,
              ),
            ],
          ),

          const SizedBox(height: 16),

          /// Bottom row: Status (left) and View Details button (right)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Status:',
                    style: TextStyle(
                      color: CustomerStyles.lightTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: repair.statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      repair.status,
                      style: TextStyle(
                        color: repair.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          RepairDetailsPage(repairId: repair.repairId),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('View Details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CustomerStyles.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 1,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
