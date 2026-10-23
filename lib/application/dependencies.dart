import 'package:music_player/core/playlists_repository/data/playlists_repository_impl.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/tag_playlists_repository/data/tag_playlists_repository_impl.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';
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
import 'package:music_player/utils/constants/application_paths.dart';

class ApplicationDependencies {
  final TrackRepository trackRepository;
  final TrackMetadataService trackMetadataService;
  final PlaylistsRepository playlistsRepository;
  final TrackTagsService trackTagsService;
  final TagPlaylistsRepository tagPlaylistsService;
  final TrackLoader trackLoader;
  final TrackPlayerService trackPlayerService;

  ApplicationDependencies({
    required this.trackRepository,
    required this.trackMetadataService,
    required this.playlistsRepository,
    required this.trackTagsService,
    required this.tagPlaylistsService,
    required this.trackLoader,
    required this.trackPlayerService,
  });

  factory ApplicationDependencies.create() {
    final trackRepository = TrackRepositoryImpl();
    final trackMetadataService = TrackMetadataServiceImpl();
    final playlistsRepository = PlaylistsRepositoryImpl(path: ApplicationPaths.playlistsPath);
    final trackTagsService = TrackTagsServiceImpl(tagsPath: ApplicationPaths.tagsPath, tracksTagsPath: ApplicationPaths.tracksTagsPath);
    final tagPlaylistsRepository = TagPlaylistsRepositoryImpl(path: ApplicationPaths.tagPlaylistsPath);
    final trackLoader = TrackLoaderImpl(metadataService: trackMetadataService, tagsService: trackTagsService);
    final trackPlayerService = TrackPlayerServiceImpl();

    return ApplicationDependencies(
      trackRepository: trackRepository,
      trackMetadataService: trackMetadataService,
      playlistsRepository: playlistsRepository,
      trackTagsService: trackTagsService,
      tagPlaylistsService: tagPlaylistsRepository,
      trackLoader: trackLoader,
      trackPlayerService: trackPlayerService,
    );
  }
}