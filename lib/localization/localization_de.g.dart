///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'localization.g.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';

// Path: <root>
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override String get confirm => 'Bestätigen';
	@override String get cancel => 'Abbrechen';
	@override String get retry => 'Erneut versuchen';
	@override String get search => 'Suchen';
	@override String get select => 'Auswählen';
	@override String get clear => 'Zurücksetzen';
	@override String get unknownArtist => 'Unbekannter Interpret';
	@override String trackCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		zero: 'Keine Titel',
		one: '${n} Titel',
		other: '${n} Titel',
	);
	@override String get folders => 'Ordner';
	@override String get tracks => 'Titel';
	@override String get playlists => 'Wiedergabelisten';
	@override String get dynamicPlaylists => 'Dynamische Wiedergabelisten';
	@override String get tags => 'Tags';
	@override String get favorites => 'Favoriten';
	@override String get settings => 'Einstellungen';
	@override String get searchHint => 'Titel suchen';
	@override String get searchEmptyResult => 'Keine passenden Titel gefunden';
	@override String get audioAccessRequired => 'Audiozugriff erforderlich';
	@override String get audioAccessDeniedDescription => 'Erlaube den Zugriff auf Audiodateien in den Geräteeinstellungen, um Titel durchsuchen zu können.';
	@override String get audioAccessPermanentlyDeniedDescription => 'Vert Music benötigt Zugriff auf Audiodateien, um Titel anzuzeigen.';
	@override String get openSettings => 'Einstellungen öffnen';
	@override String get userEnabledAccess => 'Ich habe den Zugriff erlaubt';
	@override String get sortingAlphabeticalAscending => 'Titel (A-Z)';
	@override String get sortingAlphabeticalDescending => 'Titel (Z-A)';
	@override String get sortingDurationAscending => 'Dauer (aufsteigend)';
	@override String get sortingDurationDescending => 'Dauer (absteigend)';
	@override String get sortingCustom => 'Eigene Reihenfolge';
	@override String get tracksLoadError => 'Titel konnten nicht geladen werden';
	@override String get removeTrackError => 'Titel konnte nicht entfernt werden';
	@override String get favoritesLoadError => 'Favoriten konnten nicht geladen werden';
	@override String get favoritesEmpty => 'Keine Lieblingstitel gefunden';
	@override String get removeFromFavorites => 'Aus Favoriten entfernen';
	@override String get playlistsLoadError => 'Wiedergabelisten konnten nicht geladen werden';
	@override String get playlistReorderError => 'Wiedergabeliste konnte nicht neu sortiert werden';
	@override String get playlistsEmpty => 'Keine Wiedergabelisten gefunden';
	@override String get playlistEmpty => 'Diese Wiedergabeliste ist leer';
	@override String get playlistNameHint => 'Name der Wiedergabeliste';
	@override String playlistCreated({required Object name}) => 'Wiedergabeliste \'${name}\' erstellt';
	@override String playlistUpdated({required Object name}) => 'Wiedergabeliste \'${name}\' aktualisiert';
	@override String playlistRemoved({required Object name}) => 'Wiedergabeliste \'${name}\' entfernt';
	@override String playlistsRemoved({required Object playlistCount}) => '${playlistCount} Wiedergabelisten entfernt';
	@override String get removeFromPlaylist => 'Aus Wiedergabeliste entfernen';
	@override String get dynamicPlaylistName => 'Name der dynamischen Wiedergabeliste';
	@override String dynamicPlaylistCreated({required Object name}) => 'Dynamische Wiedergabeliste \'${name}\' erstellt';
	@override String dynamicPlaylistUpdated({required Object name}) => 'Dynamische Wiedergabeliste \'${name}\' aktualisiert';
	@override String dynamicPlaylistRemoved({required Object name}) => 'Dynamische Wiedergabeliste \'${name}\' entfernt';
	@override String get editTags => 'Tags bearbeiten';
	@override String get editTrackTags => 'Titel-Tags bearbeiten';
	@override String get tagsLoadError => 'Tags konnten nicht geladen werden';
	@override String get tagsSaveError => 'Tags konnten nicht gespeichert werden';
	@override String get tagsEmpty => 'Keine Tags gefunden';
	@override String get tagName => 'Tag-Name';
	@override String get selectTracks => 'Titel auswählen';
	@override String get selectColor => 'Farbe auswählen';
	@override String get allTags => 'Alle Tags';
	@override String get anyTag => 'Beliebiger Tag';
	@override String get tagFilterEmptyResult => 'Keine Titel entsprechen dem aktuellen Filter';
	@override String get theme => 'Design';
	@override String get language => 'Sprache';
	@override String get loadBatchSize => 'Ladegröße pro Stapel';
	@override String get loadBatchSizeTooltip => 'Anzahl der Titel, die pro Stapel geladen werden. Ein Stapel wird beim Scrollen oder Öffnen einer Titelliste geladen.';
	@override String artworkSize({required Object size}) => '${size}px';
	@override String get maximumArtworkSize => 'Maximale Covergröße';
	@override String get maximumArtworkSizeTooltip => 'Maximale Pixelanzahl entlang der längeren Seite des Covers.';
	@override String get system => 'System';
	@override String get light => 'Hell';
	@override String get dark => 'Dunkel';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'confirm' => 'Bestätigen',
			'cancel' => 'Abbrechen',
			'retry' => 'Erneut versuchen',
			'search' => 'Suchen',
			'select' => 'Auswählen',
			'clear' => 'Zurücksetzen',
			'unknownArtist' => 'Unbekannter Interpret',
			'trackCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, zero: 'Keine Titel', one: '${n} Titel', other: '${n} Titel', ), 
			'folders' => 'Ordner',
			'tracks' => 'Titel',
			'playlists' => 'Wiedergabelisten',
			'dynamicPlaylists' => 'Dynamische Wiedergabelisten',
			'tags' => 'Tags',
			'favorites' => 'Favoriten',
			'settings' => 'Einstellungen',
			'searchHint' => 'Titel suchen',
			'searchEmptyResult' => 'Keine passenden Titel gefunden',
			'audioAccessRequired' => 'Audiozugriff erforderlich',
			'audioAccessDeniedDescription' => 'Erlaube den Zugriff auf Audiodateien in den Geräteeinstellungen, um Titel durchsuchen zu können.',
			'audioAccessPermanentlyDeniedDescription' => 'Vert Music benötigt Zugriff auf Audiodateien, um Titel anzuzeigen.',
			'openSettings' => 'Einstellungen öffnen',
			'userEnabledAccess' => 'Ich habe den Zugriff erlaubt',
			'sortingAlphabeticalAscending' => 'Titel (A-Z)',
			'sortingAlphabeticalDescending' => 'Titel (Z-A)',
			'sortingDurationAscending' => 'Dauer (aufsteigend)',
			'sortingDurationDescending' => 'Dauer (absteigend)',
			'sortingCustom' => 'Eigene Reihenfolge',
			'tracksLoadError' => 'Titel konnten nicht geladen werden',
			'removeTrackError' => 'Titel konnte nicht entfernt werden',
			'favoritesLoadError' => 'Favoriten konnten nicht geladen werden',
			'favoritesEmpty' => 'Keine Lieblingstitel gefunden',
			'removeFromFavorites' => 'Aus Favoriten entfernen',
			'playlistsLoadError' => 'Wiedergabelisten konnten nicht geladen werden',
			'playlistReorderError' => 'Wiedergabeliste konnte nicht neu sortiert werden',
			'playlistsEmpty' => 'Keine Wiedergabelisten gefunden',
			'playlistEmpty' => 'Diese Wiedergabeliste ist leer',
			'playlistNameHint' => 'Name der Wiedergabeliste',
			'playlistCreated' => ({required Object name}) => 'Wiedergabeliste \'${name}\' erstellt',
			'playlistUpdated' => ({required Object name}) => 'Wiedergabeliste \'${name}\' aktualisiert',
			'playlistRemoved' => ({required Object name}) => 'Wiedergabeliste \'${name}\' entfernt',
			'playlistsRemoved' => ({required Object playlistCount}) => '${playlistCount} Wiedergabelisten entfernt',
			'removeFromPlaylist' => 'Aus Wiedergabeliste entfernen',
			'dynamicPlaylistName' => 'Name der dynamischen Wiedergabeliste',
			'dynamicPlaylistCreated' => ({required Object name}) => 'Dynamische Wiedergabeliste \'${name}\' erstellt',
			'dynamicPlaylistUpdated' => ({required Object name}) => 'Dynamische Wiedergabeliste \'${name}\' aktualisiert',
			'dynamicPlaylistRemoved' => ({required Object name}) => 'Dynamische Wiedergabeliste \'${name}\' entfernt',
			'editTags' => 'Tags bearbeiten',
			'editTrackTags' => 'Titel-Tags bearbeiten',
			'tagsLoadError' => 'Tags konnten nicht geladen werden',
			'tagsSaveError' => 'Tags konnten nicht gespeichert werden',
			'tagsEmpty' => 'Keine Tags gefunden',
			'tagName' => 'Tag-Name',
			'selectTracks' => 'Titel auswählen',
			'selectColor' => 'Farbe auswählen',
			'allTags' => 'Alle Tags',
			'anyTag' => 'Beliebiger Tag',
			'tagFilterEmptyResult' => 'Keine Titel entsprechen dem aktuellen Filter',
			'theme' => 'Design',
			'language' => 'Sprache',
			'loadBatchSize' => 'Ladegröße pro Stapel',
			'loadBatchSizeTooltip' => 'Anzahl der Titel, die pro Stapel geladen werden. Ein Stapel wird beim Scrollen oder Öffnen einer Titelliste geladen.',
			'artworkSize' => ({required Object size}) => '${size}px',
			'maximumArtworkSize' => 'Maximale Covergröße',
			'maximumArtworkSizeTooltip' => 'Maximale Pixelanzahl entlang der längeren Seite des Covers.',
			'system' => 'System',
			'light' => 'Hell',
			'dark' => 'Dunkel',
			_ => null,
		};
	}
}
