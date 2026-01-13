import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Features
import 'package:my_app/features/pre-registration/presentation/pages/pre_registration_flow.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/messaging/presentation/pages/messaging_page.dart';
import '../../features/network/presentation/pages/network_page.dart';
import '../../features/jobs/presentation/pages/jobs_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/messaging',
        name: 'messaging',
        builder: (context, state) => const MessagingPage(),
      ),
      GoRoute(
        path: '/network',
        name: 'network',
        builder: (context, state) => const NetworkPage(),
      ),
      GoRoute(
        path: '/jobs',
        name: 'jobs',
        builder: (context, state) => const JobsPage(),
      ),
      GoRoute(
        path: '/pre-registration',
        name: 'pre-registration',
        builder: (context, state) => const PreRegistrationFlow(), // ✅ standalone page
      ),
    ],
  );
});
