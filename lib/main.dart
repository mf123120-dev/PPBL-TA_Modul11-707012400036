import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_page.dart';
import 'main_shell.dart';
import 'startup_page.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_KEY');
  if (url.isEmpty || key.isEmpty) {
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Isi URL dan key melalui dart-define.')),
      ),
    ));
    return;
  }
  runApp(StartupPage(
    initialize: () async {
      // Splash minimal 2 detik agar logo dan nama aplikasi terlihat
      await Future.wait([
        Supabase.initialize(url: url, publishableKey: key),
        Future.delayed(const Duration(seconds: 2)),
      ]);
    },
    ready: const SmartReportApp(),
  ));
}
class SmartReportApp extends StatefulWidget {
  const SmartReportApp({super.key});
  @override
  State<SmartReportApp> createState() => _SmartReportAppState();
}
class _SmartReportAppState extends State<SmartReportApp> {
  final auth = Supabase.instance.client.auth;
  late final events = auth.onAuthStateChange;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartReport',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: StreamBuilder<AuthState>(
        stream: events,
        builder: (context, snapshot) {
          // Pemeriksaan sesi: tidak ada sesi -> login, ada sesi -> aplikasi
          final user = auth.currentSession?.user;
          if (user == null) return const AuthPage();
          return MainShell(key: ValueKey(user.id));
        },
      ),
    );
  }
}
