import 'package:clinix/core/notification/notification_service.dart';
import 'package:clinix/features/booking/booking_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';


class BookingScreen extends StatefulWidget {
  final String clinicId;
  final String doctorId;
  final String doctorName;
  

  const BookingScreen({
    super.key,
    required this.clinicId,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.doctorName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: Column(
          children: [
            _DaySelector(
              selectedDay: selectedDay,
              onChanged: (day) {
                setState(() => selectedDay = day);
              },
            ),
            Expanded(child: _SlotGrid()),
          ],
        ),
      ),
    );
  }

  Widget _SlotGrid() {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance
          .collection('clinics')
          .doc(widget.clinicId)
          .collection('bookings')
          .where(
            'startTime',
            isGreaterThanOrEqualTo: DateTime(
              selectedDay.year,
              selectedDay.month,
              selectedDay.day,
            ),
          )
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final bookedSlots = snapshot.data!.docs.map((doc) {
          return DateTimeRange(
            start: (doc['startTime'] as Timestamp).toDate(),
            end: (doc['endTime'] as Timestamp).toDate(),
          );
        }).toList();

        final slots = generateSlots(
          day: selectedDay,
          slotMinutes: 30,
          bufferMinutes: 10,
          bookedSlots: bookedSlots,
          startHour: const TimeOfDay(hour: 9, minute: 0),
          endHour: const TimeOfDay(hour: 17, minute: 0),
        );

        if (slots.isEmpty) {
          return const Center(
            child: Text(
              'No available slots',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.6,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: slots.length,
          itemBuilder: (_, i) {
            final slot = slots[i];

            return _TimeSlotCard(
              time:
                  '${slot.start.hour}:${slot.start.minute.toString().padLeft(2, '0')}',
              // onTap: () => _book(slot),
              onTap: () => _showConfirmDialog(slot),
            );
          },
        );
      },
    );
  }

  void _showConfirmDialog(DateTimeRange slot) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const Text(
              'Confirm Booking',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            _InfoRow(
              icon: Icons.local_hospital_outlined,
              label: 'Doctor',
              value: widget.doctorName,
            ),

            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Date',
              value:
                  '${slot.start.day}/${slot.start.month}/${slot.start.year}',
            ),

            _InfoRow(
              icon: Icons.schedule_outlined,
              label: 'Time',
              value:
                  '${slot.start.hour}:${slot.start.minute.toString().padLeft(2, '0')}',
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _book(slot);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A7AFF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}


  // Future<void> _book(DateTimeRange slot) async {
  //   await FirebaseFirestore.instance
  //       .collection('clinics')
  //       .doc(widget.clinicId)
  //       .collection('bookings')
  //       .add({
  //     'doctorId': widget.doctorId,
  //     'doctorName': widget.doctorName,
  //     'startTime': slot.start,
  //     'endTime': slot.end,
  //     'createdAt': FieldValue.serverTimestamp(),
  //   });

  //   // if (mounted) Navigator.pop(context);

  //   if (mounted) {
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(
  //         builder: (_) => BookingSuccessScreen(
  //           doctorName: widget.doctorName,
  //           date: slot.start,
  //         ),
  //       ),
  //     );
  //   }

  // }
  Future<void> _book(DateTimeRange slot) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  await FirebaseFirestore.instance
    .collection('clinics')
    .doc(widget.clinicId)
    .collection('bookings')
    .add({
  'patientId': FirebaseAuth.instance.currentUser!.uid,
  'doctorId': widget.doctorId,
  'doctorName': widget.doctorName,
  'clinicId': widget.clinicId,
  //'clinicName': widget.,
  'startTime': slot.start,
  'endTime': slot.end,
  'status': 'upcoming', // ✅ PENTING
  'createdAt': FieldValue.serverTimestamp(),
});

final startTime = slot.start;

  // 🔔 REMINDER 1 JAM SEBELUM
  await NotificationService.schedule(
    id: startTime.millisecondsSinceEpoch ~/ 1000,
    title: 'Appointment Reminder',
    body: 'You have an appointment with ${widget.doctorName}',
    dateTime: startTime.subtract(const Duration(hours: 1)),
  );



    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(
            doctorName: widget.doctorName,
            date: slot.start,
          ),
        ),
      );
    }

  // if (!mounted) return;

  // Navigator.pop(context);
}

}


class _DaySelector extends StatelessWidget {
  final DateTime selectedDay;
  final ValueChanged<DateTime> onChanged;

  const _DaySelector({
    required this.selectedDay,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) {
      final d = DateTime.now().add(Duration(days: i));
      return d;
    });

    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        itemBuilder: (_, i) {
          final day = days[i];
          final selected = _isSameDay(day, selectedDay);

          return GestureDetector(
            onTap: () => onChanged(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 64,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF4A7AFF) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                        [day.weekday - 1],
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    day.day.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}


class _TimeSlotCard extends StatelessWidget {
  final String time;
  final VoidCallback onTap;

  const _TimeSlotCard({
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF4A7AFF), width: 1.2),
        ),
        child: Text(
          time,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A7AFF),
          ),
        ),
      ),
    );
  }
}


class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
