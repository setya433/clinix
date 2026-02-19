import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'booking_filter.dart';

class BookingFilterNotifier extends Notifier<BookingFilter> {
  @override
  BookingFilter build() {
    return BookingFilter.upcoming; // default
  }

  void setFilter(BookingFilter filter) {
    state = filter;
  }
}


final bookingFilterProvider =
    NotifierProvider<BookingFilterNotifier, BookingFilter>(
  BookingFilterNotifier.new,
);
