/// Double-back exit (owner rule, all apps): the first back press on the
/// home tab only shows a notice; a second press inside 2 seconds exits.
/// Pure logic so a test can pin it down.
class DoubleBackExit {
  DoubleBackExit({this.window = const Duration(seconds: 2)});

  final Duration window;
  DateTime? _firstPressAt;

  /// Returns true when this press should exit the app.
  bool registerPress(DateTime now) {
    final first = _firstPressAt;
    if (first != null && now.difference(first) <= window) {
      _firstPressAt = null;
      return true;
    }
    _firstPressAt = now;
    return false;
  }

  void reset() => _firstPressAt = null;
}
