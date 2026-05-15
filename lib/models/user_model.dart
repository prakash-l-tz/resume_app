import 'dart:convert';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String hashedPassword;
  final String? profileImagePath;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.hashedPassword,
    this.profileImagePath,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
        uid: m['uid'] ?? '',
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        hashedPassword: m['hashedPassword'] ?? '',
        profileImagePath: m['profileImagePath'],
        createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'hashedPassword': hashedPassword,
        'profileImagePath': profileImagePath,
        'createdAt': createdAt.toIso8601String(),
      };

  String toJson() => json.encode(toMap());
  factory UserModel.fromJson(String j) => UserModel.fromMap(json.decode(j));

  UserModel copyWith({String? name, String? profileImagePath}) => UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email,
        hashedPassword: hashedPassword,
        profileImagePath: profileImagePath ?? this.profileImagePath,
        createdAt: createdAt,
      );
}
