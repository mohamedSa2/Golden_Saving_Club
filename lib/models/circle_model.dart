class MemberModel {
  String name;
  String? uid; // لو العضو مسجل بحساب حقيقي

  MemberModel({required this.name, this.uid});

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'uid': uid,
    };
  }

  factory MemberModel.fromMap(Map<String, dynamic> map) {
    return MemberModel(
      name: map['name'] ?? 'عضو بدون اسم',
      uid: map['uid'],
    );
  }
}

class CircleModel {
  String id; // كود الجمعية (Document ID في Firestore)
  String name;
  String type; // Daily, Weekly, Monthly
  double amount; // قيمة القسط
  int interval; // كل كام يوم/أسبوع/شهر
  DateTime startDate;
  String adminId; // ID الشخص اللي عمل الجمعية
  List<MemberModel> members;
  Map<String, bool> payments; // مفتاح الدفع: "memberIndex|YYYY-MM-DD"
  int currentIndex; // رقم العضو اللي عليه الدور يقبض
  int dateShift; // إزاحة الأيام لو حصل تأجيل

  CircleModel({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.interval,
    required this.startDate,
    required this.adminId,
    required this.members,
    required this.payments,
    this.currentIndex = 0,
    this.dateShift = 0,
  });

  // تحويل البيانات لرفعها على Firebase
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'amount': amount,
      'interval': interval,
      'startDate': startDate.toIso8601String(),
      'adminId': adminId,
      'members': members.map((m) => m.toMap()).toList(),
      'payments': payments,
      'currentIndex': currentIndex,
      'dateShift': dateShift,
    };
  }

  // قراءة البيانات اللي جاية من Firebase
  factory CircleModel.fromMap(String id, Map<String, dynamic> map) {
    return CircleModel(
      id: id,
      name: map['name'] ?? 'جمعية بدون اسم',
      type: map['type'] ?? 'Monthly',
      amount: (map['amount'] ?? 0).toDouble(),
      interval: map['interval'] ?? 1,
      startDate: map['startDate'] != null
          ? DateTime.parse(map['startDate'])
          : DateTime.now(),
      adminId: map['adminId'] ?? '',
      members: (map['members'] as List<dynamic>? ?? [])
          .map((m) => MemberModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      payments: Map<String, bool>.from(map['payments'] ?? {}),
      currentIndex: map['currentIndex'] ?? 0,
      dateShift: map['dateShift'] ?? 0,
    );
  }
}