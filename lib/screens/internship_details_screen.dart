import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../models/internship_type.dart';
import '../services/session_service.dart';
import 'join_internship_screen.dart';
import 'auth_screen.dart';

class InternshipDetailsScreen extends StatelessWidget {
  final InternshipType internship;

  const InternshipDetailsScreen({super.key, required this.internship});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = SessionService.instance.isLoggedIn;

    return Scaffold(
      appBar: AppBar(title: Text(internship.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(
              internship.imageUrl,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 250,
                color: AppTheme.darkPurple,
                child: const Icon(Icons.work, size: 80, color: AppTheme.purple),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    internship.title,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.purple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('\$${internship.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.lightPurple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(internship.duration),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Description', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(internship.fullDescription, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 24),
                  const Text('Rules', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(internship.rules, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      if (isLoggedIn) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JoinInternshipScreen(internship: internship),
                          ),
                        );
                      } else {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppTheme.darkPurple,
                            title: const Text('Login Required'),
                            content: const Text('Please login or create an account to apply.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                                  );
                                },
                                child: const Text('Login'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                    child: const Text('Apply Now', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
