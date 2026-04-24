import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:codezy_mobile/core/theme/codezy_theme.dart';
import 'package:codezy_mobile/core/network/api_client.dart';
import 'package:codezy_mobile/providers/auth_provider.dart';
import 'package:codezy_mobile/providers/dashboard_provider.dart';
import 'package:codezy_mobile/providers/notification_provider.dart';
import 'package:codezy_mobile/features/auth/login_screen.dart';
import 'package:codezy_mobile/features/dashboard/dashboard_screen.dart';
import 'package:codezy_mobile/services/fcm_service.dart';
import 'package:codezy_mobile/services/local_notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Init FCM + local notifications on all platforms
  await FcmService.instance.init();
  await LocalNotificationService.instance.init();

  final apiClient = ApiClient();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => DashboardProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => NotificationProvider(apiClient)),
      ],
      child: const CodezyApp(),
    ),
  );
}

class CodezyApp extends StatelessWidget {
  const CodezyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Codezy',
      theme: CodezyTheme.lightTheme,
      home: const SplashGate(),
    );
  }
}

/// Checks for an existing session and routes to the correct screen.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final authProvider = context.read<AuthProvider>();
    final loggedIn = await authProvider.tryAutoLogin();

    if (loggedIn && mounted) {
      final dashProvider = context.read<DashboardProvider>();
      final notifProvider = context.read<NotificationProvider>();

      await dashProvider.loadDashboard(authProvider.user!.id);

      // Init notifications: register FCM token + fetch notification list
      await notifProvider.init(authProvider.user!.id);

      // Schedule deadline reminders for pending labs
      await notifProvider.scheduleReminders(dashProvider.allLabs);
    }

    if (mounted) {
      setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final auth = context.watch<AuthProvider>();
    if (auth.isAuthenticated) {
      return const DashboardScreen();
    }
    return const LoginScreen();
  }
}