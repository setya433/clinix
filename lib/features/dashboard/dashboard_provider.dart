// lib/features/dashboard/dashboard_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Data model untuk Dashboard
class DashboardData {
  final int totalDoctors;
  final int totalPatients;
  final int bookingsToday;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> doctors;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> patients;

  DashboardData({
    required this.totalDoctors,
    required this.totalPatients,
    required this.bookingsToday,
    required this.doctors,
    required this.patients,
  });
}

/// Provider untuk dashboard
final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('User not logged in');
  }

  final uid = user.uid;
  final firestore = FirebaseFirestore.instance;

  // Ambil clinicId user
  final userDoc = await firestore.collection('users').doc(uid).get();
  final userData = userDoc.data();

  if (userData == null || userData['clinicId'] == null) {
    throw Exception('Clinic ID not found for user');
  }

  final clinicId = userData['clinicId'] as String;

  // Ambil list dokter
  final doctorsSnap = await firestore
      .collection('clinics')
      .doc(clinicId)
      .collection('doctors')
      .get();

  final doctors = doctorsSnap.docs
      .map((doc) => doc)
      .toList();

  // Ambil list pasien
  final patientsSnap = await firestore
      .collection('clinics')
      .doc(clinicId)
      .collection('patients')
      .get();

  final patients = patientsSnap.docs
      .map((doc) => doc)
      .toList();

  // Ambil booking hari ini
  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day);

  final bookingsSnap = await firestore
      .collection('clinics')
      .doc(clinicId)
      .collection('appointments')
      .where('date', isGreaterThanOrEqualTo: startOfDay)
      .get();

  return DashboardData(
    totalDoctors: doctors.length,
    totalPatients: patients.length,
    bookingsToday: bookingsSnap.docs.length,
    doctors: doctors,
    patients: patients,
  );
});
