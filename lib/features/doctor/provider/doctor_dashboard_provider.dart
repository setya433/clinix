import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final doctorTodayScheduleProvider =
    StreamProvider.autoDispose<
        List<QueryDocumentSnapshot<Map<String, dynamic>>>>((ref) {
  debugPrint('🟡 doctorTodayScheduleProvider START');

  final doctorId = FirebaseAuth.instance.currentUser?.uid;
  debugPrint('👨‍⚕️ Doctor ID: $doctorId');

  if (doctorId == null) {
    debugPrint('⚠️ Doctor not logged in → return empty stream');
    return const Stream.empty();
  }

  const clinicId = 'dra7naTz0PpUmEhXFVdY';

  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = startOfDay.add(const Duration(days: 1));

  debugPrint('📅 Today range:');
  debugPrint('   ⏰ Start: $startOfDay');
  debugPrint('   ⏰ End  : $endOfDay');

  final query = FirebaseFirestore.instance
      .collection('clinics')
      .doc(clinicId)
      .collection('bookings')

      .where('doctorId', isEqualTo: doctorId)
      .where(
        'startTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
      )
      .where(
        'startTime',
        isLessThan: Timestamp.fromDate(endOfDay),
      )
      .orderBy('startTime');

  return query.snapshots().map((snap) {
    debugPrint('📡 Firestore snapshot received');
    debugPrint('📊 Total docs: ${snap.docs.length}');

    for (var i = 0; i < snap.docs.length; i++) {
      final d = snap.docs[i].data();
      debugPrint(
        '🧾 [$i] '
        'patient=${d['patientName']} | '
        'start=${d['startTime']} | '
        'status=${d['status']}',
      );
    }

    return snap.docs;
  }).handleError((error, stack) {
    debugPrint('🔥 Firestore Stream ERROR');
    debugPrint('❌ Error: $error');
    debugPrint('📌 StackTrace: $stack');
  });
});

final doctorWeekScheduleProvider =
    StreamProvider.autoDispose<
        List<QueryDocumentSnapshot<Map<String, dynamic>>>>((ref) {

  debugPrint('🟡 doctorWeekScheduleProvider START');

  final doctorId = FirebaseAuth.instance.currentUser?.uid;
  debugPrint('👨‍⚕️ Doctor ID: $doctorId');

  if (doctorId == null) {
    return const Stream.empty();
  }

  const clinicId = 'dra7naTz0PpUmEhXFVdY';
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfRange = startOfDay.add(const Duration(days: 7));

  final query = FirebaseFirestore.instance
      //.collection('bookings');
      .collection('clinics')
      .doc(clinicId)
      .collection('bookings')
      .where('doctorId', isEqualTo: doctorId)
      .where(
        'startTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
      )
      .where(
        'startTime',
        isLessThan: Timestamp.fromDate(endOfRange),
      )
      .orderBy('startTime');

  return query.snapshots().map((snap) {
    debugPrint('📡 Week snapshot: ${snap.docs.length} docs');
    return snap.docs;
  });
});
