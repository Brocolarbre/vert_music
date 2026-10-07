import 'package:music_player/core/track_metadata/data/track_metadata_data_source.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/utils/cache.dart';

class TrackMetadataServiceImpl implements TrackMetadataService {
  final TrackMetadataDataSource _dataSource = TrackMetadataDataSource();
  final Cache<String, TrackMetadata> _cache = Cache();
  
  @override
  Future<TrackMetadata> getTrackMetadata(String path) async {
    if (_cache.contains(path)) {
      return _cache.get(path)!;
    }

    final metadata = await _dataSource.loadTrackMetadata(path);
    _cache.set(path, metadata);

    return metadata;
  }
}