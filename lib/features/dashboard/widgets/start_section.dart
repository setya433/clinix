import 'package:clinix/features/dashboard/dashboard_provider.dart';
import 'package:clinix/features/dashboard/helper/shared_helper_dashboard.dart';
import 'package:flutter/material.dart';

class StatsRow extends StatelessWidget {
  final DashboardData data;

  const StatsRow(this.data);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Bookings Today',
            value: data.bookingsToday.toString(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Doctors',
            value: data.totalDoctors.toString(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Patients',
            value: data.totalPatients.toString(),
          ),
        ),
      ],
    );
  }
}


class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
