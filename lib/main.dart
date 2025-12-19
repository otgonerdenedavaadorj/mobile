// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/splash.dart';
import 'screens/onboarding.dart';
import 'screens/register.dart';
import 'screens/login.dart';
import 'screens/home_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/connect_wallet.dart';
import 'screens/add_expense.dart';
import 'screens/bill_details_screen.dart';
import 'screens/bill_payment_screen.dart';
import 'screens/bill_reciept_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Зарлага Апп',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/register': (context) => const RegisterScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/connect-wallet': (context) => const ConnectWalletScreen(),
        '/add_expense': (context) => const AddExpenseScreen(),
        '/bill-details': (context) => const BillDetailsScreen(),
        '/bill-payment': (context) => const BillPaymentScreen(),
        '/bill-receipt': (context) => const BillReceiptScreen(),
      },
    );
  }
}
