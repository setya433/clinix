import 'package:clinix/features/dashboard/helper/shared_helper_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class PatientList extends StatelessWidget {
  final List<QueryDocumentSnapshot> patients;

  const PatientList(this.patients);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: patients.map((doc) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Text(
            doc['name'],
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        );
      }).toList(),
    );
  }
}
