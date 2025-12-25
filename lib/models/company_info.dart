class CompanyInfo {
  final int? id;
  final String logoUrl;
  final String title;
  final String description;
  final String whatsappNumber;
  final String? bannerImageUrl;
  final String updatedAt;

  CompanyInfo({
    this.id,
    required this.logoUrl,
    required this.title,
    required this.description,
    required this.whatsappNumber,
    this.bannerImageUrl,
    required this.updatedAt,
  });

  factory CompanyInfo.fromMap(Map<String, dynamic> map) {
    return CompanyInfo(
      id: map['id'] as int?,
      logoUrl: map['logoUrl'] as String,
      title: map['companyTitle'] as String,
      description: map['companyDescription'] as String,
      whatsappNumber: map['whatsappNumber'] as String,
      bannerImageUrl: map['bannerImageUrl'] as String?,
      updatedAt: map['updatedAt'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'logoUrl': logoUrl,
      'companyTitle': title,
      'companyDescription': description,
      'whatsappNumber': whatsappNumber,
      'bannerImageUrl': bannerImageUrl,
      'updatedAt': updatedAt,
    };
  }
}