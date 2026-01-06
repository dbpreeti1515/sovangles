import 'package:intl/intl.dart';

class DateFormater {
  // for showing a month with year like January 2025
  static String formatMemberSince(String isoDate) {
    final DateTime dateTime = DateTime.parse(isoDate).toLocal();
    return DateFormat('MMMM yyyy').format(dateTime);
  }

  static String timeAgo(String isoDate) {
    DateTime dateTime;

    try {
      dateTime = DateTime.parse(isoDate);

      // Convert ONLY if UTC
      if (dateTime.isUtc) {
        dateTime = dateTime.toLocal();
      }
    } catch (_) {
      return '';
    }

    final now = DateTime.now();
    Duration difference = now.difference(dateTime);

    // 🚨 Future time protection
    if (difference.isNegative) {
      difference = difference.abs();

      if (difference.inMinutes < 1) {
        return 'Just now';
      }
      if (difference.inMinutes < 60) {
        return 'In ${difference.inMinutes} minutes';
      }
      if (difference.inHours < 24) {
        return 'In ${difference.inHours} hours';
      }
      return 'In ${difference.inDays} days';
    }

    if (difference.inSeconds < 60) {
      return 'Just now';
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
