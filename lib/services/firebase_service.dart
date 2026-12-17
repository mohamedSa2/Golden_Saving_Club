import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/circle_model.dart';

class FirebaseService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ==========================================
  // 1. دوال تسجيل الدخول وإنشاء الحساب (Auth)
  // ==========================================

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential> register(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    // 1. فتح نافذة اختيار حساب جوجل
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // المستخدم ألغى العملية

    // 2. جلب بيانات التوثيق من جوجل
    final GoogleSignInAuthentication googleAuth =
    await googleUser.authentication;

    // 3. ربط الحساب بـ Firebase Auth
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ==========================================
  // 2. دوال الجمعيات (Cloud Firestore)
  // ==========================================

  Future<void> saveCircle(CircleModel circle) async {
    final data = circle.toMap();
    // ربط الجمعية بحساب المستخدم الحالي لو مسجل دخول
    final uid = currentUser?.uid;
    if (uid != null) {
      data['ownerId'] = uid;
    }

    await _db
        .collection('circles')
        .doc(circle.id)
        .set(data, SetOptions(merge: true));
  }

  /// جلب جمعيات المستخدم الحالي فقط
  Future<List<CircleModel>> getUserCircles() async {
    final uid = currentUser?.uid;
    if (uid == null) return [];

    final snapshot = await _db
        .collection('circles')
        .where('ownerId', isEqualTo: uid)
        .get();

    return snapshot.docs
        .map((doc) => CircleModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<CircleModel?> getCircleByCode(String code) async {
    final doc =
    await _db.collection('circles').doc(code.trim().toUpperCase()).get();
    if (doc.exists && doc.data() != null) {
      return CircleModel.fromMap(doc.id, doc.data()!);
    }
    return null;
  }

  Future<void> deleteCircle(String circleId) async {
    await _db.collection('circles').doc(circleId).delete();
  }
}