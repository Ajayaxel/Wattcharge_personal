// ignore_for_file: avoid_print
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wattcharge/core/api/api_client.dart';
import 'package:wattcharge/features/auth/data/models/user_model.dart';
import 'package:wattcharge/features/auth/data/repositories/auth_repository.dart';

// ==========================================
// Auth Events
// ==========================================
abstract class AuthEvent {}

class AuthCheckStatus extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  
  AuthLoginRequested(this.email, this.password);
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String phoneNumber;
  final String password;
  final String confirmPassword;

  AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.confirmPassword,
  });
}

class AuthLogoutRequested extends AuthEvent {}

// ==========================================
// Auth States
// ==========================================
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  final String token;
  final String message;
  
  AuthAuthenticated(this.user, this.token, [this.message = 'Session restored.']);
}

class AuthUnauthenticated extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  
  AuthFailure(this.message);
}

// ==========================================
// Auth BLoC
// ==========================================
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AuthCheckStatus>(_onCheckStatus);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  /// Checks if a valid session exists in SharedPreferences.
  Future<void> _onCheckStatus(AuthCheckStatus event, Emitter<AuthState> emit) async {
    try {
      final user = await _authRepository.getProfile();
      final token = await _authRepository.getToken();
      if (user != null && token != null) {
        emit(AuthAuthenticated(user, token, 'Session restored.'));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  /// Triggers login API.
  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.login(event.email, event.password);
      emit(AuthAuthenticated(result['user'], result['token'], result['message']));
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      print('Login error: $e'); // Print error to console
      emit(AuthFailure('An unexpected network error occurred. Please try again.'));
    }
  }

  /// Triggers registration API.
  Future<void> _onRegisterRequested(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.register(
        name: event.name,
        email: event.email,
        phoneNumber: event.phoneNumber,
        password: event.password,
        confirmPassword: event.confirmPassword,
      );
      emit(AuthAuthenticated(result['user'], result['token'], result['message']));
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      print('Registration error: $e'); // Print error to console
      emit(AuthFailure('An unexpected network error occurred. Please try again.'));
    }
  }

  /// Handles user logout.
  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.logout();
      emit(AuthUnauthenticated());
    } catch (_) {
      emit(AuthFailure('An error occurred during logout.'));
    }
  }
}
