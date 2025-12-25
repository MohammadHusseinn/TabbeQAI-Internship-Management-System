class InternshipType {
  final int? id;
  final String name;
  final String title;
  final String imageUrl;
  final String shortDescription;
  final String fullDescription;
  final double price;
  final String duration;
  final String rules;
  final String status; // 'active', 'hidden'
  final String createdAt;
  final String updatedAt;

  InternshipType({
    this.id,
    required this.name,
    required this.title,
    required this.imageUrl,
    required this.shortDescription,
    required this.fullDescription,
    required this.price,
    required this.duration,
    required this.rules,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InternshipType.fromMap(Map<String, dynamic> map) {
    return InternshipType(
      id: map['id'] as int?,
      name: map['name'] as String,
      title: map['title'] as String,
      imageUrl: map['imageUrl'] as String,
      shortDescription: map['shortDescription'] as String,
      fullDescription: map['fullDescription'] as String,
      price: (map['price'] as num).toDouble(),
      duration: map['duration'] as String,
      rules: map['rules'] as String,
      status: map['status'] as String,
      createdAt: map['createdAt'] as String,
      updatedAt: map['updatedAt'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'imageUrl': imageUrl,
      'shortDescription': shortDescription,
      'fullDescription': fullDescription,
      'price': price,
      'duration': duration,
      'rules': rules,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  bool get isActive => status == 'active';
}