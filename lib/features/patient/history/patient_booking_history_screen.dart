import 'package:clinix/features/patient/history/booking_filter.dart';
import 'package:clinix/features/patient/history/booking_filter_provifer.dart';
import 'package:clinix/features/patient/widgets/booking_history_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod/src/framework.dart';

// STREAM PROVIDER
final patientBookingStreamProvider = StreamProvider.autoDispose
    .family<List<QueryDocumentSnapshot<Map<String, dynamic>>>, BookingFilter>(
  (ref, filter) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    final now = DateTime.now();

    return FirebaseFirestore.instance
        .collectionGroup('bookings')
        .where('patientId', isEqualTo: user.uid)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.where((doc) {
            final d = doc.data();
            final status = d['status'] ?? 'upcoming';
            final endTime = (d['endTime'] as Timestamp).toDate();

            switch (filter) {
              case BookingFilter.upcoming:
                return endTime.isAfter(now) && status != 'cancelled';
              case BookingFilter.completed:
                return status == 'completed';
              case BookingFilter.cancelled:
                return status == 'cancelled';
            }
          }).toList();
        });
  },
);


final patientBookingProvider =
    FutureProvider.autoDispose((ref) async {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) return [];

  final snap = await FirebaseFirestore.instance
      .collection('bookings')
      .where('patientId', isEqualTo: userId)
      .orderBy('startTime', descending: true)
      .get();

  final now = DateTime.now();

  for (final doc in snap.docs) {
    final d = doc.data();
    final endTime = (d['endTime'] as Timestamp).toDate();
    final status = d['status'];

    // ✅ AUTO COMPLETE
    if (endTime.isBefore(now) && status != 'completed') {
      await doc.reference.update({
        'status': 'completed',
      });
    }
  }

  return snap.docs;
});


class PatientBookingHistoryScreen extends ConsumerWidget {
  const PatientBookingHistoryScreen({super.key});

  @override
Widget build(BuildContext context, WidgetRef ref) {
  final filter = ref.watch(bookingFilterProvider);
  final bookingsAsync =
      ref.watch(patientBookingStreamProvider(filter));

  return Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    appBar: AppBar(title: const Text('My Appointments')),
    body: Column(
      children: [
        _buildFilterBar(ref), // 🔥 SEKARANG MUNCUL
        Expanded(
          child: bookingsAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (data) {
              if (data.isEmpty) {
                return const Center(
                  child: Text('No booking history'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(
                      patientBookingStreamProvider(filter));
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: data.length,
                  itemBuilder: (_, i) {
                    final doc = data[i];
                    final d = doc.data();

                    final startTime =
                        (d['startTime'] as Timestamp).toDate();

                    final canCancel =
                        d['status'] == 'upcoming' &&
                        startTime
                                .difference(DateTime.now())
                                .inMinutes >=
                            60;

                    return BookingHistoryCard(
                      doctorName: d['doctorName'] ?? '-',
                      clinicName: d['clinicName'] ?? '-',
                      startTime: startTime,
                      status: d['status'],
                      canCancel: canCancel,
                      onCancel: () => _confirmCancel(
                        context,
                        doc.reference,
                        d['doctorName'] ?? '-',
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}


  Future<void> _confirmCancel(
    BuildContext context,
    DocumentReference docRef,
    String doctorName,
  ) async {
    final result = await showCancelBookingDialog(context, doctorName);

    if (result == true) {
      await docRef.update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled')),
      );
    }
  }

  Widget _buildFilterBar(WidgetRef ref) {
  final filter = ref.watch(bookingFilterProvider);

  Widget chip(String label, BookingFilter value) {
    final selected = filter == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        ref.read(bookingFilterProvider.notifier).state = value;
      },
      selectedColor: const Color(0xFF4A7AFF),
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Wrap(
      spacing: 3,
      children: [
        chip('Upcoming', BookingFilter.upcoming),
        chip('Completed', BookingFilter.completed),
        chip('Cancelled', BookingFilter.cancelled),
      ],
    ),
  );
}


  Future<bool?> showCancelBookingDialog(BuildContext context, String doctorName) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 12,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning_amber_rounded, size: 48, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  'Cancel Appointment?',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'Are you sure you want to cancel your appointment with $doctorName?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
