import '../database/database_helper.dart';
import '../models/membership_model.dart';

class MembershipService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<Map<String, dynamic>> applyForMembership({
    required int userId,
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String nationalId,
    required String address,
    required String city,
    required String country,
  }) async {
    return await _db.applyForMembership(
      userId: userId,
      fullName: fullName,
      email: email,
      phone: phone,
      dateOfBirth: dateOfBirth,
      nationalId: nationalId,
      address: address,
      city: city,
      country: country,
    );
  }

  Future<MembershipModel?> getUserMembership(int userId) async {
    final data = await _db.getUserMembership(userId);
    return data != null ? MembershipModel.fromMap(data) : null;
  }

  Future<List<MembershipModel>> getAllMemberships() async {
    final data = await _db.getAllMemberships();
    return data.map((e) => MembershipModel.fromMap(e)).toList();
  }

  Future<void> approveMembership({
    required int membershipId,
    required int approvedByUserId,
    int durationDays = 365,
  }) async {
    await _db.approveMembership(
      membershipId: membershipId,
      approvedByUserId: approvedByUserId,
      durationDays: durationDays,
    );
  }

  Future<void> rejectMembership({
    required int membershipId,
    String? reason,
  }) async {
    await _db.rejectMembership(
      membershipId: membershipId,
      reason: reason,
    );
  }

  Future<void> extendMembership({
    required int membershipId,
    required int additionalDays,
  }) async {
    await _db.extendMembership(
      membershipId: membershipId,
      additionalDays: additionalDays,
    );
  }

  Future<void> deactivateMembership(int membershipId) async {
    await _db.deactivateMembership(membershipId);
  }

  Future<Map<String, dynamic>?> validateMembershipQR(String qrData) async {
    return await _db.validateMembershipQR(qrData);
  }
}