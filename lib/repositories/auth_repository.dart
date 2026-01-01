import '../services/firebase_service.dart';

class AuthRepository {
  final FirebaseService firebase;
  AuthRepository(this.firebase);

  Stream<bool> isLoggedIn() =>
      firebase.authStateChanges().map((u) => u != null);

  Future<void> register(String email, String password) =>
      firebase.register(email, password);

  Future<void> login(String email, String password) =>
      firebase.login(email, password);

  Future<void> logout() => firebase.logout();
}
