class DebouncerTemplate {
  const DebouncerTemplate._();

  static const String content = r'''
import 'dart:async';

/// Delays the execution of an action until the specified
/// duration has passed without another call.
///
/// Useful for search fields, filtering, API requests,
/// and automatic saving.
///
/// Usage:
///
/// final debouncer = Debouncer(
///   duration: const Duration(milliseconds: 500),
/// );
///
/// debouncer.run(() {
///   print('Execute action');
/// });
///
/// Always call dispose() when the debouncer
/// is no longer needed.
class Debouncer {
  Debouncer({
    this.duration = const Duration(milliseconds: 500),
  });

  final Duration duration;

  Timer? _timer;

  bool _isDisposed = false;

  /// Whether an action is currently waiting to execute.
  bool get isPending => _timer?.isActive ?? false;

  /// Whether this debouncer has been disposed.
  bool get isDisposed => _isDisposed;

  /// Schedules an action for execution.
  ///
  /// Cancels any previously scheduled action.
  void run(void Function() action) {
    if (_isDisposed) {
      throw StateError('Cannot use a disposed Debouncer.');
    }

    cancel();

    _timer = Timer(duration, () {
      _timer = null;
      action();
    });
  }

  /// Cancels the currently scheduled action.
  ///
  /// The debouncer can still be used afterward.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Cancels any pending action and permanently
  /// disposes this debouncer.
  void dispose() {
    cancel();
    _isDisposed = true;
  }
}
''';
}
