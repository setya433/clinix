import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final doctorAvailabilityProvider = StreamProvider.autoDispose
    .family<List<QueryDocumentSnapshot<Map<String, dynamic>>>, ({String clinicId, String doctorId})>(
  (ref, params) {
    return FirebaseFirestore.instance
        .collection('clinics')
        .doc(params.clinicId)
        .collection('doctors')
        .doc(params.doctorId)
        .collection('availability')
        .orderBy('day')
        .snapshots()
        .map((snap) => snap.docs);
  },
);
