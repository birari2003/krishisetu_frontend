// lib/farmer_model.dart

class Farmer {
  final String? id;
  final String? name;
  final String? phone;
  final String email;
  final String state;
  final String district;
  final String city;
  final String village;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Farmer({
    this.id,
    this.name,
    this.phone,
    required this.email,
    required this.state,
    required this.district,
    required this.city,
    required this.village,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) {
    return Farmer(
      id: json['_id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      state: json['state'],
      district: json['district'],
      city: json['city'],
      village: json['village'],
      status: json['status'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      'email': email,
      'state': state,
      'district': district,
      'city': city,
      'village': village,
      if (status != null) 'status': status,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }
}