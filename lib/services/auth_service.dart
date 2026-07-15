import 'package:firebase_auth/firebase_auth.dart';

/// Plain email/password auth deliberately chosen over email-link
/// passwordless sign-in: since Firebase Dynamic Links were retired,
/// email-link sign-in on mobile needs custom App Links/Universal Links
/// configured per platform. Email/password works identically on web and
/// mobile with zero extra native config — the safeguard here isn't the
/// auth *method*, it's that only pre-approved company emails can ever
/// get an account (enforced server-side, see functions/src/index.ts).
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  /// First-time account setup. The `beforeUserCreated` blocking Cloud
  /// Function rejects this if the email isn't in the `employees`
  /// allow-list or an account already exists for it — see functions/.
  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
  }

  Future<void> signOut() => _auth.signOut();
}
