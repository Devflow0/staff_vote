import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/app_providers.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/voting/vote_success_screen.dart';
import 'theme/app_theme.dart';

/// One Flutter codebase, three build targets (iOS, Android, Web):
///   flutter run -d chrome --web-port 5000   → point the TV browser at
///                                              https://yourapp.web.app/display
///   flutter build apk / build ios           → the phone ballot app
///
/// Route split, not screen-size guessing: '/display' is what you put on
/// the TV box's browser, full stop. It's reliable regardless of the TV
/// browser's reported viewport. '/' is the phone flow. A width check only
/// kicks in as a safety net if someone opens '/' on something TV-sized.
class StaffVoteApp extends ConsumerWidget {
  const StaffVoteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const _RootGate(),
        ),
        GoRoute(
          path: '/vote-success',
          builder: (context, state) => const VoteSuccessScreen(),
        ),
        GoRoute(
          path: '/display',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Staff of the Month',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

class _RootGate extends ConsumerWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) {
      // Safety net: a TV-sized window landed on '/' — treat it as the
      // dashboard rather than showing a tiny phone ballot stretched wide.
      return const DashboardScreen();
    }

    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) =>
          user == null ? const LoginScreen() : const MainShellScreen(),
      loading: () => const _Splash(),
      error: (e, st) => const LoginScreen(),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
