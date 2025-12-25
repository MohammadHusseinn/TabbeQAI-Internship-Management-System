import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';
import '../../database/database_helper.dart';
import '../../models/application_model.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  List<ApplicationModel> _applications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllApplications();
    setState(() {
      _applications = data.map((e) => ApplicationModel.fromMap(e)).toList();
      _isLoading = false;
    });
  }

  Future<void> _updateStatus(int id, String status) async {
    await DatabaseHelper.instance.updateApplicationStatus(id, status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Status updated to $status')),
    );
    _loadApplications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Applications'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadApplications)],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _applications.isEmpty
              ? const Center(child: Text('No applications yet', style: TextStyle(color: Colors.white70)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _applications.length,
                  itemBuilder: (context, index) {
                    final app = _applications[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: app.status == 'pending'
                              ? Colors.orange
                              : app.status == 'approved'
                                  ? Colors.green
                                  : Colors.red,
                          child: Text(app.fullName[0].toUpperCase()),
                        ),
                        title: Text(app.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${app.internshipName} - ${app.status.toUpperCase()}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('Email', app.email),
                                _buildInfoRow('Phone', app.phone),
                                _buildInfoRow('Education', app.educationLevel),
                                if (app.notes != null) _buildInfoRow('Notes', app.notes!),
                                _buildInfoRow('Applied', DateFormat.yMMMd().format(DateTime.parse(app.appliedAt))),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _updateStatus(app.id!, 'approved'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                        child: const Text('Approve'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _updateStatus(app.id!, 'rejected'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                        child: const Text('Reject'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lightPurple),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
