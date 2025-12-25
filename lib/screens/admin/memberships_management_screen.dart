import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';
import '../../models/membership_model.dart';
import '../../providers/membership_provider.dart';
import '../../services/session_service.dart';
import '../membership/qr_scanner_screen.dart';


class MembershipsManagementScreen extends ConsumerStatefulWidget {
  const MembershipsManagementScreen({super.key});

  @override
  ConsumerState<MembershipsManagementScreen> createState() => _MembershipsManagementScreenState();
}

class _MembershipsManagementScreenState extends ConsumerState<MembershipsManagementScreen> {
  String _filter = 'all'; // all, pending, approved, expired

  @override
  Widget build(BuildContext context) {
    final membershipsAsync = ref.watch(allMembershipsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Membership Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan QR',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const QRScannerScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(allMembershipsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Pending', 'pending'),
                const SizedBox(width: 8),
                _buildFilterChip('Approved', 'approved'),
                const SizedBox(width: 8),
                _buildFilterChip('Expired', 'expired'),
              ],
            ),
          ),

          // Memberships list
          Expanded(
            child: membershipsAsync.when(
              data: (memberships) {
                final filtered = _filterMemberships(memberships);
                
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('No memberships found', style: TextStyle(color: Colors.white70)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _buildMembershipCard(filtered[index]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _filter = value);
      },
      selectedColor: AppTheme.purple,
      checkmarkColor: Colors.white,
    );
  }

  List<MembershipModel> _filterMemberships(List<MembershipModel> memberships) {
    if (_filter == 'all') return memberships;
    return memberships.where((m) => m.status == _filter).toList();
  }

  Widget _buildMembershipCard(MembershipModel membership) {
    Color statusColor;
    switch (membership.status) {
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'approved':
        statusColor = membership.isActive ? Colors.green : Colors.grey;
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      case 'expired':
        statusColor = Colors.grey;
        break;
      default:
        statusColor = Colors.white;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: Text(
            membership.userName?[0].toUpperCase() ?? '?',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          membership.userName ?? 'Unknown User',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(membership.userEmail ?? 'No email'),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor),
              ),
              child: Text(
                membership.status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoRow('Member ID', '#${membership.id}'),
                _buildInfoRow('Price', '\$${membership.price.toStringAsFixed(2)}'),
                _buildInfoRow('Applied', _formatDate(membership.createdAt)),
                if (membership.startDate != null)
                  _buildInfoRow('Start Date', _formatDate(membership.startDate!)),
                if (membership.expiryDate != null)
                  _buildInfoRow('Expiry Date', _formatDate(membership.expiryDate!)),
                if (membership.isActive)
                  _buildInfoRow('Days Remaining', '${membership.daysRemaining} days'),
                if (membership.rejectionReason != null)
                  _buildInfoRow('Rejection Reason', membership.rejectionReason!),
                
                const SizedBox(height: 16),
                
                // Action buttons
                if (membership.isPending) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _approveMembership(membership),
                          icon: const Icon(Icons.check),
                          label: const Text('Approve'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _rejectMembership(membership),
                          icon: const Icon(Icons.close),
                          label: const Text('Reject'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
                
                if (membership.isApproved) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _extendMembership(membership),
                          icon: const Icon(Icons.calendar_today),
                          label: const Text('Extend'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.lightPurple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _deactivateMembership(membership),
                          icon: const Icon(Icons.block),
                          label: const Text('Deactivate'),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Future<void> _approveMembership(MembershipModel membership) async {
    final duration = await showDialog<int>(
      context: context,
      builder: (context) => _buildDurationDialog(),
    );

    if (duration == null) return;

    final adminId = SessionService.instance.userId!;

    await ref.read(membershipServiceProvider).approveMembership(
      membershipId: membership.id!,
      approvedByUserId: adminId,
      durationDays: duration,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Membership approved!'), backgroundColor: Colors.green),
      );
      ref.invalidate(allMembershipsProvider);
      ref.invalidate(membershipNotifierProvider);
    }
  }

  Future<void> _rejectMembership(MembershipModel membership) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => _buildRejectDialog(),
    );

    if (reason == null) return;

    await ref.read(membershipServiceProvider).rejectMembership(
      membershipId: membership.id!,
      reason: reason,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Membership rejected'), backgroundColor: Colors.red),
      );
      ref.invalidate(allMembershipsProvider);
      ref.invalidate(membershipNotifierProvider);
    }
  }

  Future<void> _extendMembership(MembershipModel membership) async {
    final days = await showDialog<int>(
      context: context,
      builder: (context) => _buildExtendDialog(),
    );

    if (days == null) return;

    await ref.read(membershipServiceProvider).extendMembership(
      membershipId: membership.id!,
      additionalDays: days,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Extended by $days days'), backgroundColor: Colors.green),
      );
      ref.invalidate(allMembershipsProvider);
      ref.invalidate(membershipNotifierProvider);
    }
  }

  Future<void> _deactivateMembership(MembershipModel membership) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: const Text('Deactivate Membership'),
        content: const Text('Are you sure you want to deactivate this membership?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(membershipServiceProvider).deactivateMembership(membership.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Membership deactivated')),
        );
        ref.invalidate(allMembershipsProvider);
        ref.invalidate(membershipNotifierProvider);
      }
    }
  }

  Widget _buildDurationDialog() {
    int selectedDays = 365;
    return StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: const Text('Approval Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<int>(
              title: const Text('1 Month (30 days)'),
              value: 30,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
            RadioListTile<int>(
              title: const Text('6 Months (180 days)'),
              value: 180,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
            RadioListTile<int>(
              title: const Text('1 Year (365 days)'),
              value: 365,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
            RadioListTile<int>(
              title: const Text('2 Years (730 days)'),
              value: 730,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selectedDays),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  Widget _buildRejectDialog() {
    final controller = TextEditingController();
    return AlertDialog(
      backgroundColor: AppTheme.darkPurple,
      title: const Text('Reject Membership'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          labelText: 'Reason (optional)',
          hintText: 'Enter rejection reason',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Reject'),
        ),
      ],
    );
  }

  Widget _buildExtendDialog() {
    int selectedDays = 30;
    return StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: const Text('Extend Membership'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<int>(
              title: const Text('30 days'),
              value: 30,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
            RadioListTile<int>(
              title: const Text('90 days'),
              value: 90,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
            RadioListTile<int>(
              title: const Text('180 days'),
              value: 180,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
            RadioListTile<int>(
              title: const Text('365 days (1 year)'),
              value: 365,
              groupValue: selectedDays,
              onChanged: (v) => setState(() => selectedDays = v!),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selectedDays),
            child: const Text('Extend'),
          ),
        ],
      ),
    );
  }
}
