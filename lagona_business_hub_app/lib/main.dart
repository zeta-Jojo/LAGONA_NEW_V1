import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/theme/app_theme.dart';
import 'services/supabase/supabase_service.dart';
import 'features/splash/screens/splash_screen.dart';
import 'core/providers/provider_manager.dart';
import 'providers/auth/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseService.initialize();
  
  // Register user-dependent providers for auto-invalidation
  _registerUserDependentProviders();
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(
    const ProviderScope(
      child: LagonaBusinessHubApp(),
    ),
  );
}

class LagonaBusinessHubApp extends ConsumerWidget {
  const LagonaBusinessHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // iPhone X design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'LAGONA Business Hub',
          debugShowCheckedModeBanner: false,
          
          // Theme Configuration
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light, // Force light mode for now
          
          // Localization (future implementation)
          // locale: const Locale('en', 'US'),
          // supportedLocales: const [
          //   Locale('en', 'US'),
          //   Locale('fil', 'PH'),
          // ],
          
          // Navigation
          home: const SplashScreen(),
          
          // Global Material App Configuration
          builder: (context, widget) {
            // Ensure text scaling doesn't break the layout
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  MediaQuery.textScalerOf(context).scale(1.0).clamp(0.8, 1.2),
                ),
              ),
              child: widget!,
            );
          },
        );
      },
    );
  }
}

// Error Widget for debugging
class ErrorScreen extends StatelessWidget {
  final String error;
  final VoidCallback? onRetry;

  const ErrorScreen({
    super.key,
    required this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lagonaPureWhite,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64.w,
                color: AppTheme.error,
              ),
              SizedBox(height: 24.h),
              
              Text(
                'Oops! Something went wrong',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              
              Text(
                error,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.neutral600,
                ),
                textAlign: TextAlign.center,
              ),
              
              if (onRetry != null) ...[
                SizedBox(height: 32.h),
                Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: AppTheme.lagonaGradient,
                    borderRadius: BorderRadius.circular(8.r),
                    boxShadow: AppTheme.lagonaShadow,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onRetry,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Center(
                        child: Text(
                          'Try Again',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lagonaPureWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Register all user-dependent providers for auto-invalidation on auth changes
void _registerUserDependentProviders() {
  print('📝 [MAIN] Registering user-dependent providers...');
  
  // TODO: Register business hub provider once converted to StateNotifierProvider
  // ProviderManager.registerUserDependentProvider(businessHubNotifierProvider);
  
  print('✅ [MAIN] Registered ${ProviderManager.getTotalRegisteredProviders()} user-dependent providers');
}