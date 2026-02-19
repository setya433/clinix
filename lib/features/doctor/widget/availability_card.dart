import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AvailabilityCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  const AvailabilityCard({super.key, required this.doc});

  static const days = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  @override
  Widget build(BuildContext context) {
    final d = doc.data();

    final day = days[d['day'] - 1];
    final start = '${d['startHour'].toString().padLeft(2, '0')}:${d['startMinute'].toString().padLeft(2, '0')}';
    final end = '${d['endHour'].toString().padLeft(2, '0')}:${d['endMinute'].toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('$start - $end'),
                Text('Slot: ${d['slotMinutes']} min'),
              ],
            ),
          ),
          Switch(
            value: d['isActive'],
            onChanged: (v) {
              doc.reference.update({'isActive': v});
            },
          ),
        ],
      ),
    );
  }
}
