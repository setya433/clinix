import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final doctorDetailProvider =
    FutureProvider.family<DoctorDetailData, DoctorParams>((ref, params) async {
  debugPrint('🔥 Fetch doctor detail: ${params.clinicId} / ${params.doctorId}');

  final doctorRef = FirebaseFirestore.instance
      .collection('clinics')
      .doc(params.clinicId)
      .collection('doctors')
      .doc(params.doctorId);

  final doctorDoc = await doctorRef.get();

  if (!doctorDoc.exists || doctorDoc.data() == null) {
    throw Exception('Doctor not found');
  }

  final scheduleSnap = await doctorRef
      .collection('schedules')
      .get();

  return DoctorDetailData(
    doctor: doctorDoc.data()!,
    schedules: scheduleSnap.docs.map((e) => e.data()).toList(),
  );
});


@immutable
class DoctorParams {
  final String clinicId;
  final String doctorId;

  const DoctorParams(this.clinicId, this.doctorId);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DoctorParams &&
            other.clinicId == clinicId &&
            other.doctorId == doctorId;
  }

  @override
  int get hashCode => Object.hash(clinicId, doctorId);
}

class DoctorDetailData {
  final Map<String, dynamic> doctor;
  final List<Map<String, dynamic>> schedules;

  DoctorDetailData({
    required this.doctor,
    required this.schedules,
  });
}
