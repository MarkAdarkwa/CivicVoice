import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/issue_reporting/presentation/screens/home_shell.dart';
import '../../features/issue_reporting/presentation/screens/report_detail_screen.dart';
import '../../features/issue_reporting/presentation/screens/report_tab.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final authState = authBloc.state;
      final path = state.matchedLocation;
      final isPublicAuthRoute = path == '/auth' || path == '/forgot-password';
      final isResetPasswordRoute = path == '/reset-password';

      // Recovery flow manages its own transient session; never redirect it.
      if (isResetPasswordRoute) return null;

      if (authState is! Authenticated && !isPublicAuthRoute) {
        return '/auth';
      }
      if (authState is Authenticated && isPublicAuthRoute) {
        return '/';
      }
      return null;
    },
    refreshListenable: _AuthRefreshNotifier(authBloc),
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeShell(),
      ),
      GoRoute(
        path: '/create',
        builder: (context, state) => const ReportPage(),
      ),
      GoRoute(
        path: '/report',
        builder: (context, state) {
          final extra = state.extra as ReportDetailArgs;
          return ReportDetailScreen(args: extra);
        },
      ),
    ],
  );
}

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(AuthBloc bloc) {
    bloc.stream.listen((_) => notifyListeners());
  }
}
