import 'package:fluffold/src/generators/main_file_generator.dart';

class StrategyFactory {
  // Factory for state management generation for main.dart
  static StateManagementStrategy create(String stateChoice) {
    switch (stateChoice.toLowerCase()) {
      case 'bloc':
        return BlocStrategy();
      case 'riverpod':
        return RiverpodStrategy();
      case 'provider':
        return ProviderStrategy();
      default:
        throw ArgumentError('Unsupported state management: $stateChoice');
    }
  }
}
