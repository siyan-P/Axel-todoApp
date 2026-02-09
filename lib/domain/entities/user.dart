import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String username;
  final DateTime? dob;
  final String? bio;
  final String? phone;
  final String? imagePath;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.username,
    this.dob,
    this.bio,
    this.phone,
    this.imagePath,
  });

  /// Calculates profile completeness percentage (0.0 to 1.0)
  double get completeness {
    int total = 7; // name, email, username, dob, bio, phone, image
    int filled = 0;
    if (name.isNotEmpty) filled++;
    if (email.isNotEmpty) filled++;
    if (username.isNotEmpty) filled++;
    if (dob != null) filled++;
    if (bio?.isNotEmpty ?? false) filled++;
    if (phone?.isNotEmpty ?? false) filled++;
    if (imagePath?.isNotEmpty ?? false) filled++;

    return filled / total;
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? username,
    DateTime? dob,
    String? bio,
    String? phone,
    String? imagePath,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      username: username ?? this.username,
      dob: dob ?? this.dob,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    username,
    dob,
    bio,
    phone,
    imagePath,
  ];
}
