import 'package:clinix/features/doctor/provider/doctor_booking_detail_provider.dart';
import 'package:clinix/features/doctor/widget/booking_action_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class DoctorBookingDetailScreen extends ConsumerWidget {
  final String bookingId;
 

  const DoctorBookingDetailScreen({
    super.key, 
    required this.bookingId,
  
    });


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(doctorBookingDetailProvider(bookingId));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/doctor-dashboard');
            }
          },
        ),
        title: const Text('Appointment Detail'),
      ),

      body: bookingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (doc) {
          if (!doc.exists) {
            return const Center(child: Text('Booking not found'));
          }

          final d = doc.data()!;
          final startTime = (d['startTime'] as Timestamp).toDate();
          final endTime = (d['endTime'] as Timestamp).toDate();
          final status = d['status'];

          debugPrint('data: $d');

          final patientId = d['patientId'];

          final userAsync = ref.watch(userProvider(patientId));

          final clinicId = d['clinicId'];

          final clinicAsync = ref.watch(clinicProvider(clinicId));



          return clinicAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error loading user: $e')),
          data: (clinicDoc) {
            if (!clinicDoc.exists) {
              return const Center(child: Text('User not found'));
            }

            final userData = clinicDoc.data()!;
            debugPrint("testing user : $userData");
            final patientName = userData['name'] ?? '-';

            final clinicData = clinicDoc.data()!;
            final clinicName = clinicData['name'] ?? '-';

            return Column(
              children: [
                _InfoCard(
                  title: patientName ?? '-',
                  subtitle:
                      '${DateFormat('dd MMM yyyy').format(startTime)} • ${DateFormat('HH:mm').format(startTime)} - ${DateFormat('HH:mm').format(endTime)}',
                  status: status,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoTile(label: 'Clinic', value: clinicName ?? '-'),
                        //_InfoTile(label: 'Patient Note', value: d['note'] ?? '-'),
                      ],
                    ),
                  ),
                ),
                BookingActionBar(
                  status: status,
                  onComplete: () => _updateStatus(context, doc.reference, 'completed'),
                  onNoShow: () => _updateStatus(context, doc.reference, 'no_show'),
                ),
              ],
            );
            },
          );
        },
        ),
      );
      }
    

  Future<void> _updateStatus(
    BuildContext context,
    DocumentReference ref,
    String status,
  ) async {
    await ref.update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking marked as $status')),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;

  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  Color get statusColor {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'no_show':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 12),
          Chip(
            label: Text(status.toUpperCase()),
            backgroundColor: statusColor.withOpacity(0.15),
            labelStyle: TextStyle(color: statusColor),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
