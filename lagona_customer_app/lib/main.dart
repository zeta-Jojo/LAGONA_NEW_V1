import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: LagonaCustomerApp(),
    ),
  );
}

class LagonaCustomerApp extends ConsumerWidget {
  const LagonaCustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Set the design size for screen adaptation (based on standard design dimensions)
    return ScreenUtilInit(
      designSize: const Size(390, 844), // Based on iPhone 13 dimensions
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          title: 'LAGONA Customer',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
        );
      },
    );
  }
}