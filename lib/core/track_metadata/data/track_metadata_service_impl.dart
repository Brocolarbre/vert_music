import 'package:music_player/core/track_metadata/data/track_metadata_cache_data_source.dart';
import 'package:music_player/core/track_metadata/data/track_metadata_data_source.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/utils/cache.dart';

class TrackMetadataServiceImpl implements TrackMetadataService {
  final TrackMetadataDataSource _dataSource = TrackMetadataDataSource();
  final TrackMetadataCacheDataSource _persistentDataSource = TrackMetadataCacheDataSource();
  final Cache<String, TrackMetadata> _cache = Cache();

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Future<void> _initialize() {
    return _initialization ??= _loadPersistentCache();
  }

  Future<void> _loadPersistentCache() async {
    final metadata = await _persistentDataSource.load();

    for (final entry in metadata.entries) {
      _cache.set(entry.key, entry.value);
    }
  }
  
  @override
  Future<TrackMetadata> getTrackMetadata(String path) async {
    await _initialize();

    final cached = _cache.get(path);
    if (cached != null) {
      return cached;
    }

    final metadata = await _dataSource.loadTrackMetadata(path);
    _cache.set(path, metadata);

    // todo: debouncing
    _pendingWrites = _pendingWrites.then((_) async {
      await _persistentDataSource.save(_cache.data());
    });

    await _pendingWrites;

    return metadata;
  }
}