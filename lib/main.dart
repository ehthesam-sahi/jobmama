import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Needed for StreamSubscription
import 'core/constants.dart';
import 'core/theme.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/signup_screen.dart';
import 'ui/dashboard/home_screen.dart';
import 'ui/common/splash_screen.dart'; // NEW import

// Theme toggle controller
final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );
  runApp(
    ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) => JobMamaApp(themeMode: mode),
    ),
  );
}

class JobMamaApp extends StatelessWidget {
  final ThemeMode themeMode;
  const JobMamaApp({super.key, required this.themeMode});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JobMama',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), // CHANGED: start with SplashScreen
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        SignupScreen.routeName: (_) => const SignupScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
      },
    );
  }
}