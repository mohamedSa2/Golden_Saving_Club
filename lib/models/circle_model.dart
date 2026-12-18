class MemberModel {
  String name;
  String? uid;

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
  String id;
  String name;
  String type;
  double amount;
  int interval;
  DateTime startDate;
  String adminId;
  List<MemberModel> members;
  Map<String, bool> payments;
  int currentIndex;
  int dateShift;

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