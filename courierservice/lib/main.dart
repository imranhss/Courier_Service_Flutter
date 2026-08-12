import 'package:courierservice/auth/screen/forgot_password_screen.dart';
import 'package:courierservice/auth/screen/login_screen.dart';
import 'package:courierservice/auth/screen/reset_password_screen.dart';
import 'package:courierservice/router/app_router.dart';
import 'package:courierservice/them/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Courier Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light_,
      initialRoute: '/',
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}

