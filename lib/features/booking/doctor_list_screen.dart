import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class DoctorListScreen extends StatelessWidget {
  final String clinicId;
  const DoctorListScreen({super.key, required this.clinicId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Doctor')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('clinics')
            .doc(clinicId)
            .collection('doctors')
            .where('active', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final doctors = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: doctors.length,
            itemBuilder: (_, i) {
              final doc = doctors[i];
              return ListTile(
                title: Text(doc['name']),
                subtitle: Text(doc['service']),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  context.go(
                    '/booking',
                    extra: {
                      'clinicId': clinicId,
                      'doctorId': doc.id,
                      'doctorName': doc['name'],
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
