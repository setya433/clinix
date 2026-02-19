import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final bookedSlotsProvider =
    FutureProvider.family<List<DateTimeRange>, String>(
  (ref, doctorId) async {
    final firestore = FirebaseFirestore.instance;
    final clinicId = await _getClinicId();

    final snap = await firestore
        .collection('clinics')
        .doc(clinicId)
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .get();

    return snap.docs.map((doc) {
      final start =
          (doc['startTime'] as Timestamp).toDate();
      final end =
          (doc['endTime'] as Timestamp).toDate();

      return DateTimeRange(
        start: start,
        end: end,
      );
    }).toList();
  },
);

Future<String> _getClinicId() async {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .get();

  return doc['clinicId'];
}
