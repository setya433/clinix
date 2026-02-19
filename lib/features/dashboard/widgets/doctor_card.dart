import 'package:clinix/features/dashboard/helper/shared_helper_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DoctorList extends StatelessWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> doctors;
  final Animation<double> animation;

  const DoctorList({
    super.key,
    required this.doctors,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    if (doctors.isEmpty) {
      return const Text('No doctors yet');
    }

    return Column(
      children: List.generate(doctors.length, (i) {
        final doc = doctors[i];
        final name = doc.data()['name'] ?? '-';

        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Interval(
              0.1 * i,
              (0.6 + 0.1 * i).clamp(0.0, 1.0),
              curve: Curves.easeOut,
            ),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFF4A7AFF),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
