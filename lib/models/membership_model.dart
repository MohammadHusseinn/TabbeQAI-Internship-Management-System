class MembershipModel {
  final int? id;
  final int userId;
  final String fullName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String nationalId;
  final String address;
  final String city;
  final String country;
  final String status;
  final double price;
  final String? startDate;
  final String? expiryDate;
  final String createdAt;
  final String? approvedBy;
  final String? approvedAt;
  final String? rejectionReason;
  final String? userName;
  final String? userEmail;

  MembershipModel({
    this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.nationalId,
    required this.address,
    required this.city,
    required this.country,
    required this.status,
    required this.price,
    this.startDate,
    this.expiryDate,
    required this.createdAt,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.userName,
    this.userEmail,
  });

  factory MembershipModel.fromMap(Map<String, dynamic> map) {
    return MembershipModel(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      dateOfBirth: map['dateOfBirth'] as String,
      nationalId: map['nationalId'] as String,
      address: map['address'] as String,
      city: map['city'] as String,
      country: map['country'] as String,
      status: map['status'] as String,
      price: (map['price'] as num).toDouble(),
      startDate: map['startDate'] as String?,
      expiryDate: map['expiryDate'] as String?,
      createdAt: map['createdAt'] as String,
      approvedBy: map['approvedBy'] as String?,
      approvedAt: map['approvedAt'] as String?,
      rejectionReason: map['rejectionReason'] as String?,
      userName: map['userName'] as String?,
      userEmail: map['userEmail'] as String?,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isExpired => status == 'expired';
  
  bool get isActive {
    if (status != 'approved') return false;
    if (expiryDate == null) return false;
    return DateTime.now().isBefore(DateTime.parse(expiryDate!));
  }

  String generateQRData() {
    return 'MEMBER:$id:$userId:$expiryDate';
  }

  int get daysRemaining {
    if (expiryDate == null) return 0;
    final expiry = DateTime.parse(expiryDate!);
    final now = DateTime.now();
    if (now.isAfter(expiry)) return 0;
    return expiry.difference(now).inDays;
  }
}
