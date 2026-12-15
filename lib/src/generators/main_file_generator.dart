/*
  Would revise the main.dart base on:
  - State Management chosen

  It will also include the basic setup for:
  - get_it package located at lib/core/services/service_locator.dart
  - go_router package located at lib/core/routing/app_routes.dart
*/

import 'package:fluffold/src/template/state/bloc_main_template.dart';
import 'package:fluffold/src/template/state/provider_main_template.dart';
import 'package:fluffold/src/template/state/riverpod_main_template.dart';

abstract class StateManagementStrategy {
  String generateMainCode({required String packageName});
}

class BlocStrategy implements StateManagementStrategy {
  @override
  String generateMainCode({required String packageName}) {
    return BlocMainTemplate.generate(packageName: packageName);
  }
}

class RiverpodStrategy implements StateManagementStrategy {
  @override
  String generateMainCode({required String packageName}) {
    return RiverpodMainTemplate.generate(packageName: packageName);
  }
}

class ProviderStrategy implements StateManagementStrategy {
  @override
  String generateMainCode({required String packageName}) {
    return ProviderMainTemplate.generate(packageName: packageName);
  }
}

class MainFileGenerator {
  final StateManagementStrategy strategy;

  MainFileGenerator(this.strategy);

  String buildMain({required String packageName}) {
    // print(
    //   'Writing main.dart: ${strategy.generateMainCode(packageName: packageName)}',
    // );
    return strategy.generateMainCode(packageName: packageName);
  }
}
