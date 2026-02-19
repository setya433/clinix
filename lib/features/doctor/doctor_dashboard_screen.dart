import 'package:clinix/features/doctor/provider/doctor_booking_detail_provider.dart';
import 'package:clinix/features/doctor/provider/doctor_dashboard_provider.dart';
import 'package:clinix/features/doctor/widget/today_schedule_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';


class DoctorDashboardScreen extends ConsumerWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('🟢 DoctorDashboardScreen BUILD');

    final scheduleAsync = ref.watch(doctorWeekScheduleProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
      ),
      body: scheduleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) {
          debugPrint('❌ Error: $e');
          return Center(child: Text('Error: $e'));
        },
        data: (data) {
          if (data.isEmpty) {
            return const Center(
              child: Text('No appointments today'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final doc = data[i];
              final d = doc.data();

              final patientId = d['patientId'];

              if (patientId == null) {
                return const SizedBox();
              }

              final userAsync = ref.watch(userProvider(patientId));

              return userAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Error loading user'),
                ),
                data: (userDoc) {
                  if (!userDoc.exists) {
                    return const SizedBox();
                  }

                  final userData = userDoc.data()!;
                  final patientName = userData['name'] ?? '-';

                  return TodayScheduleCard(
                    patientName: patientName, // ✅ FIXED
                    startTime:
                        (d['startTime'] as Timestamp).toDate(),
                    status: d['status'] ?? '',
                    onTap: () {
                      context.go('/doctor-booking/${doc.id}');
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
