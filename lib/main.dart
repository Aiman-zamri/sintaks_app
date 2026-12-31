import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_colors.dart';
import 'core/providers/playground_provider.dart';
import 'core/providers/syllabus_provider.dart';
import 'core/providers/user_provider.dart';
import 'features/splash/presentation/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with user's live project credentials
  try {
    await Supabase.initialize(
      url: 'https://vqsmdybkyzblgxfzodee.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZxc21keWJreXpibGd4ZnpvZGVlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY0NDMzMzcsImV4cCI6MjExMjAxOTMzN30.goBhiOBzPT2cAJTkpAaYqXYVV-axB1D1bVdgoRvtEu0',
    );
  } catch (_) {
    // Graceful fallback to demo state if offline
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => SyllabusProvider()),
        ChangeNotifierProvider(create: (_) => PlaygroundProvider()),
      ],
      child: const SintaksApp(),
    ),
  );
}

class SintaksApp extends StatelessWidget {
  const SintaksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sintaks',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.dark(
          surface: AppColors.background,
          primary: AppColors.electricCyan,
          secondary: AppColors.neonViolet,
          tertiary: AppColors.emerald,
          error: AppColors.roseError,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const SplashPage(),
    );
  }
}
