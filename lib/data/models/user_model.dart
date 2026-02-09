import 'package:axel_todos_app/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.username,
    super.dob,
    super.bio,
    super.phone,
    super.imagePath,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      username: json['username'] as String,
      dob: json['dob'] != null ? DateTime.parse(json['dob'] as String) : null,
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      imagePath: json['imagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'username': username,
      'dob': dob?.toIso8601String(),
      'bio': bio,
      'phone': phone,
      'imagePath': imagePath,
    };
  }
}
