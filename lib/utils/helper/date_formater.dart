import 'package:intl/intl.dart';

class DateFormater {
  // for showing a month with year like January 2025
  static String formatMemberSince(String isoDate) {
    final DateTime dateTime = DateTime.parse(isoDate).toLocal();
    return DateFormat('MMMM yyyy').format(dateTime);
  }

  static String timeAgo(String isoDate) {
    final DateTime dateTime = DateTime.parse(isoDate).toLocal();
    final Duration difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} seconds ago';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    }
    if (difference.inDays == 1) {
      return 'Yesterday';
    }
    if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    }
    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    }

    final years = (difference.inDays / 365).floor();
    return '$years year${years > 1 ? 's' : ''} ago';
  }
}
