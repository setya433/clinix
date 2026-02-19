import 'package:flutter/material.dart';

class ScheduleChip extends StatelessWidget {
  final String day;
  final String time;

  const ScheduleChip({
    super.key,
    required this.day,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$day • $time',
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: Color(0xFF4A7AFF),
        ),
      ),
    );
  }
}
