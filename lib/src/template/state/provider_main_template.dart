class ProviderMainTemplate {
  const ProviderMainTemplate._();

  static String generate({required String packageName}) =>
      '''
/*

Similar to Bloc, once you the developer creates their first ChangeNotifier, 
you can wrap the application with MultiProvider.

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (context) => CounterNotifier(),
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

// Uncomment when registering your first Provider.
// import 'package:provider/provider.dart';

import 'package:$packageName/core/router/app_routes.dart';
import 'package:$packageName/core/services/service_locator.dart';
import 'package:$packageName/core/styles/app_theme.dart';

// Import your global ChangeNotifiers here.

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
