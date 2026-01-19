import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/API/api_service.dart';
import '../models/analytics_model.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  AnalyticsSummary? summary;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    try {
      final result = await APIService.getAnalyticsSummary();
      setState(() {
        summary = result;
      });
    } catch (e) {
      print('❌ Error loading analytics: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Analytics Overview",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.blue,
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back,
              color: Colors.white,
            )),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Quick Insights",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InfoCard(
                    icon: Icons.warning,
                    title: "Overdue Repairs",
                    count: summary?.overdueRepairs ?? 0,
                    color: Colors.red),
                _InfoCard(
                    icon: Icons.build_circle,
                    title: "This Week",
                    count: summary?.repairsThisWeek ?? 0,
                    color: Colors.blue),
                _InfoCard(
                    icon: Icons.notifications_active,
                    title: "Unread Alerts",
                    count: summary?.unreadNotifications ?? 0,
                    color: Colors.orange),
                _InfoCard(
                    icon: Icons.report_problem,
                    title: "Action Needed",
                    count: summary?.actionRequired ?? 0,
                    color: Colors.purple),
              ],
            ),
            const SizedBox(height: 30),
            const Text("Recent Activity",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildTimeline(),
            const SizedBox(height: 30),
            const Text("Critical Alerts",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red)),
            const SizedBox(height: 10),
            _AlertBox(
                text:
                    "⚠️ ${summary?.overdueRepairs} requests pending for more than 24 hours."),
            _AlertBox(text: "⚠️ Some requests have no technician assigned."),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    if (summary == null || summary!.recentActivities.isEmpty) {
      return const Text("No recent activity found.");
    }

    return Column(
      children: summary!.recentActivities.map((activity) {
        IconData icon = Icons.info;
        Color color = Colors.grey;

        switch (activity.type) {
          case 0:
            icon = Icons.schedule;
            color = Colors.grey;
            break;
          case 1:
            icon = Icons.build_circle;
            color = Colors.orange;
            break;
          case 2:
            icon = Icons.check_circle;
            color = Colors.green;
            break;
          case 3:
            icon = Icons.search;
            color = Colors.blueGrey;
            break;
          case 4:
            icon = Icons.done_all;
            color = Colors.blue;
            break;
          case 5:
            icon = Icons.cancel;
            color = Colors.red;
            break;
        }

        return ListTile(
          leading: Icon(icon, color: color),
          title: Text(activity.title),
          subtitle: Text(
              DateFormat('yyyy-MM-dd – hh:mm a').format(activity.timestamp)),
        );
      }).toList(),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final Color color;

  const _InfoCard(
      {required this.icon,
      required this.title,
      required this.count,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 2 - 24,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                count.toString(),
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertBox extends StatelessWidget {
  final String text;

  const _AlertBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
