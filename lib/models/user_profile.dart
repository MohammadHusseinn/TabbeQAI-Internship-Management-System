class UserProfile {
  final int id;
  final String email;
  final String fullName;
  final String? profileImagePath;
  final String role; // 'user', 'admin', 'super_admin'
  final String status; // 'active', 'pending', 'disabled'
  final int failedLoginAttempts;
  final String? lockedUntil;
  final String createdAt;
  final String? createdBy;

  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.profileImagePath,
    required this.role,
    required this.status,
    required this.failedLoginAttempts,
    this.lockedUntil,
    required this.createdAt,
    this.createdBy,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as int,
      email: map['email'] as String,
      fullName: map['fullName'] as String,
      profileImagePath: map['profileImagePath'] as String?,
      role: map['role'] as String,
      status: map['status'] as String,
      failedLoginAttempts: map['failedLoginAttempts'] as int,
      lockedUntil: map['lockedUntil'] as String?,
      createdAt: map['createdAt'] as String,
      createdBy: map['createdBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'profileImagePath': profileImagePath,
      'role': role,
      'status': status,
      'failedLoginAttempts': failedLoginAttempts,
      'lockedUntil': lockedUntil,
      'createdAt': createdAt,
      'createdBy': createdBy,
    };
  }

  bool get isSuperAdmin => role == 'super_admin';
  bool get isAdmin => role == 'admin' || role == 'super_admin';
  bool get isActive => status == 'active';
}