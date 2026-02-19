import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final doctorControllerProvider =
    AsyncNotifierProvider<DoctorController, void>(
  DoctorController.new,
);

class DoctorController extends AsyncNotifier<void> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  @override
  Future<void> build() async {}

  Future<void> createDoctor({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      // 1️⃣ Ambil owner
      final owner = _auth.currentUser!;
      final ownerDoc =
          await _firestore.collection('users').doc(owner.uid).get();

      final clinicId = ownerDoc['clinicId'];

      // 2️⃣ Create Auth user
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final doctorUid = cred.user!.uid;

      // 3️⃣ Save user role
      await _firestore.collection('users').doc(doctorUid).set({
        'uid': doctorUid,
        'email': email,
        'role': 'doctor',
        'clinicId': clinicId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4️⃣ Save doctor profile
      await _firestore
          .collection('clinics')
          .doc(clinicId)
          .collection('doctors')
          .doc(doctorUid)
          .set({
        'uid': doctorUid,
        'name': name,
        'email': email,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
