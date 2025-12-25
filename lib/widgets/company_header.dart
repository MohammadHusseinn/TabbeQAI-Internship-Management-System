import 'package:flutter/material.dart';
import '../models/company_info.dart';
import '../constants/app_theme.dart';

class CompanyHeader extends StatelessWidget {
  final CompanyInfo companyInfo;

  const CompanyHeader({super.key, required this.companyInfo});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.darkPurple,
            AppTheme.purple.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
borderRadius: BorderRadius.circular(20),
border: Border.all(
color: AppTheme.purple.withOpacity(0.5),
width: 2,
),
boxShadow: [
BoxShadow(
color: AppTheme.purple.withOpacity(0.3),
blurRadius: 20,
spreadRadius: 2,
),
],
),
child: Column(
children: [
if (companyInfo.logoUrl.isNotEmpty)
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(16),
boxShadow: [
BoxShadow(
color: Colors.black.withOpacity(0.2),
blurRadius: 10,
spreadRadius: 2,
),
],
),
child: Image.asset(
companyInfo.logoUrl,
height: 100,
fit: BoxFit.contain,
errorBuilder: (context, error, stackTrace) {
return const Icon(
Icons.business,
size: 100,
color: AppTheme.purple,
);
},
),
),
const SizedBox(height: 24),
Text(
companyInfo.title,
style: const TextStyle(
fontSize: 28,
fontWeight: FontWeight.bold,
color: Colors.white,
),
textAlign: TextAlign.center,
),
const SizedBox(height: 12),
Container(
width: 60,
height: 4,
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [AppTheme.purple, AppTheme.lightPurple],
),
borderRadius: BorderRadius.circular(2),
),
),
const SizedBox(height: 16),
Text(
companyInfo.description,
style: const TextStyle(
fontSize: 16,
color: Colors.white70,
height: 1.5,
),
textAlign: TextAlign.center,
),
],
),
);
}
}
