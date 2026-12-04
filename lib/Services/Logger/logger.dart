import 'dart:async';

class Logger {
  Logger._();

  static final Logger instance = Logger._();

  Timer? _timer;
  bool _isLogging = false;

  void start({
    required Duration interval,
    required Future<void> Function() callback,
  }) {
    if (_isLogging) return;

    _isLogging = true;

    _timer = Timer.periodic(interval, (timer) async {
      await callback();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _isLogging = false;
  }
}
