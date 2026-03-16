class UserModel {
  final String? id;
  final String? username;
  final String? role;
  final String? phone; 
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final String? imageLink;
  final String? telegram;
  final DateTime? birthDate;
  final List<RoleModel> roles;

  UserModel({
    this.id,
    this.username,
    this.role,
    this.phone,
    this.email,
    this.firstName, 
    this.lastName, 
    this.gender, 
    this.imageLink,
    this.telegram,
    this.birthDate,
    this.roles = const [], 
  });

  String get fullName => '$firstName $lastName'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'] ?? '',
      role: json['role'],
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      gender: json['gender'] ?? '',
      imageLink: json['image_link'] ?? '',
      telegram: json['telegram'] ?? '',
      birthDate: json['date_of_birth'] != null ? DateTime.tryParse(json['date_of_birth']) : null,
      roles: List<RoleModel>.from((json['roles'] as List).map((x) => RoleModel.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      // 'role': role,
      'phone': phone,
      // 'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'gender': gender,
      // 'image_link': imageLink,
      // 'telegram': telegram,
      'date_of_birth': birthDate?.toIso8601String(),
      // 'roles': roles.map((x) => x.toJson()).toList(),
    };
  }
}

class RoleModel {
  final String id;
  final String name;
  final bool isSuperUser;

  RoleModel({
    required this.id,
    required this.name,
    required this.isSuperUser,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: json['id'],
      name: json['name'] ?? '-;-',
      isSuperUser: json['is_superuser'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'is_superuser': isSuperUser,
    };
  }
}