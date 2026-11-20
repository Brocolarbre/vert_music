import 'package:music_player/core/permission_service/data/permission_service_impl.dart';
import 'package:music_player/core/permission_service/domain/permission_service.dart';
import 'package:music_player/core/playlists_repository/data/playlists_repository_impl.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/settings/data/settings_service_impl.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:music_player/core/tag_playlists_repository/data/tag_playlists_repository_impl.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';
import 'package:music_player/core/track_favorites/data/track_favorites_service_impl.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';
import 'package:music_player/core/track_loader/data/track_loader_impl.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_metadata/data/track_metadata_service_impl.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/core/track_repository/data/track_repository_impl.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/core/track_tags/data/track_tags_service_impl.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/shared/features/track_player/data/track_player_service_impl.dart';
import 'package:music_player/shared/features/track_player/domain/track_player_service.dart';
import 'package:music_player/utils/storage/application_directories.dart';
import 'package:music_player/utils/storage/application_files.dart';
import 'package:path/path.dart' as p;

class ApplicationServices {
  final TrackRepository trackRepository;
  final TrackMetadataService trackMetadataService;
  final PlaylistsRepository playlistsRepository;
  final TrackTagsService trackTagsService;
  final TagPlaylistsRepository tagPlaylistsService;
  final TrackFavoritesService trackFavoritesService;
  final TrackLoader trackLoader;
  final TrackPlayerService trackPlayerService;
  final SettingsService settingsService;
  final PermissionService permissionService;

  ApplicationServices._({
    required this.trackRepository,
    required this.trackMetadataService,
    required this.playlistsRepository,
    required this.trackTagsService,
    required this.tagPlaylistsService,
    required this.trackFavoritesService,
    required this.trackLoader,
    required this.trackPlayerService,
    required this.settingsService,
    required this.permissionService,
  });

  factory ApplicationServices.create(ApplicationDirectories directories) {
    final trackRepository = TrackRepositoryImpl(cachePath: p.join(directories.cache, ApplicationFiles.trackRepositoryCache));
    final trackMetadataService = TrackMetadataServiceImpl(cachePath: p.join(directories.cache, ApplicationFiles.trackMetadataCache), artworkCacheDirectory: p.join(directories.cache, ApplicationFiles.artworkCacheSubdirectory));
    final playlistsRepository = PlaylistsRepositoryImpl(path: p.join(directories.support, ApplicationFiles.playlists));
    final trackTagsService = TrackTagsServiceImpl(tagsPath: p.join(directories.support, ApplicationFiles.tags), tracksTagsPath: p.join(directories.support, ApplicationFiles.tracksTags));
    final tagPlaylistsRepository = TagPlaylistsRepositoryImpl(path: p.join(directories.support, ApplicationFiles.tagPlaylists));
    final trackFavoritesService = TrackFavoritesServiceImpl(path: p.join(directories.support, ApplicationFiles.trackFavorites));
    final trackLoader = TrackLoaderImpl(metadataService: trackMetadataService, tagsService: trackTagsService);
    final trackPlayerService = TrackPlayerServiceImpl();
    final settingsService = SettingsServiceImpl(path: p.join(directories.support, ApplicationFiles.settings));
    final permissionService = PermissionServiceImpl();

    return ApplicationServices._(
      trackRepository: trackRepository,
      trackMetadataService: trackMetadataService,
      playlistsRepository: playlistsRepository,
      trackTagsService: trackTagsService,
      trackFavoritesService: trackFavoritesService,
      tagPlaylistsService: tagPlaylistsRepository,
      trackLoader: trackLoader,
      trackPlayerService: trackPlayerService,
      settingsService: settingsService,
      permissionService: permissionService,
    );
  }
}