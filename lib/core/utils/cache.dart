class Cache<K, V> {
  final Map<K, V> _data = {};
  
  Map<K, V> data() => _data;

  bool contains(K key) => _data.containsKey(key);

  V? get(K key) => _data[key];

  void set(K key, V value) => _data[key] = value;

  void invalidate([K? key]) {
    if (key != null) {
      _data.remove(key);
    } else {
      _data.clear();
    }
  }
}