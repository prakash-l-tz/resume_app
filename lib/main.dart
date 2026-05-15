import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/resume_provider.dart';
import 'providers/theme_provider.dart';
import 'services/hive_service.dart';
import 'themes/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/builder/resume_builder_screen.dart';
import 'screens/preview/resume_preview_screen.dart';
import 'screens/saved/saved_resumes_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await HiveService.instance.init();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => AuthProvider(prefs)),
        ChangeNotifierProvider(create: (_) => ResumeProvider()),
      ],
      child: const ResumeApp(),
    ),
  );
}

class ResumeApp extends StatelessWidget {
  const ResumeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
      routes: {
        AppConstants.routeLogin: (_) => const LoginScreen(),
        AppConstants.routeSignup: (_) => const SignupScreen(),
        AppConstants.routeHome: (_) => const HomeScreen(),
        AppConstants.routeBuilder: (_) => const ResumeBuilderScreen(),
        AppConstants.routePreview: (_) => const ResumePreviewScreen(),
        AppConstants.routeSaved: (_) => const SavedResumesScreen(),
        AppConstants.routeSettings: (_) => const SettingsScreen(),
      },
    );
  }
}
