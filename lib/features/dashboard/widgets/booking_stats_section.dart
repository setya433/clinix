import 'package:flutter/material.dart';

class BookingStatsSection extends StatelessWidget {
  const BookingStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _StatCard(title: 'Today', value: '12'),
        SizedBox(width: 12),
        _StatCard(title: 'This Week', value: '64'),
        SizedBox(width: 12),
        _StatCard(title: 'Cancelled', value: '3'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4A90E2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
