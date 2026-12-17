import 'package:flutter/material.dart';
import '../models/circle_model.dart';
import '../services/firebase_service.dart';
import '../core/circle_calculator.dart';

class CircleProvider extends ChangeNotifier {
  final FirebaseService _firebase = FirebaseService();

  List<CircleModel> circles = [];
  CircleModel? activeCircle;
  bool isLoading = false;

  // نسخة احتياطية للمدفوعات عشان زر "تراجع عن إنهاء الدفعة"
  Map<String, bool> _paymentsBackup = {};

  /// تحميل جمعيات المستخدم الحالي فقط من Firebase Firestore
  Future<void> loadUserCircles() async {
    isLoading = true;
    notifyListeners();

    try {
      circles = await _firebase.getUserCircles();
    } catch (_) {
      circles = [];
    }

    isLoading = false;
    notifyListeners();
  }

  /// مسح البيانات من الذاكرة عند تسجيل الخروج
  void clearData() {
    circles = [];
    activeCircle = null;
    _paymentsBackup = {};
    notifyListeners();
  }

  /// إنشاء جمعية جديدة وحفظها مباشرة في Firebase
  Future<void> createCircle(CircleModel circle) async {
    await _firebase.saveCircle(circle);
    circles.add(circle);
    activeCircle = circle;
    notifyListeners();
  }

  /// الانضمام لجمعية بكودها من Firebase
  Future<bool> joinCircleByCode(String code) async {
    final cleanCode = code.trim().toUpperCase();
    try {
      final remote = await _firebase.getCircleByCode(cleanCode);
      if (remote != null) {
        circles.removeWhere((c) => c.id == remote.id);
        circles.add(remote);
        activeCircle = remote;
        notifyListeners();
        return true;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  /// اختيار جمعية لفتح تفاصيلها
  void selectCircle(CircleModel circle) {
    activeCircle = circle;
    notifyListeners();
  }

  /// تعليم/إلغاء دفع ليوم معين لعضو
  Future<void> togglePayment(int memberIndex, DateTime date) async {
    if (activeCircle == null) return;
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

  /// إنهاء الدورة الحالية والانتقال للعضو اللي بعده (مع حفظ Backup)
  Future<void> endCurrentCycle() async {
    if (activeCircle == null || activeCircle!.members.isEmpty) return;
    _paymentsBackup = Map<String, bool>.from(activeCircle!.payments);
    activeCircle!.currentIndex =
        (activeCircle!.currentIndex + 1) % activeCircle!.members.length;
    activeCircle!.payments = {};
    await _saveActiveCircle();
  }

  /// تراجع عن إنهاء الدفعة واسترجاع المدفوعات السابقة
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

  /// إزاحة تواريخ الدورة بالأيام (موجب للتأخير أو سالب للتقديم)
  Future<void> shiftCycleDates(int days) async {
    if (activeCircle == null) return;
    activeCircle!.dateShift = days;
    await _saveActiveCircle();
  }

  /// حفظ التعديلات مباشرة على Firebase
  Future<void> _saveActiveCircle() async {
    if (activeCircle == null) return;
    final idx = circles.indexWhere((c) => c.id == activeCircle!.id);
    if (idx != -1) {
      circles[idx] = activeCircle!;
    }
    notifyListeners();

    await _firebase.saveCircle(activeCircle!);
  }

  /// حذف جمعية من Firebase ومن القائمة
  Future<void> deleteCircle(String circleId) async {
    circles.removeWhere((c) => c.id == circleId);
    if (activeCircle?.id == circleId) {
      activeCircle = null;
    }
    notifyListeners();

    await _firebase.deleteCircle(circleId);
  }
}