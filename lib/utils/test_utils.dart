import 'dart:io';

import 'package:music_player/application/dependencies.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:path_provider/path_provider.dart';

class TestUtils {
  static Future<void> createApplicationData(ApplicationDependencies dependencies) async {
    final tagsService = dependencies.trackTagsService;
    final playlistsRepository = dependencies.playlistsRepository;
    final tagPlaylistsRepository = dependencies.tagPlaylistsService;

    String track(String folder, String filename) => '/storage/emulated/0/Music/$folder/$filename.mp3';

    final tags = <TrackTag>[
      TrackTag(name: 'Piano', color: '#0070BB'),
      TrackTag(name: 'Guitar', color: '#FFEF00'),
      TrackTag(name: 'Orchestral', color: '#9B59B6'),
      TrackTag(name: 'Rock', color: '#E74C3C'),
      TrackTag(name: 'Jazz', color: '#E67E22'),
      TrackTag(name: 'Electronic', color: '#1ABC9C'),
      TrackTag(name: 'Anime', color: '#FF69B4'),
      TrackTag(name: 'Nintendo', color: '#E60012'),
      TrackTag(name: 'Genshin Impact', color: '#8E44AD'),
      TrackTag(name: 'Epic', color: '#C0392B'),
      TrackTag(name: 'Calm', color: '#3498DB'),
      TrackTag(name: 'Energetic', color: '#F39C12'),
      TrackTag(name: 'Vocal', color: '#16A085'),
      TrackTag(name: 'Soundtrack', color: '#795548'),
      TrackTag(name: 'Nostalgic', color: '#D4AC0D'),
      TrackTag(name: 'Beatboxing', color: '#34495E'),
      TrackTag(name: 'Boss Battle', color: '#922B21'),
      TrackTag(name: 'Relaxing', color: '#76D7C4'),
    ];

    for (final tag in tags) {
      await tagsService.createTag(tag);
    }

    final tagAssignments = <String, Set<String>>{
      'Piano': {
        track('Calme', 'A Whisper of Evening Star'),
        track('Calme', 'Enchanting Bedtime Stories'),
        track('Calme', 'Evergreen Wish'),
        track('Autres', 'Reading a Secret Note - Kirby and the Rainbow Curse'),
        track('Nouveau', 'Genshin Impact ｜ Dragonspine OST Relaxing Mix'),
      },

      'Guitar': {
        track('Guitare électrique', 'Back in black'),
        track('Guitare électrique', 'Highway to hell'),
        track('Guitare électrique', 'Through The Fire And Flames'),
        track('Guitare électrique', 'Eruption (2015 Remaster)'),
        track('Nouveau', 'Marcin - ＂Alors on Danse＂ on One Guitar (Live Session)'),
      },

      'Orchestral': {
        track('Triomphant', 'You Say Run - My Hero Academia'),
        track('Triomphant', 'Might⁺U'),
        track('Triomphant', 'All Might Origin - My Hero Academia'),
        track('Anime', 'Midoriya vs Shigaraki ＜You Say Run＞「My Hero Academia S07E13 OST」Epic Orchestral Cover'),
        track('Dynamique', 'In Pursuit of Legends - Octopath Traveler 2'),
        track('Triomphant', 'Super Mario Galaxy - Staff Credits'),
      },

      'Rock': {
        track('Guitare électrique', 'Back in black'),
        track('Guitare électrique', 'Highway to hell'),
        track('Guitare électrique', 'Asgore'),
        track('Guitare électrique', 'Megalovania'),
        track('Dynamique', 'We will rock you'),
        track('Dynamique', 'At the Speed of Light'),
      },

      'Jazz': {
        track('Jazzy', 'All about that bass'),
        track('Jazzy', 'Good times roll'),
        track('Jazzy', 'Uptown funk'),
        track('Jazzy', 'Stand By Me - Lucky Chops'),
        track('Jazzy', 'Jump Up, Super Star!'),
        track('Bossa nova', 'Able Sisters - Animal Crossing New Horizons'),
        track('Bossa nova', 'Sirena Beach'),
      },

      'Electronic': {
        track('Dynamique', 'Sonic blaster'),
        track('Dynamique', 'Freaks'),
        track('Autres', 'Electroman adventures'),
        track('Dynamique', 'Holdin On'),
        track('Autres', 'She wants me dead'),
      },

      'Anime': {
        track('Triomphant', 'All Might Origin - My Hero Academia'),
        track('Triomphant', 'You Say Run - My Hero Academia'),
        track('Triomphant', 'Bakugo vs Shigaraki - My Hero Academia'),
        track('Triomphant', 'Might⁺U'),
        track('Triomphant', 'Inazuma Eleven Opening'),
        track('Anime', 'Asu e no Tobira'),
        track('Anime', 'Jahy - Opening 1'),
        track('Anime', 'Nagatoro - Opening 2'),
        track('Anime', 'Konosuba - Ending 1'),
      },

      'Nintendo': {
        track('Triomphant', 'Super Mario Galaxy - Staff Credits'),
        track('Triomphant', 'Super Mario Galaxy 2 - Staff Credits'),
        track('Triomphant', 'Super Mario Bros. Wonder - Staff Credits'),
        track('Triomphant', 'Super Smash Bros. 4 - Main Theme'),
        track('Guitare électrique', 'Gusty Garden Galaxy'),
        track('Guitare électrique', 'Bowser\'s Fury'),
        track('Jazzy', 'Luigi\'s Mansion'),
        track('Jazzy', 'Mario kart 8'),
        track('Calme', 'Overworld - Super Mario Bros. Wonder'),
        track('Nouveau', 'Slider Ultimate MashUp (Super Mario 64)'),
      },

      'Genshin Impact': {
        track('Triomphant', 'Zhongli'),
        track('Dynamique', 'Sumeru'),
        track('Dynamique', 'Tartaglia'),
        track('Dynamique', 'Duel in the Mist'),
        track('Guitare électrique', 'Signora'),
        track('Nouveau', 'Genshin Impact ｜ Dragonspine OST Relaxing Mix'),
      },

      'Epic': {
        track('Triomphant', 'You Say Run - My Hero Academia'),
        track('Triomphant', 'Might⁺U'),
        track('Triomphant', 'All Might Origin - My Hero Academia'),
        track('Dynamique', 'At the Speed of Light'),
        track('Guitare électrique', 'Through The Fire And Flames'),
        track('Guitare électrique', 'The Ultimate Show'),
        track('Guitare électrique', 'Ultimate Koopa'),
        track('Guitare électrique', 'Volo'),
      },

      'Calm': {
        track('Calme', 'A Whisper of Evening Star'),
        track('Calme', 'Bionis Shoulder - Night'),
        track('Calme', 'Boggly Woods - Paper Mario The Thousand-Year Door'),
        track('Calme', 'Enchanting Bedtime Stories'),
        track('Calme', 'Evergreen Wish'),
        track('Calme', 'Flickering Shadows of Trees'),
        track('Calme', 'Freezy flake'),
        track('Calme', 'Route 216'),
        track('Bossa nova', 'Sirena Beach'),
      },

      'Energetic': {
        track('Dynamique', 'Can\'t Hold Us'),
        track('Dynamique', 'Jump Around'),
        track('Dynamique', 'Run the world'),
        track('Dynamique', 'Touch It - Busta Rhymes'),
        track('Dynamique', 'We will rock you'),
        track('Jazzy', 'Uptown funk'),
        track('Jazzy', 'Jump Up, Super Star!'),
        track('Guitare électrique', 'Through The Fire And Flames'),
      },

      'Vocal': {
        track('Autres', 'Despacito'),
        track('Autres', 'Waka waka'),
        track('Autres', 'Wavin flag'),
        track('Autres', 'Holding Out For A Hero'),
        track('Jazzy', 'All about that bass'),
        track('Jazzy', 'Uptown funk'),
        track('Dynamique', 'Can\'t Hold Us'),
        track('Dynamique', 'Thrift shop'),
      },

      'Soundtrack': {
        track('Triomphant', 'Super Mario Galaxy - Staff Credits'),
        track('Triomphant', 'Super Mario Galaxy 2 - Staff Credits'),
        track('Guitare électrique', 'Cortez Battle - Paper Mario The Thousand-Year Door'),
        track('Guitare électrique', 'The Final Fold - Paper Mario The Origami King'),
        track('Dynamique', 'Battle Chapter 1 - Paper Mario The Thousand-Year Door'),
        track('Calme', 'Bionis Shoulder - Night'),
        track('Autres', 'Gerudo Valley - Nintendo Land'),
      },

      'Nostalgic': {
        track('Triomphant', 'Pokemon Anime - Opening & Title'),
        track('Triomphant', 'Pokémon Anime - Route 206'),
        track('Triomphant', 'Pokémon Anime - Route 3'),
        track('Triomphant', 'Route 209'),
        track('Calme', 'Route 216'),
        track('Guitare électrique', 'The Legend of Zelda'),
        track('Autres', 'Hyrule Field - Nintendo Land'),
        track('Jazzy', 'Luigi\'s Mansion'),
      },

      'Beatboxing': {
        track('Nouveau', 'Berywam - America\'s Got Talent 2019 ⧸ Beatboxing Group !!'),
        track('Nouveau', 'Berywam - America\'s Got Talent ： All Stars 2023 ⧸ Beatboxing Group !'),
      },

      'Boss Battle': {
        track('Guitare électrique', 'Champion Cynthia - Battle'),
        track('Guitare électrique', 'Cortez Battle - Paper Mario The Thousand-Year Door'),
        track('Guitare électrique', 'In The Final - Mario & Luigi Bowser’s Inside Story'),
        track('Guitare électrique', 'The Ultimate Show'),
        track('Guitare électrique', 'Ultimate Koopa'),
        track('Dynamique', 'Battle Chapter 1 - Paper Mario The Thousand-Year Door'),
        track('Dynamique', 'Battle Glitz Pit Arena - Paper Mario The Thousand-Year Door'),
        track('Dynamique', 'Dialga'),
        track('Anime', 'Midoriya vs Shigaraki ＜You Say Run＞「My Hero Academia S07E13 OST」Epic Orchestral Cover'),
      },

      'Relaxing': {
        track('Calme', 'A Whisper of Evening Star'),
        track('Calme', 'Enchanting Bedtime Stories'),
        track('Calme', 'Evergreen Wish'),
        track('Calme', 'Flickering Shadows of Trees'),
        track('Calme', 'Village Surrounded by Green'),
        track('Bossa nova', 'Delfino Airstrip'),
        track('Bossa nova', 'How About a Song - Jubilife City'),
        track('Nouveau', 'Genshin Impact ｜ Dragonspine OST Relaxing Mix'),
      },
    };

    for (final entry in tagAssignments.entries) {
      await tagsService.setTagTracks(entry.key, entry.value);
    }

    final tagPlaylists = <TagPlaylist>[
      TagPlaylist(
        name: 'Epic Adventures',
        color: '#C0392B',
        filter: TagFilter(
          tags: {'Epic', 'Soundtrack'},
          mode: TagMatchMode.any,
        ),
      ),
      TagPlaylist(
        name: 'Anime Battles',
        color: '#FF69B4',
        filter: TagFilter(
          tags: {'Anime', 'Boss Battle'},
        ),
      ),
      TagPlaylist(
        name: 'Nintendo Nostalgia',
        color: '#E60012',
        filter: TagFilter(
          tags: {'Nintendo', 'Nostalgic'},
          mode: TagMatchMode.any,
        ),
      ),
      TagPlaylist(
        name: 'Guitar Rock',
        color: '#FFEF00',
        filter: TagFilter(
          tags: {'Guitar', 'Rock'},
        ),
      ),
      TagPlaylist(
        name: 'Peaceful Moments',
        color: '#76D7C4',
        filter: TagFilter(
          tags: {'Calm', 'Relaxing'},
          mode: TagMatchMode.any,
        ),
      ),
      TagPlaylist(
        name: 'High Energy',
        color: '#F39C12',
        filter: TagFilter(
          tags: {'Energetic'},
        ),
      ),
      TagPlaylist(
        name: 'Genshin Collection',
        color: '#8E44AD',
        filter: TagFilter(
          tags: {'Genshin Impact'},
        ),
      ),
      TagPlaylist(
        name: 'Anime Soundtracks',
        color: '#D63384',
        filter: TagFilter(
          tags: {'Anime', 'Soundtrack'},
          mode: TagMatchMode.all,
        ),
      ),
      TagPlaylist(
        name: 'Jazz & Good Vibes',
        color: '#E67E22',
        filter: TagFilter(
          tags: {'Jazz'},
        ),
      ),
    ];

    for (final tagPlaylist in tagPlaylists) {
      await tagPlaylistsRepository.createTagPlaylist(tagPlaylist);
    }

    final playlists = <Playlist>[
      Playlist(
        name: 'Ultimate Hype',
        color: '#E74C3C',
        tracks: {
          track('Triomphant', 'You Say Run - My Hero Academia'),
          track('Triomphant', 'Might⁺U'),
          track('Dynamique', 'Can\'t Hold Us'),
          track('Dynamique', 'At the Speed of Light'),
          track('Guitare électrique', 'Through The Fire And Flames'),
          track('Dynamique', 'Jump Around'),
          track('Jazzy', 'Uptown funk'),
          track('Dynamique', 'We will rock you'),
        },
      ),

      Playlist(
        name: 'Nintendo Memories',
        color: '#E60012',
        tracks: {
          track('Triomphant', 'Super Mario Galaxy - Staff Credits'),
          track('Triomphant', 'Super Mario Galaxy 2 - Staff Credits'),
          track('Triomphant', 'Super Mario Bros. Wonder - Staff Credits'),
          track('Jazzy', 'Jump Up, Super Star!'),
          track('Guitare électrique', 'Gusty Garden Galaxy'),
          track('Jazzy', 'Luigi\'s Mansion'),
          track('Nouveau', 'Slider Ultimate MashUp (Super Mario 64)'),
          track('Autres', 'Gerudo Valley - Nintendo Land'),
        },
      ),

      Playlist(
        name: 'Anime Power',
        color: '#FF69B4',
        tracks: {
          track('Triomphant', 'All Might Origin - My Hero Academia'),
          track('Triomphant', 'Bakugo vs Shigaraki - My Hero Academia'),
          track('Triomphant', 'Might⁺U'),
          track('Triomphant', 'You Say Run - My Hero Academia'),
          track('Triomphant', 'Inazuma Eleven Opening'),
          track('Anime', 'Midoriya vs Shigaraki ＜You Say Run＞「My Hero Academia S07E13 OST」Epic Orchestral Cover'),
          track('Anime', 'Asu e no Tobira'),
        },
      ),

      Playlist(
        name: 'Late Night Chill',
        color: '#3498DB',
        tracks: {
          track('Calme', 'A Whisper of Evening Star'),
          track('Calme', 'Bionis Shoulder - Night'),
          track('Calme', 'Enchanting Bedtime Stories'),
          track('Calme', 'Evergreen Wish'),
          track('Calme', 'Flickering Shadows of Trees'),
          track('Calme', 'Village Surrounded by Green'),
          track('Bossa nova', 'Sirena Beach'),
          track('Bossa nova', 'Delfino Airstrip'),
          track('Nouveau', 'Genshin Impact ｜ Dragonspine OST Relaxing Mix'),
        },
      ),

      Playlist(
        name: 'Guitar Legends',
        color: '#F1C40F',
        tracks: {
          track('Guitare électrique', 'Back in black'),
          track('Guitare électrique', 'Highway to hell'),
          track('Guitare électrique', 'Eruption (2015 Remaster)'),
          track('Guitare électrique', 'Through The Fire And Flames'),
          track('Guitare électrique', 'Asgore'),
          track('Guitare électrique', 'Megalovania'),
          track('Nouveau', 'Marcin - ＂Alors on Danse＂ on One Guitar (Live Session)'),
        },
      ),

      Playlist(
        name: 'Feel Good',
        color: '#1ABC9C',
        tracks: {
          track('Jazzy', 'Good times roll'),
          track('Jazzy', 'All about that bass'),
          track('Jazzy', 'Uptown funk'),
          track('Jazzy', 'Jump Up, Super Star!'),
          track('Jazzy', 'Stand By Me - Lucky Chops'),
          track('Dynamique', 'Can\'t Hold Us'),
          track('Autres', 'Waka waka'),
          track('Autres', 'Wavin flag'),
        },
      ),

      Playlist(
        name: 'Epic Boss Fights',
        color: '#922B21',
        tracks: {
          track('Guitare électrique', 'Champion Cynthia - Battle'),
          track('Guitare électrique', 'Cortez Battle - Paper Mario The Thousand-Year Door'),
          track('Guitare électrique', 'In The Final - Mario & Luigi Bowser’s Inside Story'),
          track('Guitare électrique', 'The Ultimate Show'),
          track('Guitare électrique', 'Ultimate Koopa'),
          track('Guitare électrique', 'Volo'),
          track('Dynamique', 'Dialga'),
          track('Dynamique', 'Duel in the Mist'),
        },
      ),

      Playlist(
        name: 'Bossa Nova Café',
        color: '#A3CB38',
        tracks: {
          track('Bossa nova', 'Able Sisters - Animal Crossing New Horizons'),
          track('Bossa nova', 'Sirena Beach'),
          track('Bossa nova', 'Delfino Airstrip'),
          track('Bossa nova', 'How About a Song - Jubilife City'),
          track('Calme', 'Boggly Woods - Paper Mario The Thousand-Year Door'),
        },
      ),
    ];

    for (final playlist in playlists) {
      await playlistsRepository.createPlaylist(playlist);
    }
  }

  static Future<void> clearApplicationData() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final supportDirectory = await getApplicationSupportDirectory();
    final cacheDirectory = await getApplicationCacheDirectory();
    final temporaryDirectory = await getTemporaryDirectory();

    await Future.wait([
      _clearDirectory(documentsDirectory),
      _clearDirectory(supportDirectory),
      _clearDirectory(cacheDirectory),
      _clearDirectory(temporaryDirectory),
    ]);
  }

  static Future<void> _clearDirectory(Directory directory) async {
    if (!await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}