import 'package:clinix/core/auth/auth_controller.dart';
import 'package:clinix/features/dashboard/helper/shared_helper_dashboard.dart';
import 'package:clinix/features/dashboard/widgets/doctor_card.dart';
import 'package:clinix/features/dashboard/widgets/patien_card.dart';
import 'package:clinix/features/dashboard/widgets/start_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dashboard_provider.dart';
import 'package:go_router/go_router.dart';


class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
  with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(dashboardProvider);
    final appUserAsync = ref.watch(currentAppUserProvider);



    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children:  [
            //  SectionTitle('Doctors'),
            appUserAsync.when(
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
                data: (appUser) {
                  return TextButton(
                    onPressed: () {
                      if (appUser?.clinicId != null) {
                        context.push('/add-doctor/${appUser!.clinicId}');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Clinic not found')),
                        );
                      }
                    },
                    child: const Text('Add Doctor'),
                  );
                },
              ),

            Text(
            'Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextButton(
            onPressed: () async {
              try {
                await ref.read(authControllerProvider.notifier).logout();
                // Optional: redirect to login page
                if (mounted) context.go('/login');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Logout failed: $e')),
                );
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.redAccent)
            ),
          )

          ]
          
        ),
      ),
      body: dashboard.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e'),
        ),
        data: (data) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatsRow(data),
              const SizedBox(height: 32),
              SectionTitle('Doctors'),
              const SizedBox(height: 12),
              DoctorList(
                doctors: data.doctors,
                animation: _controller,
              ),
              const SizedBox(height: 32),
              SectionTitle('Patients'),
              const SizedBox(height: 12),
              PatientList(
                patients: data.patients,
                animation: _controller,
              )
            ],
          ),
        ),
      ),
    );
  }
}

