import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/membership_model.dart';
import '../services/membership_service.dart';
import '../services/session_service.dart';

// -----------------------
// Membership service provider
// -----------------------
final membershipServiceProvider = Provider((ref) => MembershipService());

// -----------------------
// ✅ FIXED: Reactive session service provider
// -----------------------
final sessionServiceProvider = ChangeNotifierProvider<SessionService>((ref) {
  return SessionService.instance;
});

// -----------------------
// ✅ FIXED: Reactive current user ID provider
// -----------------------
final userIdProvider = Provider<int?>((ref) {
  final session = ref.watch(sessionServiceProvider);
  return session.userId; // ✅ Now reactive to session changes!
});

// -----------------------
// Fetch membership for current user
// -----------------------
final userMembershipProvider = FutureProvider<MembershipModel?>((ref) async {
  final userId = ref.watch(userIdProvider);
  if (userId == null) return null;
  return await ref.read(membershipServiceProvider).getUserMembership(userId);
});

// -----------------------
// Fetch all memberships (for admin or management screen)
// -----------------------
final allMembershipsProvider = FutureProvider<List<MembershipModel>>((ref) async {
  return await ref.read(membershipServiceProvider).getAllMemberships();
});

// -----------------------
// StateNotifier for membership (reactive to user ID changes)
// -----------------------
class MembershipNotifier extends StateNotifier<AsyncValue<MembershipModel?>> {
  final MembershipService _service;
  final Ref _ref;

  MembershipNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    _loadMembership();
    
    // ✅ Listen to userId changes and reload automatically
    _ref.listen<int?>(userIdProvider, (previous, next) {
      if (previous != next) {
        _loadMembership();
      }
    });
  }

  Future<void> _loadMembership() async {
    final userId = _ref.read(userIdProvider);
    
    if (userId == null) {
      state = const AsyncValue.data(null);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final membership = await _service.getUserMembership(userId);
      state = AsyncValue.data(membership);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    await _loadMembership();
  }
}

// -----------------------
// Membership notifier provider
// -----------------------
final membershipNotifierProvider =
    StateNotifierProvider<MembershipNotifier, AsyncValue<MembershipModel?>>((ref) {
  final service = ref.watch(membershipServiceProvider);
  return MembershipNotifier(service, ref);
});