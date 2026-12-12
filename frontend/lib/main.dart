
import 'package:flutter/material.dart';
import 'package:signup_task/hassan/cheque_create_page.dart';
import 'package:signup_task/mai/login.dart';
import 'package:signup_task/nourhan/models/User.dart';
import 'nardeen/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlashPay());
}

User? user;

class FlashPay extends StatelessWidget {
  const FlashPay({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "FlashPay",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      ),
      home: ensurePage(),
    );
  }
}

Widget ensurePage() => user == null ? LoginPage(user) : HomeScreen(user);
