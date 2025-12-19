import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Одоогийн хэрэглэгч
  User? get currentUser => _auth.currentUser;

  // Бүртгүүлэх
  Future<Map<String, dynamic>?> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Firebase Auth дээр бүртгэх
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user == null) return null;

      // Firestore дээр хэрэглэгчийн мэдээлэл хадгалах
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': email,
        'name': name,
        'balance': 0.0, // Анхны баланс $0
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'user': user};
    } on FirebaseAuthException catch (e) {
      String message = 'Алдаа гарлаа';
      if (e.code == 'weak-password') {
        message = 'Нууц үг хэт хялбар байна';
      } else if (e.code == 'email-already-in-use') {
        message = 'И-мэйл аль хэдийн бүртгэлтэй байна';
      }
      return {'success': false, 'message': message};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Нэвтрэх
  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return {'success': true, 'user': result.user};
    } on FirebaseAuthException catch (e) {
      String message = 'Алдаа гарлаа';
      if (e.code == 'user-not-found') {
        message = 'Хэрэглэгч олдсонгүй';
      } else if (e.code == 'wrong-password') {
        message = 'Нууц үг буруу байна';
      }
      return {'success': false, 'message': message};
    }
  }

  // Хэрэглэгчийн мэдээлэл авах
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      return null;
    }
  }

  // Гарах
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Баланс шинэчлэх
  Future<void> updateBalance(String uid, double newBalance) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'balance': newBalance,
      });
      print('Баланс шинэчлэгдлээ: \$${newBalance.toStringAsFixed(2)}');
    } catch (e) {
      print('updateBalance алдаа: $e');
      throw e;
    }
  }
}
