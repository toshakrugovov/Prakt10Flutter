import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/firebase_auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuthRepository authRepository;
  late final StreamSubscription<User?> _sub;

  AuthCubit({required this.authRepository}) : super(const AuthState.initial()) {
    _sub = authRepository.authStateChanges().listen((user) {
      if (user == null) {
        emit(const AuthState.unauthenticated());
      } else {
        emit(AuthState.authenticated(user));
      }
    });
  }

  Future<void> signIn(String email, String password) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      await authRepository.signIn(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      final message = () {
        switch (e.code) {
          case 'invalid-email':
            return 'Некорректный формат email';
          case 'user-not-found':
            return 'Пользователь с таким email не найден';
          case 'wrong-password':
            return 'Неверный пароль';
          case 'network-request-failed':
            return 'Сетевая ошибка. Проверьте интернет и попробуйте ещё раз.';
          default:
            return e.message ?? 'Ошибка входа';
        }
      }();
      emit(state.copyWith(
        isLoading: false,
        errorMessage: message,
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Неизвестная ошибка входа',
      ));
    }
  }

  Future<void> signUp(String email, String password) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      await authRepository.signUp(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      final message = () {
        switch (e.code) {
          case 'invalid-email':
            return 'Некорректный формат email';
          case 'email-already-in-use':
            return 'Пользователь с таким email уже зарегистрирован';
          case 'weak-password':
            return 'Слишком слабый пароль. Минимум 6 символов.';
          case 'network-request-failed':
            return 'Сетевая ошибка. Проверьте интернет и попробуйте ещё раз.';
          default:
            return e.message ?? 'Ошибка регистрации';
        }
      }();
      emit(state.copyWith(
        isLoading: false,
        errorMessage: message,
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Неизвестная ошибка регистрации',
      ));
    }
  }

  Future<void> signOut() async {
    await authRepository.signOut();
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}

