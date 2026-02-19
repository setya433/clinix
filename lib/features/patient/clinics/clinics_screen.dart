import 'package:clinix/core/auth/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'clinics_provider.dart';
import 'clinic_card.dart';
import 'package:go_router/go_router.dart';

class ClinicsScreen extends ConsumerStatefulWidget {
  const ClinicsScreen({super.key});

   @override
  ConsumerState<ClinicsScreen> createState() => _ClinicsScreenState();
}

  class _ClinicsScreenState extends ConsumerState<ClinicsScreen>
  with SingleTickerProviderStateMixin {

  @override
  Widget build(BuildContext context) {
    final clinics = ref.watch(clinicsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Choose Clinic'),
        actions: [
          IconButton(
            tooltip: 'My Appointments',
            icon: const Icon(Icons.event_note, color: Colors.blue),
            onPressed: () {
              context.push('/patient-bookings');
            },
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref.read(authControllerProvider.notifier).logout();
                if (mounted) context.go('/login');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Logout failed: $e')),
                );
              }
            },
            child: const Text(
              'Logout',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),

      body: clinics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (docs) {
          if (docs.isEmpty) {
            return const _EmptyClinicState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, i) {
              final data = docs[i].data();
              return ClinicCard(
                name: data['name'],
                address: data['address'] ?? 'No address',
                onTap: () {
                  context.push('/clinics/${docs[i].id}');
                },
              );
            },
          );
          
        },
      ),
      
    );
  }
}

class _EmptyClinicState extends StatelessWidget {
  const _EmptyClinicState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.local_hospital_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No clinics available yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8),
          Text(
            'Please check back later',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
