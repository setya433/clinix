import 'dart:async';

import 'package:clinix/features/booking/booking_screen.dart';
import 'package:clinix/features/dashboard/dashboard_provider.dart';
import 'package:clinix/features/doctor/add_doctor_screen.dart';
import 'package:clinix/features/doctor/doctor_booking/doctor_booking_detail_screen.dart';
import 'package:clinix/features/doctor/doctor_dashboard_screen.dart';
import 'package:clinix/features/doctor/doctor_detail_screen.dart';
import 'package:clinix/features/patient/clinics/clinic_detail_screen.dart';
import 'package:clinix/features/patient/clinics/clinics_screen.dart';
import 'package:clinix/features/patient/history/patient_booking_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_controller.dart';
import '../../features/auth/login_screen.dart';
import '../../features/clinic/clinic_onboarding_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';



class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<User?> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
final routerProvider = Provider<GoRouter>((ref) {
  final authController = ref.watch(authControllerProvider.notifier);
  final  _firestore = FirebaseFirestore.instance;


  return GoRouter(
    initialLocation: '/login',

    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),

    redirect: (context, state) async {
      final user = FirebaseAuth.instance.currentUser;
      final location = state.matchedLocation;

      // 1️⃣ Belum login
      if (user == null) {
        return location == '/login' ? null : '/dashboard';
      }

      // 2️⃣ Sudah login tapi ke login
      if (location == '/login') {
        return '/login';
      }

      // 3️⃣ Ambil role
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final data = doc.data();
      if (data == null) return '/login';

      final role = data['role'] ?? 'patient';
      final clinicId = data['clinicId'];

      // 4️⃣ Owner belum punya clinic
      if (role == 'owner' && clinicId == null) {
        return location == '/clinic-onboarding'
            ? null
            : '/clinic-onboarding';
      }

      // 5️⃣ Guard add-doctor
      if (location == '/add-doctor' && role != 'owner') {
        return '/dashboard';
      }

      return null;
    },


    

    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) {
          // Refresh provider setiap kali dashboard dibuka
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.refresh(dashboardProvider); // Riverpod 3 syntax
          });

          return const DashboardScreen();
        },
      ),
      GoRoute(
        path: '/clinic-onboarding',
        builder: (_, __) => const ClinicOnboardingScreen(),
      ),
      GoRoute(
        path: '/clinics',
        builder: (_, __) => const ClinicsScreen(),
      ),
      // GoRoute(
      //   path: '/add-doctor',
      //   builder: (_, __) => const AddDoctorScreen(),
      // ),
      GoRoute(
        path: '/add-doctor/:clinicId',
        builder: (context, state) {
          final clinicId = state.pathParameters['clinicId']!;
          return AddDoctorScreen(clinicId: clinicId);
        },
      ),



      // GoRoute(
      //   path: '/booking',
      //   builder: (_, state) {
      //     final extra = state.extra;

      //     if (extra == null || extra is! Map<String, dynamic>) {
      //       return const Scaffold(
      //         body: Center(
      //           child: Text('Invalid booking data'),
      //         ),
      //       );
      //     }

      //     return BookingScreen(
      //       clinicId: extra['clinicId'],
      //       doctorId: extra['doctorId'],
      //       doctorName: extra['doctorName'],
      //     );
      //   },
      // ),
      GoRoute(
        path: '/clinics/:id',
        builder: (context, state) {
          final clinicId = state.pathParameters['id']!;
          return ClinicDetailScreen(clinicId: clinicId);
        },
      ),
      GoRoute(
        path: '/doctor',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;

          return DoctorDetailScreen(
            clinicId: extra['clinicId'],
            doctorId: extra['doctorId'],
            doctorName: extra['doctorName'],
          );
        },
      ),

      GoRoute(
        path: '/booking',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          

          return BookingScreen(
            clinicId: extra['clinicId'],
            doctorId: extra['doctorId'],
            doctorName: extra['doctorName'],
          );
        },
      ),
      GoRoute(
        path: '/doctor-dashboard',
        builder: (_, __) => const DoctorDashboardScreen(),
      ),

      GoRoute(
        path: '/patient-bookings',
        builder: (_, __) => const PatientBookingHistoryScreen(),
      ),

      GoRoute(
        path: '/doctor-booking/:bookingId',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return DoctorBookingDetailScreen(bookingId: bookingId);
        },
      ),


          ],
        );
      });



