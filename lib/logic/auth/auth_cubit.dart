import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  Future<void> initialize() async {
    emit(const AuthLoading());
    try {
      final user = await _repository.currentUser();
      emit(user == null ? const Unauthenticated() : Authenticated(user));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const AuthError('Could not restore your account. Please sign in.'));
    }
  }

  Future<UserModel?> register({
    required String fullName,
    required String email,
    required String rollNumber,
    required String department,
    required int semester,
    required String campus,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.register(
        fullName: fullName,
        email: email,
        rollNumber: rollNumber,
        department: department,
        semester: semester,
        campus: campus,
        password: password,
      );
      emit(Authenticated(user));
      return user;
    } on AuthException catch (error) {
      emit(AuthError(error.message));
      return null;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const AuthError('Account creation failed. Please try again.'));
      return null;
    }
  }

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(email: email, password: password);
      emit(Authenticated(user));
      return user;
    } on AuthException catch (error) {
      emit(AuthError(error.message));
      return null;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const AuthError('Sign in failed. Please try again.'));
      return null;
    }
  }

  void continueAsGuest() => emit(const Guest());

  Future<void> logout() async {
    await _repository.logout();
    emit(const Unauthenticated());
  }

  Future<UserModel?> updateProfile({
    required String fullName,
    required String rollNumber,
    required String department,
    required int semester,
    required String campus,
  }) async {
    final currentState = state;
    if (currentState is! Authenticated) return null;
    final user = await _repository.updateProfile(
      user: currentState.user,
      fullName: fullName,
      rollNumber: rollNumber,
      department: department,
      semester: semester,
      campus: campus,
    );
    emit(Authenticated(user));
    return user;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final currentState = state;
    if (currentState is! Authenticated) {
      throw const AuthException('Sign in to change your password');
    }
    await _repository.changePassword(
      user: currentState.user,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    emit(Authenticated(currentState.user));
  }
}
