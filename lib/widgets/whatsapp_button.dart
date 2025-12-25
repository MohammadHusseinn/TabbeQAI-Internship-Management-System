import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppButton extends StatelessWidget {
  final String phoneNumber;

  const WhatsAppButton({super.key, required this.phoneNumber});

  Future<void> _launchWhatsApp(BuildContext context) async {
    // REMOVE the + and keep only digits
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');

    final url = Uri.parse('https://wa.me/$cleanNumber');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _launchWhatsApp(context),
      backgroundColor: const Color(0xFF25D366),
      icon: const Icon(Icons.chat, color: Colors.white),
      label: const Text(
        'Contact Us',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevation: 8,
    );
  }
}
