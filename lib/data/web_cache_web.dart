import 'package:web/web.dart' as web;

class WebCache {
  WebCache._();

  static const String _storageKey = 'revanth_ply_bundle_v2';

  static String? readBundleJson() {
    try {
      final raw = web.window.localStorage.getItem(_storageKey);
      if (raw != null && raw.length > 50) {
        return raw;
      }
    } catch (_) {}
    return null;
  }

  static void writeBundleJson(String jsonStr) {
    try {
      web.window.localStorage.setItem(_storageKey, jsonStr);
    } catch (_) {}
  }

  static void clear() {
    try {
      web.window.localStorage.removeItem(_storageKey);
    } catch (_) {}
  }
}
