import 'package:equatable/equatable.dart';
import '../../../models/profile_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthViewState extends Equatable {
  const AuthViewState({
    this.status = AuthStatus.initial,
    this.profile,
    this.errorMessage,
  });

  final AuthStatus status;
  final ProfileModel? profile;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isAdmin => profile?.isAdmin ?? false;
  bool get isLoading => status == AuthStatus.loading;

  AuthViewState copyWith({
    AuthStatus? status,
    ProfileModel? profile,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthViewState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, profile?.id, errorMessage];
}
