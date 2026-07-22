import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'backend/services/auth_service.dart';
import 'core/constants/app_variant.dart';
import 'core/theme/app_theme.dart';
import 'frontend/auth/login_screen.dart';
import 'frontend/auth/splash_screen.dart';

class LaundryKasirApp extends StatelessWidget {
  const LaundryKasirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthService())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppVariant.displayName,
        theme: AppTheme.light,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
        },
        initialRoute: SplashScreen.routeName,
      ),
    );
  }
}
