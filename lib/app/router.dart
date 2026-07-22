import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../features/produk/presentation/screens/db_test_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.appNameFull),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(AppStrings.setupSuccess),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/db-test'),
                child: const Text('Buka DB Test'),
              ),
            ],
          ),
        ),
      ),
    ),
    GoRoute(
      path: '/db-test',
      builder: (context, state) => const DbTestScreen(),
    ),
  ],
);
