import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart' show GoogleSignIn;

final authControllerProvider = AsyncNotifierProvider<AuthController, User?>(
  () => AuthController(),
);

class AuthController extends AsyncNotifier<User?> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<User?> build() async {
    return _auth.currentUser;
  }

  // LOGIN EMAIL
  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final userCred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = AsyncValue.data(userCred.user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // REGISTER + PATIENT / OWNER
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    String? clinicId,
    required String role, // owner | doctor | staff | patient
  }) async {
    state = const AsyncValue.loading();
    try {
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // save user meta
      await _firestore.collection('users').doc(userCred.user!.uid).set({
        'displayName': displayName,
        'email': email,
        'role': role,
        'clinicId': clinicId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      state = AsyncValue.data(userCred.user);
      print("account success created");
    } catch (e, st) {
      print('ERORR : $e');
      state = AsyncValue.error(e, st);
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
    state = const AsyncValue.data(null);
  }

  Future<void> loginWithGoogle() async {
    state = const AsyncValue.loading();

    try {
      final googleUser =
          await GoogleSignIn.instance.authenticate();

      if (googleUser == null) {
        state = const AsyncValue.data(null);
        return;
      }

      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.idToken,
      );

      final userCred =
          await _auth.signInWithCredential(credential);

      final user = userCred.user;
      if (user == null) {
        state = const AsyncValue.data(null);
        return;
      }

      final userRef = _firestore.collection('users').doc(user.uid);
      final snapshot = await userRef.get();

      if (!snapshot.exists) {
        await userRef.set({
          'displayName': user.displayName,
          'email': user.email,
          'role': 'owner',
          'clinicId': null,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}