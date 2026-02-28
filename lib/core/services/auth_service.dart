import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_service.dart';
import '../../shared/models/models.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel?> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    if (cred.user == null) return null;

    final uid = cred.user!.uid;
    final fs  = FirestoreService();

    for (int i = 0; i < 3; i++) {
      final userModel = await fs.getUser(uid);
      if (userModel != null) return userModel;
      await Future.delayed(const Duration(milliseconds: 500));
    }

    return null;
  }

  Future<UserCredential> createAccount(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<String> createVendorAccount(String email, String password) async {
    final secondaryApp = await Firebase.initializeApp(
      name: 'vendorCreation',
      options: Firebase.app().options,
    );
    try {
      final cred = await FirebaseAuth.instanceFor(app: secondaryApp)
          .createUserWithEmailAndPassword(email: email, password: password);
      return cred.user!.uid;
    } finally {
      await secondaryApp.delete();
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}  // ← class ends here, providers below

// ── Providers ──────────────────────────────────────────────────────────────────
final authServiceProvider      = Provider<AuthService>((ref) => AuthService());
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

final authStateProvider = StreamProvider<User?>((ref) =>
ref.read(authServiceProvider).authStateChanges);

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return null;
  return ref.read(firestoreServiceProvider).getUser(user.uid);
});