import 'package:fluffold/src/generators/main_file_generator.dart';

class StrategyFactory {
  static StateManagementStrategy create(String stateChoice) {
    final normalized = stateChoice.trim().toLowerCase();

    switch (normalized) {
      case 'bloc':
      case 'flutter_bloc':
        return BlocStrategy();

      case 'riverpod':
      case 'flutter_riverpod':
        return RiverpodStrategy();

      case 'provider':
        return ProviderStrategy();

      default:
        throw ArgumentError('Unsupported state management: $stateChoice');
    }
  }
}
