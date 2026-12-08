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
  };

  factory UserModel.fromMap(Map<dynamic, dynamic> map) => UserModel(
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
  );

  UserModel copyWith({
    String? fullName,
    String? rollNumber,
    String? department,
    int? semester,
    String? campus,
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
  );
}
