import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/habits/habits_screen.dart';
import '../../features/habits/add_edit_habit_screen.dart';
import '../../features/challenges/challenges_screen.dart';
import '../../features/challenges/add_edit_challenge_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/garden/garden_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/gamification/gamification_screen.dart';
import '../../features/tracker_studio/tracker_studio_screen.dart';
import '../../features/monthly_recap/monthly_recap_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../navigation/main_shell.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (_, __) => const AuthScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, state) => _noTransitionPage(
              state, const HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/challenges',
            pageBuilder: (_, state) => _noTransitionPage(
              state, const ChallengesScreen(),
            ),
          ),
          GoRoute(
            path: '/calendar',
            pageBuilder: (_, state) => _noTransitionPage(
              state, const CalendarScreen(),
            ),
          ),
          GoRoute(
            path: '/garden',
            pageBuilder: (_, state) => _noTransitionPage(
              state, const GardenScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, state) => _noTransitionPage(
              state, const ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/habits',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const HabitsScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (_, __) => const AddEditHabitScreen(),
          ),
          GoRoute(
            path: 'edit/:id',
            builder: (_, state) => AddEditHabitScreen(
              habitId: state.pathParameters['id'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/challenges/add',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AddEditChallengeScreen(),
      ),
      GoRoute(
        path: '/challenges/edit/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => AddEditChallengeScreen(
          challengeId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/achievements',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const GamificationScreen(),
      ),
      GoRoute(
        path: '/tracker-studio',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const TrackerStudioScreen(),
      ),
      GoRoute(
        path: '/monthly-recap',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const MonthlyRecapScreen(),
      ),
    ],
  );

  static NoTransitionPage<void> _noTransitionPage(
      GoRouterState state, Widget child) {
    return NoTransitionPage<void>(key: state.pageKey, child: child);
  }
}
