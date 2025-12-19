import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/transaction_service.dart';

class BillPaymentScreen extends StatefulWidget {
  const BillPaymentScreen({super.key});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  final _authService = AuthService();
  final _transactionService = TransactionService();
  bool _isLoading = false;

  Future<void> _payBill({
    required String billId,
    required String title,
    required double amount,
    required String icon,
    required String date,
  }) async {
    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Нэвтрэнэ үү');

      final userData = await _authService.getUserData(user.uid);
      if (userData == null) throw Exception('Хэрэглэгчийн мэдээлэл олдсонгүй');

      final currentBalance = (userData['balance'] ?? 0.0).toDouble();

      // Үлдэгдэл хүрэлцэхгүй эсэхийг шалгах
      if (currentBalance < amount) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Үлдэгдэл хүрэлцэхгүй байна'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final newBalance = currentBalance - amount;

      // 1. Балансаас хасах
      await _authService.updateBalance(user.uid, newBalance);

      // 2. Pending bill устгах
      await _transactionService.deletePendingBill(billId);

      // 3. Гүйлгээний түүхэнд нэмэх
      await _transactionService.addTransaction(
        title: title,
        amount: amount,
        isIncome: false, // Зарлага
        icon: icon,
        date: DateFormat('MMM dd, yyyy').format(DateTime.now()),
      );

      if (mounted) {
        // Bill Receipt screen рүү шилжих
        Navigator.pushReplacementNamed(
          context,
          '/bill-receipt',
          arguments: {
            'title': title,
            'amount': amount,
            'icon': icon,
            'date': DateFormat('MMM dd, yyyy').format(DateTime.now()),
            'newBalance': newBalance,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ Алдаа: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final String billId = args['billId'] ?? '';
    final String title = args['title'] ?? '';
    final double amount = args['amount'] ?? 0.0;
    final String icon = args['icon'] ?? '';
    final String date = args['date'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Төлбөр төлөх',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.credit_card, size: 80, color: Color(0xFF2C7A7B)),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C7A7B),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'Та энэ төлбөрийг төлөхдөө итгэлтэй байна уу?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () => _payBill(
                        billId: billId,
                        title: title,
                        amount: amount,
                        icon: icon,
                        date: date,
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C7A7B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'БАТАЛГААЖУУЛАХ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2C7A7B)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'ЦУЦЛАХ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C7A7B),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
