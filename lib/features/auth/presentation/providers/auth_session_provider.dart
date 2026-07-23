import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/services/local_auth_service.dart';

class AuthSessionState {
  const AuthSessionState({
    required this.email,
    required this.couturierId,
    required this.couturierNom,
  });

  const AuthSessionState.signedOut()
      : email = null,
        couturierId = null,
        couturierNom = null;

  final String? email;
  final String? couturierId;
  final String? couturierNom;

  bool get isSignedIn =>
      email != null && couturierId != null && couturierId!.isNotEmpty;

  factory AuthSessionState.fromStorage() {
    final email = LocalAuthService.currentUser;
    final couturierId = LocalAuthService.currentCouturierId;

    if (email == null || couturierId == null || couturierId.isEmpty) {
      return const AuthSessionState.signedOut();
    }

    final couturier = LocalAuthService.currentCouturier;
    return AuthSessionState(
      email: email,
      couturierId: couturierId,
      couturierNom: couturier?.nom,
    );
  }
}

class AuthSessionController extends StateNotifier<AuthSessionState> {
  AuthSessionController() : super(AuthSessionState.fromStorage());

  void refresh() {
    state = AuthSessionState.fromStorage();
  }

  Future<void> register({
    required String nom,
    required String email,
    required String telephone,
    required String motDePasse,
  }) async {
    await LocalAuthService.registerCouturier(
      nom: nom,
      email: email,
      telephone: telephone,
      motDePasse: motDePasse,
    );
    refresh();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await LocalAuthService.signIn(email, password);
    refresh();
  }

  Future<void> updateProfile({
    required String nom,
    required String email,
    required String telephone,
    String? motDePasse,
  }) async {
    await LocalAuthService.updateCurrentCouturier(
      nom: nom,
      email: email,
      telephone: telephone,
      motDePasse: motDePasse,
    );
    refresh();
  }

  Future<void> signOut() async {
    await LocalAuthService.signOut();
    state = const AuthSessionState.signedOut();
  }
}

final authSessionProvider =
    StateNotifierProvider<AuthSessionController, AuthSessionState>(
  (ref) => AuthSessionController(),
);
