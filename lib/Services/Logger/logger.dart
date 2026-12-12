import 'dart:async';

class Logger {
  Logger._();

  static final Logger instance = Logger._();

  Timer? _timer;
  bool _isLogging = false;
  bool _isExecuting = false;

  void start({
    required Duration interval,
    required Future<void> Function() callback,
  }) {
    stop();

    _isLogging = true;

    _timer = Timer.periodic(interval, (timer) async {
      if (_isExecuting || !_isLogging) return;

      _isExecuting = true;

      try {
        await callback();
      } finally {
        _isExecuting = false;
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _isLogging = false;
  }
}
