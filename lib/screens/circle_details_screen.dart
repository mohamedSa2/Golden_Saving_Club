import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../core/app_theme.dart';
import '../core/circle_calculator.dart';
import '../providers/circle_provider.dart';
import '../widgets/member_status_card.dart';

class CircleDetailsScreen extends StatelessWidget {
  const CircleDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CircleProvider>(
      builder: (provider) {
        final circle = provider.activeCircle;

        if (circle == null) {
          return const Scaffold(
            body: Center(child: Text('لا توجد جمعية محددة')),
          );
        }

        final start =
        CircleCalculator.getMemberStartDate(circle, circle.currentIndex);
        final end = CircleCalculator.getMemberEndDate(circle, start);
        final days = CircleCalculator.generateDayRange(start, end);
        final totalPaid = CircleCalculator.calculateTotalPaid(circle, days);
        final currentMemberName = circle.members.isNotEmpty
            ? circle.members[circle.currentIndex].name
            : 'لا يوجد أعضاء';

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: Text(circle.name),
              actions: [
                IconButton(
                  tooltip: 'إزاحة التواريخ',
                  icon: const Icon(Icons.date_range, color: AppTheme.gold),
                  onPressed: () =>
                      _showShiftDialog(context, provider, circle.dateShift),
                ),
              ],
            ),
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryLight],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // كارت معلومات الدورة الحالية
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppTheme.gold.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '👑 صاحب الدور: $currentMemberName',
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text(
                                'كود: ${circle.id}',
                                style: const TextStyle(
                                  color: AppTheme.primaryDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              backgroundColor: AppTheme.gold,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'الفترة: ${DateFormat('dd MMM').format(start)} — ${DateFormat('dd MMM yyyy').format(end)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'إجمالي المدفوع في هذه الدورة: $totalPaid جنيه',
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // شريط كروت حالة الأعضاء الملونة
                  SizedBox(
                    height: 75,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: circle.members.length,
                      itemBuilder: (ctx, i) => MemberStatusCard(
                        name: circle.members[i].name,
                        index: i,
                        currentIndex: circle.currentIndex,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // أزرار إنهاء الدورة والتراجع
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => provider.endCurrentCycle(),
                          icon: const Icon(Icons.check_circle),
                          label: const Text('إنهاء الدفعة'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.amber,
                            side: const BorderSide(color: Colors.amber),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => provider.undoEndCycle(),
                          icon: const Icon(Icons.undo),
                          label: const Text('تراجع'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'سجل مدفوعات الأعضاء (اضغط لتعليم ✅ / ❌)',
                    style: TextStyle(
                        color: AppTheme.gold, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // قائمة الأعضاء مع أيام الدفع
                  ...List.generate(circle.members.length, (mIdx) {
                    final member = circle.members[mIdx];
                    int paidCount = 0;
                    for (final d in days) {
                      if (circle.payments[
                      CircleCalculator.paymentKey(mIdx, d)] ==
                          true) {
                        paidCount++;
                      }
                    }
                    final isComplete =
                        paidCount == days.length && days.isNotEmpty;

                    return Card(
                      color: isComplete
                          ? AppTheme.paidGreen.withValues(alpha: 0.25)
                          : AppTheme.cardBg,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isComplete
                              ? AppTheme.paidGreen
                              : Colors.white12,
                        ),
                      ),
                      child: ExpansionTile(
                        iconColor: AppTheme.gold,
                        collapsedIconColor: Colors.white70,
                        title: Text(
                          member.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'دفع $paidCount من ${days.length} يوم',
                          style: const TextStyle(
                              color: AppTheme.accent, fontSize: 12),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: days.map((d) {
                                final key =
                                CircleCalculator.paymentKey(mIdx, d);
                                final isPaid = circle.payments[key] == true;
                                return FilterChip(
                                  label: Text(
                                    DateFormat('dd/MM').format(d),
                                    style: TextStyle(
                                      color: isPaid
                                          ? Colors.white
                                          : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  selected: isPaid,
                                  selectedColor: AppTheme.paidGreen,
                                  backgroundColor: Colors.black26,
                                  checkmarkColor: Colors.white,
                                  onSelected: (_) =>
                                      provider.togglePayment(mIdx, d),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showShiftDialog(
      BuildContext context, CircleProvider provider, int currentShift) {
    final ctrl = TextEditingController(text: currentShift.toString());
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppTheme.primaryDark,
          title: const Text('إزاحة تواريخ الدورة',
              style: TextStyle(color: AppTheme.gold)),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'عدد الأيام (موجب للتأخير، سالب للتقديم)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = int.tryParse(ctrl.text.trim()) ?? 0;
                provider.shiftCycleDates(val);
                Navigator.pop(ctx);
              },
              child: const Text('تطبيق'),
            ),
          ],
        ),
      ),
    );
  }
}