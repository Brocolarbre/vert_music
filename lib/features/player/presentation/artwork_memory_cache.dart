class ArtworkMemoryCache {
  final int capacity;

  final Map<String, String?> _cache = {};

  ArtworkMemoryCache({required this.capacity});

  bool contains(String key) {
    return _cache.containsKey(key);
  }

  String? get(String key) {
    if (!_cache.containsKey(key)) return null;

    final value = _cache.remove(key);
    _cache[key] = value;

    return value;
  }

  void set(String key, String? value) {
    _cache.remove(key);
    _cache[key] = value;

    if (_cache.length > capacity) {
      _cache.remove(_cache.keys.first);
    }
  }
}