import 'package:sqflite/sqflite.dart';
import 'package:vert_music/features/browser/data/track_sorting_data_source.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';

class TrackSortingRepositoryImpl implements TrackSortingRepository {
  final TrackSortingDataSource _dataSource;

  TrackSortingRepositoryImpl({required Database database}) : _dataSource = TrackSortingDataSource(database);

  @override
  Future<TrackSorting?> getScreenSorting(String screen) => _dataSource.getScreenSorting(screen);

  @override
  Future<void> setScreenSorting(String screen, TrackSorting sorting) => _dataSource.setScreenSorting(screen, sorting);

  @override
  Future<TrackSorting?> getPlaylistSorting(String playlist) => _dataSource.getPlaylistSorting(playlist);

  @override
  Future<void> setPlaylistSorting(String playlist, TrackSorting sorting) => _dataSource.setPlaylistSorting(playlist, sorting);
}