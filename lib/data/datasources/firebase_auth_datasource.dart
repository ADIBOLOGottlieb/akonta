import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:stock_management_app/domain/entities/user.dart' as domain_user;

class FirebaseAuthDataSource {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  Future<domain_user.User?> login(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (result.user != null) {
      // Fetch additional user data from Firestore if needed
      return domain_user.User(
        uid: result.user!.uid,
        email: result.user!.email!,
        name: result.user!.displayName ?? '',
        role: 'user', // Default, fetch from Firestore
      );
    }
    return null;
  }

  Future<domain_user.User?> signup(
    String email,
    String password,
    String name,
  ) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.updateDisplayName(name);
    return domain_user.User(
      uid: result.user!.uid,
      email: result.user!.email!,
      name: name,
      role: 'user',
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Stream<domain_user.User?> get authStateChanges {
    return _auth.authStateChanges().map((firebaseUser) {
      if (firebaseUser != null) {
        return domain_user.User(
          uid: firebaseUser.uid,
          email: firebaseUser.email!,
          name: firebaseUser.displayName ?? '',
          role: 'user',
        );
      }
      return null;
    });
  }
}
