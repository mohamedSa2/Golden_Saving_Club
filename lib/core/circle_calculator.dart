import '../models/circle_model.dart';

class CircleCalculator {
  /// حساب تاريخ بداية دور عضو معين بناءً على ترتيبه (index)
  static DateTime getMemberStartDate(CircleModel circle, int index) {
    DateTime base = circle.startDate.add(Duration(days: circle.dateShift));

    if (circle.type == 'Daily') {
      return base.add(Duration(days: index * circle.interval));
    } else if (circle.type == 'Weekly') {
      return base.add(Duration(days: index * circle.interval * 7));
    } else {
      // Monthly
      return DateTime(base.year, base.month + (index * circle.interval), base.day);
    }
  }

  /// حساب تاريخ نهاية دور العضو (يوم القبض الفعلي)
  static DateTime getMemberEndDate(CircleModel circle, DateTime start) {
    if (circle.type == 'Daily') {
      return start.add(Duration(days: circle.interval - 1));
    } else if (circle.type == 'Weekly') {
      return start.add(Duration(days: (circle.interval * 7) - 1));
    } else {
      // Monthly
      final nextMonth = DateTime(start.year, start.month + circle.interval, start.day);
      return nextMonth.subtract(const Duration(days: 1));
    }
  }

  /// توليد قائمة بكل الأيام الموجودة في الدورة الحالية
  static List<DateTime> generateDayRange(DateTime start, DateTime end) {
    List<DateTime> days = [];
    DateTime current = DateTime(start.year, start.month, start.day);
    DateTime last = DateTime(end.year, end.month, end.day);

    while (!current.isAfter(last)) {
      days.add(current);
      current = current.add(const Duration(days: 1));
    }
    return days;
  }

  /// تجهيز مفتاح الدفع الموحد ("memberIndex|YYYY-MM-DD")
  static String paymentKey(int memberIndex, DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$memberIndex|$y-$m-$d';
  }

  /// حساب إجمالي المبلغ المدفوع في الدورة الحالية
  static double calculateTotalPaid(CircleModel circle, List<DateTime> days) {
    int totalPaidDays = 0;
    for (int i = 0; i < circle.members.length; i++) {
      for (final day in days) {
        if (circle.payments[paymentKey(i, day)] == true) {
          totalPaidDays++;
        }
      }
    }
    return totalPaidDays * circle.amount;
  }
}