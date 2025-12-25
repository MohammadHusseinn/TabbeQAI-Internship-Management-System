import 'package:flutter/material.dart';
import '../models/company_info.dart';
import '../models/internship_type.dart';
import '../widgets/company_header.dart';
import '../widgets/internship_card.dart';
import '../widgets/whatsapp_button.dart';
import '../constants/app_theme.dart';
import '../database/database_helper.dart';
import '../services/session_service.dart';
import 'auth_screen.dart';
import 'profile_screen.dart';
import 'admin/admin_dashboard.dart';
import 'membership/membership_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CompanyInfo? _companyInfo;
  List<InternshipType> _internships = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // Load company settings
    final settings = await DatabaseHelper.instance.getSettings();
    if (settings != null) {
      _companyInfo = CompanyInfo.fromMap(settings);
    }

    // Load active internships
    final internshipsData = await DatabaseHelper.instance.getActiveInternships();
    _internships = internshipsData.map((e) => InternshipType.fromMap(e)).toList();

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TabbeQAI'),
        actions: [
          // Admin button (only visible to admins)
          if (session.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Dashboard',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminDashboard(),
                  ),
                ).then((_) => _loadData());
              },
            ),

           // Add membership button
              if (session.isLoggedIn)
                IconButton(
                  icon: const Icon(Icons.card_membership),
                  tooltip: 'Membership',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MembershipScreen(),
                      ),
                    ).then((_) => _loadData());
                  },
                ),

          
          // Account button
          IconButton(
            icon: Icon(
              session.isLoggedIn ? Icons.account_circle : Icons.account_circle_outlined,
              size: 28,
            ),
            tooltip: 'Account',
            onPressed: () async {
              if (session.isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(user: session.currentUser!),
                  ),
                ).then((_) => setState(() {}));
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AuthScreen(),
                  ),
                ).then((_) => setState(() {}));
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Company Header
                    if (_companyInfo != null)
                      CompanyHeader(companyInfo: _companyInfo!),

                    const SizedBox(height: 32),

                    // Internship Types Section
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.darkPurple,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.purple, width: 2),
                            ),
                            child: const Text(
                              'Types of Internship',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          _internships.isEmpty
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(32.0),
                                    child: Text(
                                      'No internships available',
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _internships.length,
                                  itemBuilder: (context, index) {
                                    return InternshipCard(internship: _internships[index]);
                                  },
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      floatingActionButton: _companyInfo != null
          ? WhatsAppButton(phoneNumber: _companyInfo!.whatsappNumber)
          : null,
    );
  }
}
