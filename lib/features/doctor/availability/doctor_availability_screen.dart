import 'package:clinix/features/doctor/availability/add_availability_screen.dart';
import 'package:clinix/features/doctor/provider/doctor_availability_provider.dart';
import 'package:clinix/features/doctor/widget/availability_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class DoctorAvailabilityScreen extends ConsumerWidget {
  final String clinicId;
  final String doctorId;

  const DoctorAvailabilityScreen({
    super.key,
    required this.clinicId,
    required this.doctorId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availabilityAsync = ref.watch(
      doctorAvailabilityProvider((clinicId: clinicId, doctorId: doctorId)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Practice Schedule')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(context),
        child: const Icon(Icons.add),
      ),
      body: availabilityAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (data) {
          if (data.isEmpty) {
            return const Center(child: Text('No availability set'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: data.length,
            itemBuilder: (_, i) {
              return AvailabilityCard(
                doc: data[i],
              );
            },
          );
        },
      ),
    );
  }

  void _openAdd(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddAvailabilityScreen(
          clinicId: clinicId,
          doctorId: doctorId,
        ),
      ),
    );
  }
}
