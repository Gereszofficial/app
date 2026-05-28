import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';

class AuthState {
  final UserRole role;
  final bool locationPermissionGranted;
  final AppUser? currentUser;

  const AuthState({
    this.role = UserRole.none,
    this.locationPermissionGranted = false,
    this.currentUser,
  });

  AuthState copyWith({
    UserRole? role,
    bool? locationPermissionGranted,
    AppUser? currentUser,
  }) =>
      AuthState(
        role: role ?? this.role,
        locationPermissionGranted:
            locationPermissionGranted ?? this.locationPermissionGranted,
        currentUser: currentUser ?? this.currentUser,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void selectRole(UserRole role) {
    final user = role == UserRole.customer
        ? AppUser.mockCustomer
        : AppUser.mockProfessional;
    state = state.copyWith(role: role, currentUser: user);
  }

  void grantLocationPermission() {
    state = state.copyWith(locationPermissionGranted: true);
  }

  void reset() {
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
