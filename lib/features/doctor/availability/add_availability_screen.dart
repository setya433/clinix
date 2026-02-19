import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddAvailabilityScreen extends StatefulWidget {
  final String clinicId;
  final String doctorId;

  const AddAvailabilityScreen({
    super.key,
    required this.clinicId,
    required this.doctorId,
  });

  @override
  State<AddAvailabilityScreen> createState() => _AddAvailabilityScreenState();
}

class _AddAvailabilityScreenState extends State<AddAvailabilityScreen> {
  int day = 1;
  TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay end = const TimeOfDay(hour: 17, minute: 0);
  int slotMinutes = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Availability')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: day,
              items: List.generate(
                7,
                (i) => DropdownMenuItem(
                  value: i + 1,
                  child: Text(['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][i]),
                ),
              ),
              onChanged: (v) => setState(() => day = v!),
              decoration: const InputDecoration(labelText: 'Day'),
            ),
            const SizedBox(height: 12),
            _timePicker('Start Time', start, (v) => setState(() => start = v)),
            _timePicker('End Time', end, (v) => setState(() => end = v)),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: '30',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Slot Minutes'),
              onChanged: (v) => slotMinutes = int.tryParse(v) ?? 30,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timePicker(
    String label,
    TimeOfDay value,
    ValueChanged<TimeOfDay> onPick,
  ) {
    return ListTile(
      title: Text(label),
      trailing: Text(value.format(context)),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: value,
        );
        if (picked != null) onPick(picked);
      },
    );
  }

  Future<void> _save() async {
    await FirebaseFirestore.instance
        .collection('clinics')
        .doc(widget.clinicId)
        .collection('doctors')
        .doc(widget.doctorId)
        .collection('availability')
        .add({
      'day': day,
      'startHour': start.hour,
      'startMinute': start.minute,
      'endHour': end.hour,
      'endMinute': end.minute,
      'slotMinutes': slotMinutes,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (mounted) Navigator.pop(context);
  }
}
