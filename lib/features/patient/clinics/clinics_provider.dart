import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final clinicsProvider = FutureProvider((ref) async {
  final snapshot =
      await FirebaseFirestore.instance.collection('clinics').get();

  return snapshot.docs;
});
