import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../database/database_helper.dart';
import '../../models/user_profile.dart';

class UsersStatusScreen extends StatefulWidget {
  const UsersStatusScreen({super.key});

  @override
  State<UsersStatusScreen> createState() => _UsersStatusScreenState();
}

class _UsersStatusScreenState extends State<UsersStatusScreen> {
  List<UserProfile> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final usersData = await DatabaseHelper.instance.getAllUsers();
    setState(() {
      _users = usersData.map((e) => UserProfile.fromMap(e)).toList();
      _isLoading = false;
    });
  }

  Future<void> _changeStatus(UserProfile user, String newStatus) async {
    await DatabaseHelper.instance.updateUserStatus(user.id, newStatus);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${user.fullName} status changed to $newStatus')),
    );
    _loadUsers();
  }

  Future<void> _deleteUser(UserProfile user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: const Text('Delete User'),
        content: Text('Delete ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await DatabaseHelper.instance.deleteUser(user.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User deleted')),
        );
        _loadUsers();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: user.isSuperAdmin
                          ? Colors.red
                          : user.isAdmin
                              ? Colors.orange
                              : AppTheme.purple,
                      child: Icon(
                        user.isSuperAdmin
                            ? Icons.admin_panel_settings
                            : user.isAdmin
                                ? Icons.shield
                                : Icons.person,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      user.fullName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.email),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildChip(user.role.toUpperCase(), Colors.blue),
                            const SizedBox(width: 8),
                            _buildChip(
                              user.status.toUpperCase(),
                              user.status == 'active'
                                  ? Colors.green
                                  : user.status == 'pending'
                                      ? Colors.orange
                                      : Colors.red,
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: user.isSuperAdmin
                        ? const Icon(Icons.lock, color: Colors.red)
                        : PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'active',
                                child: Text('Set Active'),
                              ),
                              const PopupMenuItem(
                                value: 'pending',
                                child: Text('Set Pending'),
                              ),
                              const PopupMenuItem(
                                value: 'disabled',
                                child: Text('Set Disabled'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deleteUser(user);
                              } else {
                                _changeStatus(user, value);
                              }
                            },
                          ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
