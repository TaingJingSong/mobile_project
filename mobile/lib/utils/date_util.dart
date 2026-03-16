import 'package:edu_management/register.dart';

abstract class DateUtil {
  static String format12Time(String? time) {
    if (time == null || time.isEmpty) return '';

    final parts = time.split(':');
    if (parts.length < 2) return time;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return time;

    try {
      final dateTime = DateTime(0, 1, 1, hour, minute);
      return DateFormat('hh:mm a').format(dateTime);
    } catch (e) {
      return time;
    }
  }

  static String getDayFromWeekday(int dayOfWeek) => switch (dayOfWeek) {
    1 => 'Monday', 
    2 => 'Tueday', 
    3 => 'Wednesday', 
    4 => 'Thursday', 
    5 => 'Friday', 
    6 => 'Saturday', 
    7 => 'Sunday', 
    _ => '',
  };

  static int getWeekday(String day) => switch (day) {
    'Monday' => 1, 
    'Tuesday' => 2, 
    'Wednesday' => 3, 
    'Thursday' => 4, 
    'Friday' => 5, 
    'Saturday' => 6, 
    'Sunday' => 7, 
    _ => 0
  };

  static String getDueMessage(DateTime dueDate) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);

    final difference = due.difference(today).inDays;

    if (difference == 0) {
      return "Due Today";
    } else if (difference == 1) {
      return "Due Tomorrow";
    } else if (difference > 1) {
      return "Due in $difference days";
    } else if (difference == -1) {
      return "Overdue by 1 day";
    } else {
      return "Overdue by ${difference.abs()} days";
    }
  }

  static String convertTo24h(String time12h) {
    final format12 = DateFormat("h:mm a");
    final format24 = DateFormat("HH:mm:ss");

    final date = format12.parse(time12h);
    return format24.format(date);
  }

  static TimeOfDay now = TimeOfDay.now();

  static bool isWithinTime(String start, String end) {
    final startParts = start.split(':');
    final endParts = end.split(':');

    final startTime = TimeOfDay(
      hour: int.parse(startParts[0]),
      minute: int.parse(startParts[1]),
    );

    final endTime = TimeOfDay(
      hour: int.parse(endParts[0]),
      minute: int.parse(endParts[1]),
    );

    int nowMinutes = now.hour * 60 + now.minute;
    int startMinutes = startTime.hour * 60 + startTime.minute;
    int endMinutes = endTime.hour * 60 + endTime.minute;

    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}