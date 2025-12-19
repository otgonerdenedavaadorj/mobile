import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Pending гүйлгээ нэмэх (Хүлээгдэж буй төлбөр)
  Future<void> addPendingBill({
    required String title,
    required double amount,
    required String icon,
    required String date,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('pending_bills')
        .add({
      'title': title,
      'amount': amount,
      'icon': icon,
      'date': date,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Гүйлгээ нэмэх (Төлбөр төлсний дараа түүхэнд орно)
  Future<void> addTransaction({
    required String title,
    required double amount,
    required bool isIncome,
    required String icon,
    required String date,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .add({
      'title': title,
      'amount': amount,
      'isIncome': isIncome,
      'icon': icon,
      'date': date,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Pending bills-ийг stream-ээр авах
  Stream<QuerySnapshot> getPendingBills() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pending_bills')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Гүйлгээний түүхийг stream-ээр авах
  Stream<QuerySnapshot> getTransactions() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Pending bill устгах (төлсний дараа)
  Future<void> deletePendingBill(String billId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('pending_bills')
        .doc(billId)
        .delete();
  }
}