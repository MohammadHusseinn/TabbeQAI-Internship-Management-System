class ApplicationModel {
  final int? id;
  final int userId;
  final int internshipId;
  final String fullName;
  final String email;
  final String phone;
  final String educationLevel;
  final String? notes;
  final String status; // 'pending', 'approved', 'rejected'
  final String appliedAt;
  final String? internshipName;
  final String? internshipTitle;

  ApplicationModel({
    this.id,
    required this.userId,
    required this.internshipId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.educationLevel,
    this.notes,
    required this.status,
    required this.appliedAt,
    this.internshipName,
    this.internshipTitle,
  });

  factory ApplicationModel.fromMap(Map<String, dynamic> map) {
    return ApplicationModel(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      internshipId: map['internshipId'] as int,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      educationLevel: map['educationLevel'] as String,
      notes: map['notes'] as String?,
      status: map['status'] as String,
      appliedAt: map['appliedAt'] as String,
      internshipName: map['internshipName'] as String?,
      internshipTitle: map['internshipTitle'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'internshipId': internshipId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'educationLevel': educationLevel,
      'notes': notes,
      'status': status,
      'appliedAt': appliedAt,
    };
  }
}