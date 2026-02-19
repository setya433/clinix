import 'package:clinix/features/patient/history/booking_filter.dart';
import 'package:clinix/features/patient/history/booking_filter_provifer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

final patientBookingProvider =
    FutureProvider.autoDispose((ref) async {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) return [];

  final filter = ref.watch(bookingFilterProvider);
  final now = DateTime.now();

  final snap = await FirebaseFirestore.instance
      .collection('bookings')
      .where('patientId', isEqualTo: userId)
      .orderBy('startTime', descending: true)
      .get();

  // AUTO COMPLETE (client-side)
  for (final doc in snap.docs) {
    final d = doc.data();
    final endTime = (d['endTime'] as Timestamp).toDate();
    if (endTime.isBefore(now) && d['status'] != 'completed') {
      await doc.reference.update({'status': 'completed'});
    }
  }

  // FILTERING
  return snap.docs.where((doc) {
    final d = doc.data();
    final status = d['status'] ?? 'upcoming';
    final endTime = (d['endTime'] as Timestamp).toDate();

    switch (filter) {
      case BookingFilter.upcoming:
        return endTime.isAfter(now) && status != 'cancelled';
      case BookingFilter.completed:
        return status == 'completed';
      case BookingFilter.cancelled:
        return status == 'cancelled';
    }
  }).toList();
});



// final patientBookingProvider =
//     FutureProvider.autoDispose<
//         List<QueryDocumentSnapshot<Map<String, dynamic>>>>((ref) async {
//   final userId = FirebaseAuth.instance.currentUser?.uid;
//   if (userId == null) return [];

//   final snap = await FirebaseFirestore.instance
//       .collectionGroup('bookings')
//       .where('patientId', isEqualTo: userId)
//       .orderBy('startTime', descending: true)
//       .get();

//   return snap.docs;
// });









