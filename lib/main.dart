import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Service & Provider Imports
import 'package:expense_tracker/providers/expense_provider.dart';
import 'package:expense_tracker/services/currency_service.dart';

// Screen Imports
import 'package:expense_tracker/screens/home/home_screen.dart';
import 'package:expense_tracker/screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CurrencyService()..fetchRates()),
        ChangeNotifierProxyProvider<CurrencyService, ExpenseProvider>(
          create: (_) => ExpenseProvider(),
          update: (context, currencySvc, expenseProv) {
            return expenseProv!..updateCurrencyLogic(currencySvc);
          },
        ),
      ],
      child: MaterialApp(
        title: 'Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        // Defining named routes allows the Profile Screen logout to function properly
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Loading state - shows while Firebase checks if a session exists
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Verified Logged In State - only proceeds if snapshot has data and is not null
        if (snapshot.hasData && snapshot.data != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // Check if context is still valid (mounted) before calling the provider
            if (context.mounted) {
              Provider.of<ExpenseProvider>(context, listen: false).startListeningToExpenses();
            }
          });

          return const HomeScreen();
        }

        // 3. Fallback to Login - if no user is detected
        return const LoginScreen();
      },
    );
  }
}