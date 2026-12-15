class LocatorTemplate {
  const LocatorTemplate._();

  static const String content = '''
/*

Required package to install:
  flutter pub add get_it

Register your dependencies:
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(),
  );

Retrieve them anywhere using:
  final authRepository = locator<AuthRepository>();

*/

import 'package:get_it/get_it.dart';

final locator = GetIt.instance;

class ServiceLocator {
  ServiceLocator._();

  static Future<void> init() async {
    // Register core services.

    // Register data sources.

    // Register repositories.

    // Register use cases.

    // Register other dependencies.
  }
}
''';
}
