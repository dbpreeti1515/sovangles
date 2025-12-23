import 'package:intl/intl.dart';

class DateFormater {
  // for showing a month with year like January 2025
  static String formatMemberSince(String isoDate) {
    final DateTime dateTime = DateTime.parse(isoDate).toLocal();
    return DateFormat('dd MMMM yyyy').format(dateTime);
  }
}
