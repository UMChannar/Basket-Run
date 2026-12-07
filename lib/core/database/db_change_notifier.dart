import 'dart:async';

class DbChangeNotifier {
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get changes => _controller.stream;

  Stream<void> watchTable(String table) {
    return _controller.stream.where((changed) => changed == table);
  }

  void notifyTableChanged(String table) {
    if (!_controller.isClosed) {
      _controller.add(table);
    }
  }

  Future<void> dispose() => _controller.close();
}
