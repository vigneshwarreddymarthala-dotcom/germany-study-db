import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/admin_screen.dart';
import 'screens/donotdo_feed_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

const _supabaseUrl = 'https://pzfuhlezkyxgehuuknej.supabase.co';
const _supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
    '.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB6ZnVobGV6a3l4Z2VodXVrbmVqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk0NDI1NDgsImV4cCI6MjA5NTAxODU0OH0'
    '.cazTy36ukHl_9oCpj6wwhGmO8wK06CAVBVCvMH4-_MQ';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);
  runApp(const GermanyStudyApp());
}

class GermanyStudyApp extends StatelessWidget {
  const GermanyStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GermanyStudyDB',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      home: _startWidget(),
      onGenerateRoute: (settings) => switch (settings.name) {
        '/admin' => MaterialPageRoute(builder: (_) => const AdminScreen()),
        '/courses' => MaterialPageRoute(builder: (_) => const HomeScreen()),
        _ => MaterialPageRoute(builder: (_) => const _AuthGate()),
      },
    );
  }

  Widget _startWidget() {
    if (kIsWeb) {
      final path = Uri.base.fragment.isNotEmpty
          ? Uri.base.fragment
          : Uri.base.path;
      if (path.startsWith('/admin')) return const AdminScreen();
      if (path.startsWith('/courses')) return const HomeScreen();
    }
    return const _AuthGate();
  }

  ThemeData _theme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1A73E8),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.white,
        titleTextStyle: TextStyle(
          color: Color(0xFF1A1A1A),
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: Color(0xFF1A1A1A)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        hintStyle: const TextStyle(color: Color(0xFFBBBBBB), fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              const BorderSide(color: Color(0xFF1A73E8), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A1A1A),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFCCCCCC),
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ??
            Supabase.instance.client.auth.currentSession;
        if (session != null) return const DoNotDoFeedScreen();
        return const LoginScreen();
      },
    );
  }
}
