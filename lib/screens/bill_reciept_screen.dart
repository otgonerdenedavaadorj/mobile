import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BillReceiptScreen extends StatelessWidget {
  const BillReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final String title = args['title'] ?? '';
    final double amount = args['amount'] ?? 0.0;
    final String icon = args['icon'] ?? '';
    final String date = args['date'] ?? '';
    final double newBalance = args['newBalance'] ?? 0.0;

    // Transaction ID генерэйт
    final String transactionId = DateTime.now().millisecondsSinceEpoch
        .toString();

    return Scaffold(
      backgroundColor: const Color(0xFF2C7A7B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C7A7B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            );
          },
        ),
        title: const Text(
          'Bill Payment',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Success card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'Амжилттай Төлөгдлөө',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C7A7B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 60,
                  ),
                  const SizedBox(height: 30),

                  // Гүйлгээний дэлгэрэнгүй
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Гүйлгээний дэлгэрэнгүй',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_up,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _detailRow('Төлбөрийн хэрэгсэл', 'Дебит Карт'),
                        const SizedBox(height: 12),
                        _detailRow(
                          'Төлөв',
                          'Хийгдсэн',
                          valueColor: Colors.green,
                        ),
                        const SizedBox(height: 12),
                        _detailRow('Цаг', '08:15 AM'),
                        const SizedBox(height: 12),
                        _detailRow('Огноо', date),
                        const SizedBox(height: 12),
                        _detailRow(
                          'Гүйлгээний дугаар',
                          transactionId.substring(transactionId.length - 12),
                          copyable: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Үнийн дэлгэрэнгүй
                  _priceRow('Үнэ', '\$${amount.toStringAsFixed(2)}'),
                  const SizedBox(height: 8),
                  _priceRow('Хураамж', '-\$1.99'),
                  const Divider(height: 30),
                  _priceRow(
                    'Нийт',
                    '\$${(amount - 1.99).toStringAsFixed(2)}',
                    isTotal: true,
                  ),

                  const SizedBox(height: 30),

                  // QR Code
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: QrImageView(
                      data:
                          'Transaction:$transactionId\nAmount:\$${amount.toStringAsFixed(2)}\nDate:$date',
                      version: QrVersions.auto,
                      size: 150,
                      backgroundColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Share Receipt Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        // TODO: Share functionality
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Receipt хуваалцагдаж байна...'),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF2C7A7B)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text(
                        'Share Receipt',
                        style: TextStyle(
                          color: Color(0xFF2C7A7B),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: IconButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.home_outlined, size: 28),
              ),
            ),
            Expanded(
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.bar_chart_outlined, size: 28),
              ),
            ),
            Expanded(
              child: IconButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                },
                icon: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2C7A7B),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
            Expanded(
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.person_outline, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
    bool copyable = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black,
              ),
            ),
            if (copyable) ...[
              const SizedBox(width: 8),
              const Icon(Icons.copy, size: 16, color: Color(0xFF2C7A7B)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? const Color(0xFF2C7A7B) : Colors.black,
          ),
        ),
      ],
    );
  }
}
