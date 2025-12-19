// lib/screens/add_expense_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/transaction_service.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _transactionService = TransactionService();
  final _amountController = TextEditingController();

  String _selectedService = 'Youtube';
  String _selectedDate = 'Өнөөдөр';
  bool _isLoading = false;

  final Map<String, String> _serviceIcons = {
    'Youtube': 'assets/images/youtube.png',
    'Spotify': 'assets/images/spotify.png',
    'Netflix': 'assets/images/netflix.png',
    'Electricity': 'assets/images/electricity.png',
    'House Rent': 'assets/images/house.png',
    'Amazon': 'assets/images/amazon.png',
  };

  Future<void> _addPendingBill() async {
    final amount = double.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Үнийн дүн оруулна уу')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _transactionService.addPendingBill(
        title: _selectedService,
        amount: amount,
        icon: _serviceIcons[_selectedService] ?? 'assets/images/default.png',
        date: _selectedDate == 'Өнөөдөр'
            ? DateFormat('MMM dd, yyyy').format(DateTime.now())
            : _selectedDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $_selectedService төлбөр нэмэгдлээ'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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

  void _onKeyPress(String key) {
    if (key == '⌫') {
      if (_amountController.text.isNotEmpty) {
        _amountController.text = _amountController.text.substring(
          0,
          _amountController.text.length - 1,
        );
      }
    } else if (key == 'Гүйцэт') {
      _addPendingBill();
    } else {
      _amountController.text += key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C7A7B),
        foregroundColor: Colors.white,
        title: const Text('Төлбөр нэмэх'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Гүйлгээний нэр', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedService,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: _serviceIcons.keys.map((service) {
                    return DropdownMenuItem(
                      value: service,
                      child: Row(
                        children: [
                          Image.asset(
                            _serviceIcons[service]!,
                            width: 24,
                            height: 24,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.payment),
                          ),
                          const SizedBox(width: 12),
                          Text(service),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedService = value);
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text('Үнийн дүн', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.none,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C7A7B),
              ),
              decoration: InputDecoration(
                prefixText: '\$ ',
                prefixStyle: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C7A7B),
                ),
                hintText: '0.00',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text('Огноо', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = DateFormat('MMM dd, yyyy').format(date);
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedDate, style: const TextStyle(fontSize: 16)),
                    const Icon(Icons.calendar_today, color: Color(0xFF2C7A7B)),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Клавиатур
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    childAspectRatio: 1.8,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      ...'123456789'.split('').map((n) => _keyButton(n)),
                      _keyButton('⌫', isBack: true),
                      _keyButton('0'),
                      _keyButton('Гүйцэт', isDone: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _keyButton(String text, {bool isBack = false, bool isDone = false}) {
    return ElevatedButton(
      onPressed: _isLoading ? null : () => _onKeyPress(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: isDone ? const Color(0xFF2C7A7B) : Colors.grey[100],
        foregroundColor: isDone ? Colors.white : Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      child: _isLoading && isDone
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              text,
              style: TextStyle(
                fontSize: isDone ? 16 : 24,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
