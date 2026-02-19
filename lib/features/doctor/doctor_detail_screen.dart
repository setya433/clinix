import 'package:clinix/features/doctor/widget/schedule_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'doctor_detail_provider.dart';
import 'package:go_router/go_router.dart';

class DoctorDetailScreen extends ConsumerWidget {
  final String clinicId;
  final String doctorId;
  final String doctorName;

  const DoctorDetailScreen({
    super.key,
    required this.clinicId,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('🟢 DoctorDetailScreen BUILD');
    debugPrint('➡️ clinicId  : $clinicId');
    debugPrint('➡️ doctorId  : $doctorId');
    debugPrint('➡️ doctorName: $doctorName');

    final doctor = ref.watch(
      doctorDetailProvider(DoctorParams(clinicId, doctorId)),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () {
            debugPrint('⬅️ Back button pressed');

            if (context.canPop()) {
              debugPrint('✅ canPop = true → pop');
              context.pop();
            } else {
              debugPrint('⚠️ canPop = false → go /clinics');
              context.go('/clinics');
            }
          },
        ),
        title: const Text(
          'Doctor Detail',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: doctor.when(
        loading: () {
          debugPrint('⏳ DoctorDetailProvider loading...');
          return const Center(child: CircularProgressIndicator());
        },
        error: (e, _) {
          debugPrint('❌ DoctorDetailProvider ERROR: $e');
          return Center(child: Text('Error: $e'));
        },
        data: (data) {
          debugPrint('✅ DoctorDetailProvider DATA loaded');
          debugPrint('📦 doctor data   : ${data.doctor}');
          debugPrint('📅 schedules len : ${data.schedules.length}');

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // =====================
              // DOCTOR CARD
              // =====================
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 32,
                      backgroundColor: Color(0xFF4A7AFF),
                      child: Icon(Icons.person, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctorName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data.doctor['specialty'] ?? 'General Doctor',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // =====================
              // SCHEDULE
              // =====================
              const Text(
                'Practice Schedule',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: data.schedules.map((s) {
                  debugPrint('🗓️ Schedule item → $s');
                  return ScheduleChip(
                    day: s['day'],
                    time: s['time'],
                  );
                }).toList(),
              ),

              const SizedBox(height: 40),

              // =====================
              // CTA BUTTON
              // =====================
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A7AFF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  debugPrint('📌 Book Appointment pressed');
                  debugPrint('➡️ Navigate to /booking');
                  debugPrint('➡️ clinicId  : $clinicId');
                  debugPrint('➡️ doctorId  : $doctorId');
                  debugPrint('➡️ doctorName: $doctorName');

                  context.push(
                    '/booking',
                    extra: {
                      'clinicId': clinicId,
                      'doctorId': doctorId,
                      'doctorName': doctorName,
                    },
                  );
                },
                child: const Text(
                  'Book Appointment',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
