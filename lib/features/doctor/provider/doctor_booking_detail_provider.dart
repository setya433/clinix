import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';



final authProvider = Provider<String?>((ref) {
  return FirebaseAuth.instance.currentUser?.uid;
});

final doctorProvider = StreamProvider.autoDispose((ref) {
  final uid = ref.watch(authProvider);

  if (uid == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots();
});



final doctorBookingDetailProvider =
    StreamProvider.autoDispose.family<
        DocumentSnapshot<Map<String, dynamic>>,
        String>((ref, bookingId) {

  final doctorAsync = ref.watch(doctorProvider);

  return doctorAsync.when(
    data: (doctorDoc) {
      final clinicId = doctorDoc.data()?['clinicId'];

      if (clinicId == null) {
        return const Stream.empty();
      }

      return FirebaseFirestore.instance
          .collection('clinics')
          .doc(clinicId)
          .collection('bookings')
          .doc(bookingId)
          .snapshots();
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});


final userProvider = StreamProvider.autoDispose
    .family<DocumentSnapshot<Map<String, dynamic>>, String>((ref, uid) {
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots();
});


final clinicProvider = StreamProvider.autoDispose
    .family<DocumentSnapshot<Map<String, dynamic>>, String>((ref, uid) {
  return FirebaseFirestore.instance
      .collection('clinics')
      .doc(uid)
      .snapshots();
});

