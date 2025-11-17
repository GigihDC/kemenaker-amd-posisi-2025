import 'package:flow_account/presentations/dashboard/dashboard_page.dart';
import 'package:flow_account/presentations/onboarding/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/transaction.dart';
import 'providers/transaction_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TransactionAdapter());
  await Hive.openBox<Transaction>('transactions');

  final prefs = await SharedPreferences.getInstance();
  bool firstTime = prefs.getBool('firstTime') ?? true;

  runApp(MyApp(firstTime: firstTime));
}

class MyApp extends StatelessWidget {
  final bool firstTime;

  const MyApp({super.key, required this.firstTime});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => TransactionProvider())],
      child: MaterialApp(
        title: 'Flow Account',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: firstTime ? const OnboardingScreen() : DashboardPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
