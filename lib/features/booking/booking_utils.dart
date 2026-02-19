import 'package:flutter/material.dart';

List<DateTimeRange> generateSlots({
  required DateTime day,
  required int slotMinutes,
  required int bufferMinutes,
  required List<DateTimeRange> bookedSlots,
  required TimeOfDay startHour,
  required TimeOfDay endHour,
}) {
  final List<DateTimeRange> slots = [];

  DateTime cursor = DateTime(
    day.year,
    day.month,
    day.day,
    startHour.hour,
    startHour.minute,
  );

  final endTime = DateTime(
    day.year,
    day.month,
    day.day,
    endHour.hour,
    endHour.minute,
  );

  while (cursor.add(Duration(minutes: slotMinutes)).isBefore(endTime)) {
    final slotStart = cursor;
    final slotEnd = cursor.add(Duration(minutes: slotMinutes));

    final hasConflict = bookedSlots.any((booked) {
      final bufferedBookedEnd =
          booked.end.add(Duration(minutes: bufferMinutes));

      return slotStart.isBefore(bufferedBookedEnd) &&
          slotEnd.isAfter(booked.start);
    });

    if (!hasConflict) {
      slots.add(
        DateTimeRange(
          start: slotStart,
          end: slotEnd,
        ),
      );
    }

    cursor = slotEnd.add(Duration(minutes: bufferMinutes));
  }

  return slots;
}
