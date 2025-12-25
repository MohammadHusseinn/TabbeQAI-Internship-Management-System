import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_theme.dart';
import '../../providers/membership_provider.dart';
import 'membership_card_screen.dart';
import 'apply_membership_screen.dart';

class MembershipScreen extends ConsumerWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membershipAsync = ref.watch(membershipNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Membership'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(membershipNotifierProvider.notifier).refresh(),
          ),
        ],
      ),
      body: membershipAsync.when(
        data: (membership) {
          if (membership == null) {
            // No membership - show apply option
            return _buildNoMembership(context);
          }

          if (membership.isPending) {
            return _buildPendingMembership(context, membership);
          }

          if (membership.isRejected) {
            return _buildRejectedMembership(context, membership);
          }

          if (membership.isActive) {
            return _buildActiveMembership(context, membership);
          }

          if (membership.isExpired) {
            return _buildExpiredMembership(context, membership);
          }

          return const Center(child: Text('Unknown status'));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
        ),
      ),
    );
  }

  Widget _buildNoMembership(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.purple.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.card_membership, size: 80, color: AppTheme.purple),
            ),
            const SizedBox(height: 32),
            const Text(
              'Get Your Membership',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Become a member and enjoy exclusive benefits!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),
            Card(
              color: AppTheme.darkPurple,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Membership Fee',
                      style: TextStyle(fontSize: 18, color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '\$2.00',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.lightPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'per year',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ApplyMembershipScreen()),
                );
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('Apply Now'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 50),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingMembership(BuildContext context, membership) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.hourglass_empty, size: 80, color: Colors.orange),
            ),
            const SizedBox(height: 32),
            const Text(
              'Pending Approval',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your membership application is under review.\nYou will be notified once approved.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),
            Card(
              color: AppTheme.darkPurple,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildInfoRow('Status', 'Pending', Colors.orange),
                    const Divider(),
                    _buildInfoRow('Applied on', membership.createdAt.split('T')[0], Colors.white70),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectedMembership(BuildContext context, membership) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cancel, size: 80, color: Colors.red),
            const SizedBox(height: 32),
            const Text(
              'Application Rejected',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (membership.rejectionReason != null)
              Text(
                membership.rejectionReason!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ApplyMembershipScreen()),
                );
              },
              child: const Text('Apply Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveMembership(BuildContext context, membership) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified, size: 80, color: Colors.green),
          ),
          const SizedBox(height: 24),
          const Text(
            'Active Membership',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          Card(
            color: AppTheme.darkPurple,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildInfoRow('Status', 'Active', Colors.green),
                  const Divider(),
                  _buildInfoRow('Start Date', membership.startDate?.split('T')[0] ?? 'N/A', Colors.white70),
                  const Divider(),
                  _buildInfoRow('Expiry Date', membership.expiryDate?.split('T')[0] ?? 'N/A', Colors.white70),
                  const Divider(),
                  _buildInfoRow('Days Remaining', '${membership.daysRemaining} days', 
                    membership.daysRemaining < 30 ? Colors.orange : Colors.green),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MembershipCardScreen(membership: membership),
                ),
              );
            },
            icon: const Icon(Icons.qr_code),
            label: const Text('View Membership Card'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              textStyle: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiredMembership(BuildContext context, membership) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.schedule, size: 80, color: Colors.grey),
            const SizedBox(height: 32),
            const Text(
              'Membership Expired',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Expired on: ${membership.expiryDate?.split('T')[0] ?? 'N/A'}',
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ApplyMembershipScreen()),
                );
              },
              child: const Text('Renew Membership'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: valueColor),
          ),
        ],
      ),
    );
  }
}