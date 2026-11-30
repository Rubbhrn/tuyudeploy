import 'dart:async';

class SyncScheduler {
  SyncScheduler._();

  static Future<void> Function({bool force})? _sync;

  static void register(Future<void> Function({bool force}) sync) => _sync = sync;

  static void unregister(Future<void> Function({bool force}) sync) {
    if (identical(_sync, sync)) _sync = null;
  }

  static void notifyPending({bool force = false}) {
    final sync = _sync;
    if (sync == null) return;
    unawaited(sync(force: force).catchError((Object _) {}));
  }
}
