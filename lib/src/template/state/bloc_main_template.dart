class BlocMainTemplate {
  const BlocMainTemplate._();

  static String generate({required String packageName}) =>
      '''
/*
Once you have developed your first cubit, you can wrap the MaterialApp.router with:

  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => CounterCubit(),
      ),
    ],
    child: MaterialApp.router(
      title: 'Flutter App',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRoutes.router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
    ),
  );
*/
import 'package:flutter/material.dart';

// Uncomment when registering your first Bloc.
// import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:$packageName/core/router/app_routes.dart';
import 'package:$packageName/core/services/service_locator.dart';
import 'package:$packageName/core/styles/app_theme.dart';

// Import your global Blocs or Cubits here.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ServiceLocator.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '$packageName',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRoutes.router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
    );
  }
}
''';
}
