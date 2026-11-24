///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'localization.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Select'
	String get select => 'Select';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Unknown artist'
	String get unknownArtist => 'Unknown artist';

	/// en: '(zero) {No tracks} (one) {$n track} (other) {$n tracks}'
	String trackCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No tracks',
		one: '${n} track',
		other: '${n} tracks',
	);

	/// en: 'Folders'
	String get folders => 'Folders';

	/// en: 'Tracks'
	String get tracks => 'Tracks';

	/// en: 'Playlists'
	String get playlists => 'Playlists';

	/// en: 'Dynamic playlists'
	String get dynamicPlaylists => 'Dynamic playlists';

	/// en: 'Tags'
	String get tags => 'Tags';

	/// en: 'Favorites'
	String get favorites => 'Favorites';

	/// en: 'Settings'
	String get settings => 'Settings';

	/// en: 'Search for a track.'
	String get searchHint => 'Search for a track.';

	/// en: 'No matching tracks found.'
	String get searchEmptyResult => 'No matching tracks found.';

	/// en: 'Audio access required'
	String get audioAccessRequired => 'Audio access required';

	/// en: 'Allow audio access in the device settings to browse tracks.'
	String get audioAccessDeniedDescription => 'Allow audio access in the device settings to browse tracks.';

	/// en: 'Music Player needs access to audio files to display tracks.'
	String get audioAccessPermanentlyDeniedDescription => 'Music Player needs access to audio files to display tracks.';

	/// en: 'Open settings'
	String get openSettings => 'Open settings';

	/// en: 'I have enabled access'
	String get userEnabledAccess => 'I have enabled access';

	/// en: 'Name (A-Z)'
	String get sortingAlphabeticalAscending => 'Name (A-Z)';

	/// en: 'Name (Z-A)'
	String get sortingAlphabeticalDescending => 'Name (Z-A)';

	/// en: 'Duration (Increasing)'
	String get sortingDurationAscending => 'Duration (Increasing)';

	/// en: 'Duration (Decreasing)'
	String get sortingDurationDescending => 'Duration (Decreasing)';

	/// en: 'Couldn't load tracks: $error'
	String tracksLoadError({required Object error}) => 'Couldn\'t load tracks: ${error}';

	/// en: 'Couldn't remove track: $error'
	String removeTrackError({required Object error}) => 'Couldn\'t remove track: ${error}';

	/// en: 'Couldn't load favorites: $error'
	String favoritesLoadError({required Object error}) => 'Couldn\'t load favorites: ${error}';

	/// en: 'No favorite tracks found.'
	String get favoritesEmpty => 'No favorite tracks found.';

	/// en: 'Remove from favorites'
	String get removeFromFavorites => 'Remove from favorites';

	/// en: 'Couldn't load playlists: $error'
	String playlistsLoadError({required Object error}) => 'Couldn\'t load playlists: ${error}';

	/// en: 'No playlists found.'
	String get playlistsEmpty => 'No playlists found.';

	/// en: 'This playlist is empty.'
	String get playlistEmpty => 'This playlist is empty.';

	/// en: 'Playlist name'
	String get playlistNameHint => 'Playlist name';

	/// en: 'Playlist '$name' created.'
	String playlistCreated({required Object name}) => 'Playlist \'${name}\' created.';

	/// en: 'Playlist '$name' updated.'
	String playlistUpdated({required Object name}) => 'Playlist \'${name}\' updated.';

	/// en: 'Playlist '$name' removed.'
	String playlistRemoved({required Object name}) => 'Playlist \'${name}\' removed.';

	/// en: 'Removed $playlistCount playlists.'
	String playlistsRemoved({required Object playlistCount}) => 'Removed ${playlistCount} playlists.';

	/// en: 'Remove from playlist'
	String get removeFromPlaylist => 'Remove from playlist';

	/// en: 'Dynamic playlist name'
	String get dynamicPlaylistName => 'Dynamic playlist name';

	/// en: 'Dynamic playlist '$name' created.'
	String dynamicPlaylistCreated({required Object name}) => 'Dynamic playlist \'${name}\' created.';

	/// en: 'Dynamic playlist '$name' updated.'
	String dynamicPlaylistUpdated({required Object name}) => 'Dynamic playlist \'${name}\' updated.';

	/// en: 'Dynamic playlist '$name' removed.'
	String dynamicPlaylistRemoved({required Object name}) => 'Dynamic playlist \'${name}\' removed.';

	/// en: 'Edit tags'
	String get editTags => 'Edit tags';

	/// en: 'Edit track tags'
	String get editTrackTags => 'Edit track tags';

	/// en: 'Couldn't load tags: $error'
	String tagsLoadError({required Object error}) => 'Couldn\'t load tags: ${error}';

	/// en: 'Couldn't save tags: $error'
	String tagsSaveError({required Object error}) => 'Couldn\'t save tags: ${error}';

	/// en: 'No tags found.'
	String get tagsEmpty => 'No tags found.';

	/// en: 'Tag name'
	String get tagName => 'Tag name';

	/// en: 'Select tracks'
	String get selectTracks => 'Select tracks';

	/// en: 'Select color'
	String get selectColor => 'Select color';

	/// en: 'All tags'
	String get allTags => 'All tags';

	/// en: 'Any tag'
	String get anyTag => 'Any tag';

	/// en: 'No tracks match the current filter.'
	String get tagFilterEmptyResult => 'No tracks match the current filter.';

	/// en: 'Theme'
	String get theme => 'Theme';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'Load batch size'
	String get loadBatchSize => 'Load batch size';

	/// en: 'Number of tracks loaded in each batch. A batch load occurs when scrolling or opening a track list.'
	String get loadBatchSizeTooltip => 'Number of tracks loaded in each batch. A batch load occurs when scrolling or opening a track list.';

	/// en: '${size}px'
	String artworkSize({required Object size}) => '${size}px';

	/// en: 'Maximum artwork size'
	String get maximumArtworkSize => 'Maximum artwork size';

	/// en: 'Maximum number of pixels on the longer axis of the artwork.'
	String get maximumArtworkSizeTooltip => 'Maximum number of pixels on the longer axis of the artwork.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'confirm' => 'Confirm',
			'cancel' => 'Cancel',
			'retry' => 'Retry',
			'search' => 'Search',
			'select' => 'Select',
			'clear' => 'Clear',
			'unknownArtist' => 'Unknown artist',
			'trackCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No tracks', one: '${n} track', other: '${n} tracks', ), 
			'folders' => 'Folders',
			'tracks' => 'Tracks',
			'playlists' => 'Playlists',
			'dynamicPlaylists' => 'Dynamic playlists',
			'tags' => 'Tags',
			'favorites' => 'Favorites',
			'settings' => 'Settings',
			'searchHint' => 'Search for a track.',
			'searchEmptyResult' => 'No matching tracks found.',
			'audioAccessRequired' => 'Audio access required',
			'audioAccessDeniedDescription' => 'Allow audio access in the device settings to browse tracks.',
			'audioAccessPermanentlyDeniedDescription' => 'Music Player needs access to audio files to display tracks.',
			'openSettings' => 'Open settings',
			'userEnabledAccess' => 'I have enabled access',
			'sortingAlphabeticalAscending' => 'Name (A-Z)',
			'sortingAlphabeticalDescending' => 'Name (Z-A)',
			'sortingDurationAscending' => 'Duration (Increasing)',
			'sortingDurationDescending' => 'Duration (Decreasing)',
			'tracksLoadError' => ({required Object error}) => 'Couldn\'t load tracks: ${error}',
			'removeTrackError' => ({required Object error}) => 'Couldn\'t remove track: ${error}',
			'favoritesLoadError' => ({required Object error}) => 'Couldn\'t load favorites: ${error}',
			'favoritesEmpty' => 'No favorite tracks found.',
			'removeFromFavorites' => 'Remove from favorites',
			'playlistsLoadError' => ({required Object error}) => 'Couldn\'t load playlists: ${error}',
			'playlistsEmpty' => 'No playlists found.',
			'playlistEmpty' => 'This playlist is empty.',
			'playlistNameHint' => 'Playlist name',
			'playlistCreated' => ({required Object name}) => 'Playlist \'${name}\' created.',
			'playlistUpdated' => ({required Object name}) => 'Playlist \'${name}\' updated.',
			'playlistRemoved' => ({required Object name}) => 'Playlist \'${name}\' removed.',
			'playlistsRemoved' => ({required Object playlistCount}) => 'Removed ${playlistCount} playlists.',
			'removeFromPlaylist' => 'Remove from playlist',
			'dynamicPlaylistName' => 'Dynamic playlist name',
			'dynamicPlaylistCreated' => ({required Object name}) => 'Dynamic playlist \'${name}\' created.',
			'dynamicPlaylistUpdated' => ({required Object name}) => 'Dynamic playlist \'${name}\' updated.',
			'dynamicPlaylistRemoved' => ({required Object name}) => 'Dynamic playlist \'${name}\' removed.',
			'editTags' => 'Edit tags',
			'editTrackTags' => 'Edit track tags',
			'tagsLoadError' => ({required Object error}) => 'Couldn\'t load tags: ${error}',
			'tagsSaveError' => ({required Object error}) => 'Couldn\'t save tags: ${error}',
			'tagsEmpty' => 'No tags found.',
			'tagName' => 'Tag name',
			'selectTracks' => 'Select tracks',
			'selectColor' => 'Select color',
			'allTags' => 'All tags',
			'anyTag' => 'Any tag',
			'tagFilterEmptyResult' => 'No tracks match the current filter.',
			'theme' => 'Theme',
			'language' => 'Language',
			'loadBatchSize' => 'Load batch size',
			'loadBatchSizeTooltip' => 'Number of tracks loaded in each batch. A batch load occurs when scrolling or opening a track list.',
			'artworkSize' => ({required Object size}) => '${size}px',
			'maximumArtworkSize' => 'Maximum artwork size',
			'maximumArtworkSizeTooltip' => 'Maximum number of pixels on the longer axis of the artwork.',
			_ => null,
		};
	}
}
