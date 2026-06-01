import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'pages/landing_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const FlutterForgeApp(),
    ),
  );
}

class FlutterForgeApp extends StatelessWidget {
  const FlutterForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlutterForge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const LandingPage(),
    );
  }
}
