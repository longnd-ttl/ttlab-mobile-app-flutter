import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LogViewerEndpointStore {
  Future<String?> read();
  Future<void> save(String endpoint);
  Future<void> clear();
}

class SharedPreferencesLogViewerEndpointStore
    implements LogViewerEndpointStore {
  SharedPreferencesLogViewerEndpointStore(this._preferences);

  static const _key = 'log_viewer_endpoint';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> save(String endpoint) => _preferences.setString(_key, endpoint);

  @override
  Future<void> clear() => _preferences.remove(_key);
}
