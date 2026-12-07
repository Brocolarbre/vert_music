import 'package:vert_music/core/database/application_database.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider_factory.dart';
import 'package:vert_music/core/utils/worker_pool.dart';
import 'package:vert_music/features/browser/data/track_sorting_repository_impl.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/library/permission/data/permission_service_impl.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:vert_music/features/playlists/data/playlist_repository_impl.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';
import 'package:vert_music/features/settings/data/settings_repository_impl.dart';
import 'package:vert_music/features/settings/domain/settings_repository.dart';
import 'package:vert_music/features/dynamic_playlists/data/dynamic_playlist_repository_impl.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:vert_music/features/favorites/data/favorite_repository_impl.dart';
import 'package:vert_music/features/favorites/domain/favorite_repository.dart';
import 'package:vert_music/features/library/loader/data/loader_service_impl.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/metadata/data/metadata_repository_impl.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/library/library/data/library_repository_impl.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/tags/data/tag_repository_impl.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';
import 'package:vert_music/features/player/data/player_service_impl.dart';
import 'package:vert_music/features/player/domain/player_service.dart';
import 'package:vert_music/core/utils/application_directories.dart';
import 'package:vert_music/core/constants/application_files.dart';
import 'package:path/path.dart' as p;

class DependencyContainer {
  final MusicDirectoryProvider musicDirectoryProvider;
  final MetadataRepository metadataRepository;
  final LibraryRepository libraryRepository;
  final PlaylistRepository playlistRepository;
  final FavoriteRepository favoriteRepository;
  final TagRepository tagRepository;
  final DynamicPlaylistRepository dynamicPlaylistRepository;
  final TrackSortingRepository trackSortingRepository;
  final SettingsRepository settingsRepository;
  final LoaderService loaderService;
  final PlayerService playerService;
  final PermissionService permissionService;

  DependencyContainer._({
    required this.musicDirectoryProvider,
    required this.metadataRepository,
    required this.libraryRepository,
    required this.playlistRepository,
    required this.favoriteRepository,
    required this.tagRepository,
    required this.dynamicPlaylistRepository,
    required this.trackSortingRepository,
    required this.settingsRepository,
    required this.loaderService,
    required this.playerService,
    required this.permissionService,
  });

  static Future<DependencyContainer> create(ApplicationDirectories directories) async {
    final database = await ApplicationDatabase.open(p.join(directories.support, ApplicationFiles.database));
    final workerPool = WorkerPool();
    
    final musicDirectoryProvider = MusicDirectoryProviderFactory.create();
    final metadataRepository = MetadataRepositoryImpl(database: database, workerPool: workerPool, artworkCacheDirectory: p.join(directories.cache, ApplicationFiles.artworkCacheSubdirectory));
    final libraryRepository = LibraryRepositoryImpl(database: database, musicDirectoryProvider: musicDirectoryProvider, metadataRepository: metadataRepository);
    final playlistRepository = PlaylistRepositoryImpl(database: database);
    final favoriteRepository = FavoriteRepositoryImpl(database: database);
    final tagRepository = TagRepositoryImpl(database: database);
    final dynamicPlaylistRepository = DynamicPlaylistRepositoryImpl(database: database);
    final trackSortingRepository = TrackSortingRepositoryImpl(database: database);
    final settingsRepository = SettingsRepositoryImpl(path: p.join(directories.support, ApplicationFiles.settings));
    final loaderService = LoaderServiceImpl(metadataRepository: metadataRepository, tagRepository: tagRepository);
    final playerService = PlayerServiceImpl();
    final permissionService = PermissionServiceImpl();

    return DependencyContainer._(
      musicDirectoryProvider: musicDirectoryProvider,
      metadataRepository: metadataRepository,
      libraryRepository: libraryRepository,
      playlistRepository: playlistRepository,
      tagRepository: tagRepository,
      dynamicPlaylistRepository: dynamicPlaylistRepository,
      trackSortingRepository: trackSortingRepository,
      favoriteRepository: favoriteRepository,
      loaderService: loaderService,
      playerService: playerService,
      settingsRepository: settingsRepository,
      permissionService: permissionService,
    );
  }
}