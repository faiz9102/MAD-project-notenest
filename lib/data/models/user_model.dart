import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.rollNumber,
    required this.department,
    required this.semester,
    required this.campus,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    this.avatarBytes,
    this.avatarPath,
  });

  final String id;
  final String fullName;
  final String email;
  final String rollNumber;
  final String department;
  final int semester;
  final String campus;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final Uint8List? avatarBytes;
  final String? avatarPath;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return parts.isEmpty ? 'NU' : parts;
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    rollNumber,
    department,
    semester,
    campus,
    passwordHash,
    salt,
    createdAt,
    avatarBytes != null ? base64Encode(avatarBytes!) : null,
    avatarPath,
  ];

  Map<String, Object?> toMap() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'rollNumber': rollNumber,
    'department': department,
    'semester': semester,
    'campus': campus,
    'passwordHash': passwordHash,
    'salt': salt,
    'createdAt': createdAt.toIso8601String(),
    'avatarBase64': avatarBytes != null ? base64Encode(avatarBytes!) : null,
    'avatarPath': avatarPath,
  };

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    Uint8List? decodedAvatar;
    final rawAvatar = map['avatarBase64'];
    if (rawAvatar is String && rawAvatar.isNotEmpty) {
      try {
        decodedAvatar = base64Decode(rawAvatar);
      } catch (_) {
        decodedAvatar = null;
      }
    } else if (map['avatarBytes'] is List) {
      decodedAvatar = Uint8List.fromList(
        (map['avatarBytes'] as List).cast<int>(),
      );
    }

    return UserModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      rollNumber: map['rollNumber'] as String,
      department: map['department'] as String,
      semester: (map['semester'] as num).toInt(),
      campus: map['campus'] as String,
      passwordHash: map['passwordHash'] as String,
      salt: map['salt'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      avatarBytes: decodedAvatar,
      avatarPath: map['avatarPath'] as String?,
    );
  }

  UserModel copyWith({
    String? fullName,
    String? rollNumber,
    String? department,
    int? semester,
    String? campus,
    Uint8List? avatarBytes,
    String? avatarPath,
    bool clearAvatar = false,
  }) => UserModel(
    id: id,
    fullName: fullName ?? this.fullName,
    email: email,
    rollNumber: rollNumber ?? this.rollNumber,
    department: department ?? this.department,
    semester: semester ?? this.semester,
    campus: campus ?? this.campus,
    passwordHash: passwordHash,
    salt: salt,
    createdAt: createdAt,
    avatarBytes: clearAvatar ? null : (avatarBytes ?? this.avatarBytes),
    avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
  );
}
