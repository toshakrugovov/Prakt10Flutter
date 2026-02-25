part of 'auth_cubit.dart';

class AuthState extends Equatable {
  final User? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    required this.user,
    required this.isLoading,
    required this.errorMessage,
  });

  const AuthState._({
    required this.user,
    required this.isLoading,
    required this.errorMessage,
  });

  const AuthState.initial() : this._(user: null, isLoading: true, errorMessage: null);

  const AuthState.unauthenticated()
      : this._(user: null, isLoading: false, errorMessage: null);

  const AuthState.authenticated(User user)
      : this._(user: user, isLoading: false, errorMessage: null);

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [user?.uid, isLoading, errorMessage];
}

