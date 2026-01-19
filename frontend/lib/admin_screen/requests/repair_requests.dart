import 'package:flutter/material.dart';
import 'package:frontend/models/repair_request_model.dart';
import 'package:intl/intl.dart';
import '../../models/API/api_service.dart';

class RepairRequestsPage extends StatefulWidget {
  const RepairRequestsPage({super.key});

  @override
  State<RepairRequestsPage> createState() => _RepairRequestsPageState();
}

class _RepairRequestsPageState extends State<RepairRequestsPage> {
  List<RepairRequestModel> _requests = [];
  List<RepairRequestModel> _filteredRequests = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  final List<String> _statusOptions = [
    'All',
    'Pending',
    'Approved',
    'Rejected'
  ];
  String _selectedStatus = 'All';

  @override
  void initState() {
    super.initState();
    _loadRequests();
    _searchController.addListener(_filterRequests);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final requests = await APIService.fetchRepairRequests();
      setState(() {
        _requests = requests;
        _filteredRequests = requests;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load requests: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterRequests() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredRequests = _requests.where((request) {
        final matchesSearch =
            request.deviceBrand.toLowerCase().contains(query) ||
                request.issueType.toLowerCase().contains(query) ||
                request.user!.toLowerCase().contains(query);

        final matchesStatus =
            _selectedStatus == 'All' || request.status == _selectedStatus;

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  Future<void> _updateStatus(int requestId, String newStatus) async {
    setState(() => _isLoading = true);
    try {
      await APIService.updateStatus(requestId, newStatus);
      await _loadRequests(); // Refresh the list
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Repair Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilterBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRequests.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        itemCount: _filteredRequests.length,
                        itemBuilder: (context, index) {
                          return _buildRequestCard(_filteredRequests[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search requests...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _filterRequests();
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedStatus,
            items: _statusOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(status),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedStatus = value!;
                _filterRequests();
              });
            },
            decoration: const InputDecoration(
              labelText: 'Filter by Status',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(RepairRequestModel request) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  request.deviceBrand,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(
                    request.status,
                    style: TextStyle(
                      color: _getStatusColor(request.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor:
                      _getStatusColor(request.status).withOpacity(0.2),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.person, request.user ?? 'Unknown User'),
            _buildInfoRow(Icons.build, request.issueType),
            _buildInfoRow(Icons.description, request.details),
            _buildInfoRow(Icons.calendar_today,
                'Requested: ${DateFormat('MMM dd, yyyy').format(request.requestedAt)}'),
            if (request.updatedAt != null)
              _buildInfoRow(Icons.update,
                  'Last updated: ${DateFormat('MMM dd, yyyy').format(request.updatedAt!)}'),
            const SizedBox(height: 16),
            _buildStatusDropdown(request),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown(RepairRequestModel request) {
    return DropdownButtonFormField<String>(
      value: request.status,
      items: ['Pending', 'Approved', 'Rejected'].map((status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Text(status),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _updateStatus(request.id, value);
        }
      },
      decoration: const InputDecoration(
        labelText: 'Update Status',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No repair requests found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedStatus != 'All'
                ? 'Try changing your filters'
                : 'Check back later or create a new request',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }
}
