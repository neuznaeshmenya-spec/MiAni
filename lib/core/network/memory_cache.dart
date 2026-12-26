import 'dart:collection';

class _CacheEntry<T> {
  _CacheEntry(this.value, this.expiresAt);

  final T value;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Simple in-memory LRU cache with per-entry TTL.
class MemoryCache<T> {
  MemoryCache({
    this.maxEntries = 200,
    this.defaultTtl = const Duration(minutes: 10),
  });

  final int maxEntries;
  final Duration defaultTtl;
  final LinkedHashMap<String, _CacheEntry<T>> _map = LinkedHashMap();

  T? get(String key) {
    final entry = _map.remove(key);
    if (entry == null) return null;
    if (entry.isExpired) return null;
    _map[key] = entry; // Move to most-recently-used position.
    return entry.value;
  }

  void set(String key, T value, {Duration? ttl}) {
    _map.remove(key);
    final expiresAt = DateTime.now().add(ttl ?? defaultTtl);
    _map[key] = _CacheEntry(value, expiresAt);
    while (_map.length > maxEntries) {
      _map.remove(_map.keys.first);
    }
  }

  void clear() => _map.clear();
}
