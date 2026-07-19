import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/issue_reporting/data/models/cached_report_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Hive.initFlutter();
  Hive.registerAdapter(CachedReportModelAdapter());

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  await setupServiceLocator();

  runApp(const CivicVoiceApp());
}

class CivicVoiceApp extends StatelessWidget {
  const CivicVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.isSupabaseConfigured) {
      return ValueListenableBuilder<ThemeMode>(
        valueListenable: themeController,
        builder: (context, mode, _) {
          return MaterialApp.router(
            title: 'CivicVoice',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            routerConfig: _offlineRouter(),
          );
        },
      );
    }

    final authBloc = AuthBloc(Supabase.instance.client)
      ..add(const AuthCheckRequested());

    final router = buildRouter(authBloc);

    // When the user taps the reset-password link in their email, Supabase
    // fires a passwordRecovery event once the deep link opens the app.
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null) {
          GoRouter.of(ctx).go('/reset-password');
        }
      }
    });

    return BlocProvider<AuthBloc>(
      create: (_) => authBloc,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeController,
        builder: (context, mode, _) {
          return MaterialApp.router(
            title: 'CivicVoice',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            routerConfig: router,
          );
        },
      ),
    );
  }
}

GoRouter _offlineRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const _OfflineWrapper(),
      ),
    ],
  );
}

class _OfflineWrapper extends StatelessWidget {
  const _OfflineWrapper();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CivicVoice (Offline)')),
      body: const Center(
        child: Text('Configure Supabase keys in .env to enable full features.'),
      ),
    );
  }
}
