import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

abstract interface class AuthRepository {
  Future<UserModel> register({
    required String fullName,
    required String email,
    String rollNumber = '',
    String department = 'Computer Science',
    int semester = 1,
    required String campus,
    required String password,
  });

  Future<UserModel> login({required String email, required String password});

  Future<UserModel?> currentUser();

  Future<bool> isLoggedIn();

  Future<void> logout();

  Future<UserModel> updateProfile({
    required UserModel user,
    required String fullName,
    required String rollNumber,
    required String department,
    required int semester,
    required String campus,
    Uint8List? avatarBytes,
    String? avatarPath,
    bool clearAvatar = false,
  });

  Future<void> changePassword({
    required UserModel user,
    required String currentPassword,
    required String newPassword,
  });
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({this.usersBox, this.sessionBox});

  final Box<dynamic>? usersBox;
  final Box<dynamic>? sessionBox;
  final Map<String, Object?> _memoryUsers = {};
  String? _memorySession;

  static const String _activeUserKey = 'active_user_email';
  static final Random _random = Random.secure();

  String _normalizedEmail(String email) => email.trim().toLowerCase();

  String _normalizedPassword(String password) => password.trim();

  void _validateNumlEmail(String email) {
    final pattern =
        '^[A-Za-z0-9._%+-]+@${RegExp.escape(AppConstants.allowedEmailDomain)}\$';
    if (!RegExp(pattern, caseSensitive: false).hasMatch(email.trim())) {
      throw const AuthException('Please enter a valid NUML email address');
    }
  }

  void _validatePassword(String password) {
    final trimmed = _normalizedPassword(password);
    if (trimmed.length < 8 ||
        !RegExp('[A-Za-z]').hasMatch(trimmed) ||
        !RegExp('[0-9]').hasMatch(trimmed)) {
      throw const AuthException(
        'Use at least 8 characters with a letter and a number',
      );
    }
  }

  String _newSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hashPassword(String salt, String password) => sha256
      .convert(utf8.encode('$salt:${_normalizedPassword(password)}'))
      .toString();

  Object? _readUser(String email) =>
      usersBox?.get(email) ?? _memoryUsers[email];

  Future<void> _writeUser(String email, Map<String, Object?> user) async {
    final box = usersBox;
    if (box != null) {
      await box.put(email, user);
      await box.flush();
    } else {
      _memoryUsers[email] = user;
    }
  }

  String? _readSession() =>
      sessionBox?.get(_activeUserKey) as String? ?? _memorySession;

  Future<void> _writeSession(String email) async {
    final box = sessionBox;
    if (box != null) {
      await box.put(_activeUserKey, email);
      await box.flush();
    } else {
      _memorySession = email;
    }
  }

  Future<void> _clearSession() async {
    final box = sessionBox;
    if (box != null) {
      await box.delete(_activeUserKey);
      await box.flush();
    }
    _memorySession = null;
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String email,
    String rollNumber = '',
    String department = 'Computer Science',
    int semester = 1,
    required String campus,
    required String password,
  }) async {
    _validateNumlEmail(email);
    if (fullName.trim().length < 3) {
      throw const AuthException('Enter your full name');
    }
    _validatePassword(password);
    final normalizedEmail = _normalizedEmail(email);
    if (_readUser(normalizedEmail) != null) {
      throw const AuthException('An account with this email already exists');
    }

    final salt = _newSalt();
    final user = UserModel(
      id: normalizedEmail,
      fullName: fullName.trim(),
      email: normalizedEmail,
      rollNumber: rollNumber.trim(),
      department: department,
      semester: semester,
      campus: campus,
      passwordHash: _hashPassword(salt, password),
      salt: salt,
      createdAt: DateTime.now(),
    );
    await _writeUser(normalizedEmail, user.toMap());
    await _writeSession(normalizedEmail);
    return user;
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    _validateNumlEmail(email);
    if (_normalizedPassword(password).isEmpty) {
      throw const AuthException('Enter your password');
    }
    final normalizedEmail = _normalizedEmail(email);
    final storedValue = _readUser(normalizedEmail);
    if (storedValue is! Map) {
      throw const AuthException('No account found for this email');
    }
    final user = UserModel.fromMap(storedValue);
    if (_hashPassword(user.salt, password) != user.passwordHash) {
      throw const AuthException('Incorrect password');
    }
    await _writeSession(normalizedEmail);
    return user;
  }

  @override
  Future<UserModel?> currentUser() async {
    final email = _readSession();
    if (email == null) return null;
    final storedValue = _readUser(_normalizedEmail(email));
    if (storedValue is! Map) return null;
    return UserModel.fromMap(storedValue);
  }

  @override
  Future<bool> isLoggedIn() async => await currentUser() != null;

  @override
  Future<void> logout() => _clearSession();

  @override
  Future<UserModel> updateProfile({
    required UserModel user,
    required String fullName,
    required String rollNumber,
    required String department,
    required int semester,
    required String campus,
    Uint8List? avatarBytes,
    String? avatarPath,
    bool clearAvatar = false,
  }) async {
    final updatedUser = user.copyWith(
      fullName: fullName.trim(),
      rollNumber: rollNumber.trim(),
      department: department,
      semester: semester,
      campus: campus,
      avatarBytes: avatarBytes,
      avatarPath: avatarPath,
      clearAvatar: clearAvatar,
    );
    await _writeUser(updatedUser.email, updatedUser.toMap());
    return updatedUser;
  }

  @override
  Future<void> changePassword({
    required UserModel user,
    required String currentPassword,
    required String newPassword,
  }) async {
    _validatePassword(newPassword);
    if (_hashPassword(user.salt, currentPassword) != user.passwordHash) {
      throw const AuthException('Incorrect current password');
    }
    final salt = _newSalt();
    final updatedUser = UserModel(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      rollNumber: user.rollNumber,
      department: user.department,
      semester: user.semester,
      campus: user.campus,
      passwordHash: _hashPassword(salt, newPassword),
      salt: salt,
      createdAt: user.createdAt,
      avatarBytes: user.avatarBytes,
      avatarPath: user.avatarPath,
    );
    await _writeUser(updatedUser.email, updatedUser.toMap());
  }
}
