import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/app_theme.dart';
import '../providers/circle_provider.dart';
import '../services/firebase_service.dart';
import 'create_circle_screen.dart';
import 'circle_details_screen.dart';
import 'currency_converter_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    // تحميل جمعيات المستخدم الحالي فقط من Firebase Firestore
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final circleProvider = Get.find<CircleProvider>();
      circleProvider.loadUserCircles();
    });
  }

  void _showJoinDialog() {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppTheme.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white24),
          ),
          title: const Text(
            'الانضمام لجمعية',
            style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: codeController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: 'أدخل كود الدعوة (مثال: CIR1234)',
              filled: true,
              fillColor: Colors.black26,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () async {
                final code = codeController.text.trim();
                if (code.isEmpty) return;
                final provider = Get.find<CircleProvider>();
                final ok = await provider.joinCircleByCode(code);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (ok) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CircleDetailsScreen()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'لم يتم العثور على جمعية بهذا الكود',
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  );
                }
              },
              child: const Text('انضمام'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String circleId, String circleName) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppTheme.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white24),
          ),
          title: const Text(
            'حذف الجمعية',
            style:
            TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'هل أنت متأكد من حذف جمعية "$circleName"؟',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                Navigator.pop(ctx);
                await Get.find<CircleProvider>().deleteCircle(circleId);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم حذف الجمعية بنجاح',
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                );
              },
              child: const Text('حذف', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    try {
      await _firebaseService.signOut();
    } catch (_) {}
    if (!mounted) return;
    Get.find<CircleProvider>().clearData();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GetBuilder<CircleProvider>(
        builder: (provider) => Scaffold(
          appBar: AppBar(
            title: const Text('Golden Saving Club'),
            actions: [
              IconButton(
                tooltip: 'حاسبة حفظ القيمة (API)',
                icon: const Icon(Icons.currency_exchange, color: AppTheme.gold),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CurrencyConverterScreen()),
                  );
                },
              ),
              IconButton(
                tooltip: 'تسجيل الخروج',
                icon: const Icon(Icons.logout, color: Colors.white70),
                onPressed: _logout,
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
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // كارت الملخص العلوي
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppTheme.gold.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'مرحباً بك 👋',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'لديك ${provider.circles.length} جمعية نشطة',
                                style: const TextStyle(
                                  color: AppTheme.gold,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: AppTheme.gold,
                            size: 40,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // أزرار التحكم الرئيسية
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const CreateCircleScreen()),
                              );
                            },
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('إنشاء جمعية'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.gold,
                              side: const BorderSide(
                                  color: AppTheme.gold, width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _showJoinDialog,
                            icon: const Icon(Icons.group_add_outlined),
                            label: const Text(
                              'انضمام بكود',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'جمعياتي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // قائمة الجمعيات
                    Expanded(
                      child: provider.isLoading
                          ? const Center(
                          child:
                          CircularProgressIndicator(color: AppTheme.gold))
                          : provider.circles.isEmpty
                          ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.savings_outlined,
                              size: 64,
                              color:
                              Colors.white.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'لا توجد جمعيات حالياً\nاضغط على "إنشاء جمعية" للبدء',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      )
                          : ListView.builder(
                        itemCount: provider.circles.length,
                        itemBuilder: (ctx, index) {
                          final circle = provider.circles[index];
                          return Card(
                            color: AppTheme.cardBg,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                  color: Colors.white12),
                            ),
                            child: ListTile(
                              contentPadding:
                              const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.gold
                                    .withValues(alpha: 0.2),
                                child: const Icon(Icons.group,
                                    color: AppTheme.gold),
                              ),
                              title: Text(
                                circle.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${circle.amount} جنيه • ${circle.members.length} أعضاء • كود: ${circle.id}',
                                  style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'نسخ الكود',
                                    icon: const Icon(
                                      Icons.copy,
                                      color: AppTheme.gold,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(
                                          text: circle.id));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'تم نسخ كود الجمعية: ${circle.id}',
                                            textDirection:
                                            TextDirection.rtl,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'حذف الجمعية',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                    onPressed: () => _confirmDelete(
                                        circle.id, circle.name),
                                  ),
                                ],
                              ),
                              onTap: () {
                                provider.selectCircle(circle);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                    const CircleDetailsScreen(),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}