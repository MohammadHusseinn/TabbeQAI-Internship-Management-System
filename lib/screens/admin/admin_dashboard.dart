import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/session_service.dart';
import 'add_user_screen.dart';
import 'users_status_screen.dart';
import 'app_settings_screen.dart';
import 'add_internship_screen.dart';
import 'internship_list_screen.dart';
import 'applications_screen.dart';
import 'memberships_management_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionService.instance;
    final user = session.currentUser;

    if (user == null || !user.isAdmin) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Access Denied',
                style: TextStyle(fontSize: 24, color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'You do not have admin privileges',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Card
            Card(
              color: AppTheme.purple,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      user.isSuperAdmin
                          ? Icons.admin_panel_settings
                          : Icons.shield,
                      size: 48,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Welcome, ${user.fullName}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.isSuperAdmin ? 'Super Admin' : 'Admin',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'User Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            _buildDashboardCard(
              context,
              icon: Icons.person_add,
              title: 'Add User',
              subtitle: 'Create new user accounts',
              color: Colors.blue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddUserScreen()),
              ),
            ),

            _buildDashboardCard(
              context,
              icon: Icons.people,
              title: 'Users Status',
              subtitle: 'View and manage all users',
              color: Colors.green,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const UsersStatusScreen()),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Content Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            _buildDashboardCard(
              context,
              icon: Icons.settings,
              title: 'App Settings',
              subtitle: 'Modify company info and settings',
              color: Colors.orange,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AppSettingsScreen()),
              ),
            ),

            _buildDashboardCard(
              context,
              icon: Icons.add_box,
              title: 'Add Internship',
              subtitle: 'Create new internship programs',
              color: Colors.purple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AddInternshipScreen()),
              ),
            ),

            _buildDashboardCard(
              context,
              icon: Icons.list_alt,
              title: 'Internship List',
              subtitle: 'View and edit all internships',
              color: Colors.teal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const InternshipListScreen()),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Applications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            _buildDashboardCard(
              context,
              icon: Icons.description,
              title: 'View Applications',
              subtitle: 'Manage internship applications',
              color: Colors.pink,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ApplicationsScreen()),
              ),
            ),

            // ===================== MEMBERSHIP SECTION =====================

            const SizedBox(height: 24),

const Text(
  'Membership',
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  ),
),
const SizedBox(height: 12),

_buildDashboardCard(
  context,
  icon: Icons.card_membership,
  title: 'Manage Memberships',
  subtitle: 'Approve and manage member cards',
  color: Colors.cyan,
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const MembershipsManagementScreen(),
    ),
  ),
),
          ],
        ),
      ),
    );
  }

  static Widget _buildDashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }
}
