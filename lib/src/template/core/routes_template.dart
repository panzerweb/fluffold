class RoutesTemplate {
  const RoutesTemplate._();

  static const String content = '''

/*

Developers can then navigate using:
  context.go(AppRoutes.home);


Or through named routes:
  context.goNamed(AppRoutes.homeName);


Required package:
  flutter pub add go_router

*/

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  AppRoutes._();

  // Route paths
  static const String home = '/';

  // Route names
  static const String homeName = 'home';

  static final GoRouter router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(
        path: home,
        name: homeName,
        builder: (context, state) => const Scaffold(
          body: Center(
            child: Text('Welcome to your Flutter app!'),
          ),
        ),
      ),

      // Register additional routes here.
    ],

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found'),
      ),
    ),
  );
}
''';
}
