import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/auth_screen.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase Service (Falls back to local mock state engine if credentials unconfigured)
  await SupabaseService().initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MediocareApp(),
    ),
  );
}

class MediocareApp extends StatelessWidget {
  const MediocareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mediocare Pro - Wholesale Pharmacy SaaS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AuthScreen(),
    );
  }
}
