import 'package:get/get.dart';
import '../models/circle_model.dart';
import '../services/firebase_service.dart';
import '../core/circle_calculator.dart';

// استخدام GetxController بدل ChangeNotifier عشان نشتغل بـ GetX
class CircleProvider extends GetxController {
  // أوبجيكت من كلاس FirebaseService عشان نكلم بيه قاعدة البيانات
  final FirebaseService _firebase = FirebaseService();

  // قائمة كل الجمعيات الخاصة بالمستخدم الحالي
  List<CircleModel> circles = [];

  // الجمعية اللي المستخدم فاتحها حالياً في شاشة التفاصيل
  CircleModel? activeCircle;

  // متغير عشان نعرف التطبيق بيحمّل بيانات ولا لأ (ونعرض علامة Loading)
  bool isLoading = false;

  // نسخة احتياطية للمدفوعات عشان لو المستخدم ضغط "تراجع عن إنهاء الدفعة"
  Map<String, bool> _paymentsBackup = {};

  /// تحميل جمعيات المستخدم الحالي فقط من Firebase Firestore
  Future<void> loadUserCircles() async {
    isLoading = true;
    // update() في GetX زي notifyListeners() في Provider — بتحدّث الشاشات فوراً
    update();

    try {
      circles = await _firebase.getUserCircles();
    } catch (_) {
      circles = [];
    }

    isLoading = false;
    update();
  }

  /// مسح كل البيانات من الذاكرة عند تسجيل الخروج
  void clearData() {
    circles = [];
    activeCircle = null;
    _paymentsBackup = {};
    update();
  }

  /// إنشاء جمعية جديدة وحفظها في Firebase ثم إضافتها للقائمة
  Future<void> createCircle(CircleModel circle) async {
    await _firebase.saveCircle(circle);
    circles.add(circle);
    activeCircle = circle;
    update();
  }

  /// الانضمام لجمعية عن طريق كود الدعوة الخاص بيها
  Future<bool> joinCircleByCode(String code) async {
    final cleanCode = code.trim().toUpperCase();
    try {
      final remote = await _firebase.getCircleByCode(cleanCode);
      if (remote != null) {
        // لو الجمعية موجودة قبل كده في القائمة بنمسح النسخة القديمة عشان متتكررش
        circles.removeWhere((c) => c.id == remote.id);
        circles.add(remote);
        activeCircle = remote;
        update();
        return true;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  /// تحديد جمعية معينة عشان نفتح تفاصيلها
  void selectCircle(CircleModel circle) {
    activeCircle = circle;
    update();
  }

  /// تعليم يوم معين لعضو إنه "دفع" أو إلغاء العلامة لو كان متعلّم عليه
  Future<void> togglePayment(int memberIndex, DateTime date) async {
    if (activeCircle == null) return;
    // تكوين مفتاح موحد لليوم والعضو (مثال: 0|2026-12-18)
    final key = CircleCalculator.paymentKey(memberIndex, date);

    if (activeCircle!.payments[key] == true) {
      activeCircle!.payments.remove(key);
    } else {
      activeCircle!.payments[key] = true;
    }

    await _saveActiveCircle();
  }

  /// إضافة عضو جديد للجمعية الحالية
  Future<void> addMember(String name) async {
    if (activeCircle == null || name.trim().isEmpty) return;
    activeCircle!.members.add(MemberModel(name: name.trim()));
    await _saveActiveCircle();
  }

  /// إنهاء الدورة الحالية والانتقال للعضو اللي عليه الدور بعد كده
  Future<void> endCurrentCycle() async {
    if (activeCircle == null || activeCircle!.members.isEmpty) return;
    // ناخد نسخة احتياطية من المدفوعات قبل ما نصفرها
    _paymentsBackup = Map<String, bool>.from(activeCircle!.payments);
    // علامة % بتخلّي الدور يرجع لأول عضو بعد ما يوصل لآخر واحد
    activeCircle!.currentIndex =
        (activeCircle!.currentIndex + 1) % activeCircle!.members.length;
    activeCircle!.payments = {};
    await _saveActiveCircle();
  }

  /// التراجع عن إنهاء الدورة واسترجاع المدفوعات السابقة من النسخة الاحتياطية
  Future<void> undoEndCycle() async {
    if (activeCircle == null || activeCircle!.members.isEmpty) return;
    activeCircle!.currentIndex =
        (activeCircle!.currentIndex - 1 + activeCircle!.members.length) %
            activeCircle!.members.length;
    if (_paymentsBackup.isNotEmpty) {
      activeCircle!.payments = Map<String, bool>.from(_paymentsBackup);
    }
    await _saveActiveCircle();
  }

  /// إزاحة تواريخ الدورة بعدد أيام معين (موجب للتأخير، سالب للتقديم)
  Future<void> shiftCycleDates(int days) async {
    if (activeCircle == null) return;
    activeCircle!.dateShift = days;
    await _saveActiveCircle();
  }

  /// دالة مساعدة لتحديث الجمعية جوه القائمة المحلية ورفعها على Firebase
  Future<void> _saveActiveCircle() async {
    if (activeCircle == null) return;
    final idx = circles.indexWhere((c) => c.id == activeCircle!.id);
    if (idx != -1) {
      circles[idx] = activeCircle!;
    }
    // تحديث الواجهة فوراً قبل ما نستنى رد Firebase عشان التطبيق يكون سريع
    update();

    await _firebase.saveCircle(activeCircle!);
  }

  /// حذف جمعية من القائمة المحلية ومن Firebase
  Future<void> deleteCircle(String circleId) async {
    circles.removeWhere((c) => c.id == circleId);
    if (activeCircle?.id == circleId) {
      activeCircle = null;
    }
    update();

    await _firebase.deleteCircle(circleId);
  }
}