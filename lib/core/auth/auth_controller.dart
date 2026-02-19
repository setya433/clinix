import 'package:clinix/core/auth/models/app_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, User?>(
  () => AuthController(),
);

final currentAppUserProvider = FutureProvider<AppUser?>((ref) async {
  final controller = ref.read(authControllerProvider.notifier);
  return controller.getCurrentUser();
});



class AuthController extends AsyncNotifier<User?> {
  final _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  

  @override
  Future<User?> build() async {
    return _auth.currentUser;
  }


  Future<AppUser?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    return AppUser.fromMap(doc.data()!);
  }
  

  // EMAIL LOGIN
//   Future<void> login(String email, String password) async {
//   state = const AsyncLoading();
//   try {
//     final cred = await _auth.signInWithEmailAndPassword(
//       email: email,
//       password: password,
//     );

//     final user = cred.user;
    

//     state = AsyncData(user);
//   } catch (e, st) {
//     state = AsyncError(e, st);
//   }
// }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();

    try {
      final userCred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      state = AsyncValue.data(userCred.user);
    } on FirebaseAuthException catch (e, st) {
      state = AsyncValue.error(e.message ?? 'Login failed', st);
      rethrow; // 🔥 PENTING
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }


  // GOOGLE LOGIN (API BARU)
  Future<void> loginWithGoogle() async {
    
    state = const AsyncLoading();

    try {
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw Exception('Google Sign-In not supported');
      }

      final googleUser =
          await GoogleSignIn.instance.authenticate();

      if (googleUser == null) {
        state = const AsyncData(null);
        return;
      }

      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.idToken,
        idToken: googleAuth.idToken,
      );

      final userCred =
          await _auth.signInWithCredential(credential);

      // if (userCred != null) {
      //   await _createUserIfNotExists(userCred as User);
      // }
      

      state = AsyncData(userCred.user);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    state = const AsyncData(null);
  }

  Future<void> register(String email, String password,  String name
) async {
  state = const AsyncLoading();
  try {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _firestore.collection('users').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'email': email,
      'name' : name,
      'role': 'patient',
      'clinicId': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _auth.signOut();


    state = AsyncData(cred.user);
  } catch (e, st) {
    state = AsyncError(e, st);
  }
}

//   Future<void> register(
//   String name,
//   String email,
//   String password,
// ) async {
//   state = const AsyncLoading();

//   try {
//     final cred = await _auth.createUserWithEmailAndPassword(
//       email: email,
//       password: password,
//     );

//     final uid = cred.user!.uid;

//     await _firestore.collection('users').doc(uid).set({
//       'uid': uid,
//       'name': name, 
//       'email': email,
//       'role': 'patient',
//       'clinicId': null,
//       'createdAt': FieldValue.serverTimestamp(),
//     });

//     await _auth.signOut();

//     state = AsyncData(cred.user);
//   } catch (e, st) {
//     state = AsyncError(e, st);
//   }
// }




  Future<String> getRedirectRoute() async {
    final user = _auth.currentUser;
    if (user == null) return '/login';

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data()!;
    final role = data['role'] as String? ?? 'patient';
    final currentRole = role;

    final clinicId = data['clinicId'];
    if (role == 'owner' && (clinicId == null || clinicId.isEmpty)) {
      return '/clinic-onboarding';
    }
    if (role == 'owner' || role == 'staff') {
      return '/dashboard';
    }
    if (role == "doctor"){
      return '/doctor-dashboard';
    }

    return '/clinics';
  }


  Future<void> createClinic({required String name}) async {
  final user = _auth.currentUser;
  if (user == null) return;

  final clinicRef = await _firestore.collection('clinics').add({
    'name': name,
    'ownerId': user.uid,
    'createdAt': FieldValue.serverTimestamp(),
    'plan': 'free',
    'subscriptionStatus': 'active',
  });

  await _firestore.collection('users').doc(user.uid).update({
    'clinicId': clinicRef.id,
  });
}


}
