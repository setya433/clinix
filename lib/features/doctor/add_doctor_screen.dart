import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'doctor_controller.dart';

class AddDoctorScreen extends ConsumerStatefulWidget {
  final String clinicId;
  const AddDoctorScreen({super.key, required this.clinicId});

  @override
  ConsumerState<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends ConsumerState<AddDoctorScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final specialtyCtrl = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Doctor')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Doctor Name'),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: specialtyCtrl,
              decoration: const InputDecoration(labelText: 'Specialty'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loading ? null : _createDoctor,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Create Doctor'),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _createDoctor() async {
  setState(() => loading = true);

  final callable = FirebaseFunctions.instance.httpsCallable('createDoctor');

  await callable.call({
    'name': nameCtrl.text,
    'email': emailCtrl.text,
    'specialty': specialtyCtrl.text,
    'clinicId': widget.clinicId,
  });

  if (mounted) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doctor created successfully')),
    );
  }
}

}

