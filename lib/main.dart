import 'package:clinix/core/notification/notification_service.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import './core/router/app_router.dart';
import 'firebase_options.dart'; // generate via flutterfire CLI
import 'package:timezone/data/latest.dart' as tz;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  tz.initializeTimeZones(); // 🔥 WAJIB

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

   FirebaseFunctions.instance.useFunctionsEmulator(
    'localhost',
    5001,
  );

  await GoogleSignIn.instance.initialize();
  runApp(const ProviderScope(child: ClinixApp()));
}

class ClinixApp extends ConsumerWidget {
  const ClinixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider); // GoRouter instance
    return MaterialApp.router(
      routerConfig: router,
      title: 'Clinix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
    );
  }
}
