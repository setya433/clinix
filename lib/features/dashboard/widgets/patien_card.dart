import 'package:clinix/features/dashboard/helper/shared_helper_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PatientList extends StatelessWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> patients;
  final Animation<double> animation;

  const PatientList({
    super.key,
    required this.patients,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    if (patients.isEmpty) {
      return const Text('No patients yet');
    }

    return Column(
      children: List.generate(patients.length, (i) {
        final doc = patients[i];
        final name = doc.data()['name'] ?? '-';

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Interval(
                0.1 * i,
                0.6 + 0.1 * i,
                curve: Curves.easeOut,
              ),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(),
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        );
      }),
    );
  }
}
