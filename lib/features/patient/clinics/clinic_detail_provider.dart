import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final clinicDetailProvider =
    FutureProvider.family<ClinicDetailData, String>((ref, clinicId) async {
  final clinicDoc = await FirebaseFirestore.instance
      .collection('clinics')
      .doc(clinicId)
      .get();

  final doctorsSnap = await FirebaseFirestore.instance
      .collection('clinics')
      .doc(clinicId)
      .collection('doctors')
      .get();

  return ClinicDetailData(
    clinic: clinicDoc.data()!,
    doctors: doctorsSnap.docs,
  );
});

class ClinicDetailData {
  final Map<String, dynamic> clinic;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> doctors;

  ClinicDetailData({
    required this.clinic,
    required this.doctors,
  });
}
