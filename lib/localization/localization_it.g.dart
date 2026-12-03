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
class TranslationsIt extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsIt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.it,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <it>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsIt _root = this; // ignore: unused_field

	@override 
	TranslationsIt $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsIt(meta: meta ?? this.$meta);

	// Translations
	@override String get confirm => 'Conferma';
	@override String get cancel => 'Annulla';
	@override String get retry => 'Riprova';
	@override String get search => 'Cerca';
	@override String get select => 'Seleziona';
	@override String get clear => 'Reimposta';
	@override String get unknownArtist => 'Artista sconosciuto';
	@override String trackCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		zero: 'Nessun brano',
		one: '${n} brano',
		other: '${n} brani',
	);
	@override String get folders => 'Cartelle';
	@override String get tracks => 'Brani';
	@override String get playlists => 'Playlist';
	@override String get dynamicPlaylists => 'Playlist dinamiche';
	@override String get tags => 'Tag';
	@override String get favorites => 'Preferiti';
	@override String get settings => 'Impostazioni';
	@override String get searchHint => 'Cerca un brano';
	@override String get searchEmptyResult => 'Nessun brano corrispondente trovato';
	@override String get audioAccessRequired => 'Accesso ai file audio richiesto';
	@override String get audioAccessDeniedDescription => 'Consenti l\'accesso ai file audio dalle impostazioni del dispositivo per sfogliare i brani.';
	@override String get audioAccessPermanentlyDeniedDescription => 'Vert Music ha bisogno di accedere ai file audio per visualizzare i brani.';
	@override String get openSettings => 'Apri impostazioni';
	@override String get userEnabledAccess => 'Ho autorizzato l\'accesso';
	@override String get sortingAlphabeticalAscending => 'Titolo (A-Z)';
	@override String get sortingAlphabeticalDescending => 'Titolo (Z-A)';
	@override String get sortingDurationAscending => 'Durata (crescente)';
	@override String get sortingDurationDescending => 'Durata (decrescente)';
	@override String get sortingCustom => 'Ordine personalizzato';
	@override String get tracksLoadError => 'Impossibile caricare i brani';
	@override String get removeTrackError => 'Impossibile rimuovere il brano';
	@override String get favoritesLoadError => 'Impossibile caricare i preferiti';
	@override String get favoritesEmpty => 'Nessun brano preferito trovato';
	@override String get removeFromFavorites => 'Rimuovi dai preferiti';
	@override String get playlistsLoadError => 'Impossibile caricare le playlist';
	@override String get playlistReorderError => 'Impossibile riordinare la playlist';
	@override String get playlistsEmpty => 'Nessuna playlist trovata';
	@override String get playlistEmpty => 'Questa playlist è vuota';
	@override String get playlistNameHint => 'Nome della playlist';
	@override String playlistCreated({required Object name}) => 'Playlist \'${name}\' creata';
	@override String playlistUpdated({required Object name}) => 'Playlist \'${name}\' aggiornata';
	@override String playlistRemoved({required Object name}) => 'Playlist \'${name}\' rimossa';
	@override String playlistsRemoved({required Object playlistCount}) => 'Rimosse ${playlistCount} playlist';
	@override String get removeFromPlaylist => 'Rimuovi dalla playlist';
	@override String get dynamicPlaylistName => 'Nome della playlist dinamica';
	@override String dynamicPlaylistCreated({required Object name}) => 'Playlist dinamica \'${name}\' creata';
	@override String dynamicPlaylistUpdated({required Object name}) => 'Playlist dinamica \'${name}\' aggiornata';
	@override String dynamicPlaylistRemoved({required Object name}) => 'Playlist dinamica \'${name}\' rimossa';
	@override String get editTags => 'Modifica tag';
	@override String get editTrackTags => 'Modifica i tag del brano';
	@override String get tagsLoadError => 'Impossibile caricare i tag';
	@override String get tagsSaveError => 'Impossibile salvare i tag';
	@override String get tagsEmpty => 'Nessun tag trovato';
	@override String get tagName => 'Nome del tag';
	@override String get selectTracks => 'Seleziona brani';
	@override String get selectColor => 'Seleziona colore';
	@override String get allTags => 'Tutti i tag';
	@override String get anyTag => 'Qualsiasi tag';
	@override String get tagFilterEmptyResult => 'Nessun brano corrisponde al filtro attuale';
	@override String get theme => 'Tema';
	@override String get language => 'Lingua';
	@override String get loadBatchSize => 'Dimensione del gruppo di caricamento';
	@override String get loadBatchSizeTooltip => 'Numero di brani caricati in ogni gruppo. Il caricamento di un nuovo gruppo avviene durante lo scorrimento o quando si apre un elenco di brani.';
	@override String artworkSize({required Object size}) => '${size}px';
	@override String get maximumArtworkSize => 'Dimensione massima della copertina';
	@override String get maximumArtworkSizeTooltip => 'Numero massimo di pixel sul lato più lungo della copertina.';
	@override String get system => 'Sistema';
	@override String get light => 'Chiaro';
	@override String get dark => 'Scuro';
}

/// The flat map containing all translations for locale <it>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsIt {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'confirm' => 'Conferma',
			'cancel' => 'Annulla',
			'retry' => 'Riprova',
			'search' => 'Cerca',
			'select' => 'Seleziona',
			'clear' => 'Reimposta',
			'unknownArtist' => 'Artista sconosciuto',
			'trackCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, zero: 'Nessun brano', one: '${n} brano', other: '${n} brani', ), 
			'folders' => 'Cartelle',
			'tracks' => 'Brani',
			'playlists' => 'Playlist',
			'dynamicPlaylists' => 'Playlist dinamiche',
			'tags' => 'Tag',
			'favorites' => 'Preferiti',
			'settings' => 'Impostazioni',
			'searchHint' => 'Cerca un brano',
			'searchEmptyResult' => 'Nessun brano corrispondente trovato',
			'audioAccessRequired' => 'Accesso ai file audio richiesto',
			'audioAccessDeniedDescription' => 'Consenti l\'accesso ai file audio dalle impostazioni del dispositivo per sfogliare i brani.',
			'audioAccessPermanentlyDeniedDescription' => 'Vert Music ha bisogno di accedere ai file audio per visualizzare i brani.',
			'openSettings' => 'Apri impostazioni',
			'userEnabledAccess' => 'Ho autorizzato l\'accesso',
			'sortingAlphabeticalAscending' => 'Titolo (A-Z)',
			'sortingAlphabeticalDescending' => 'Titolo (Z-A)',
			'sortingDurationAscending' => 'Durata (crescente)',
			'sortingDurationDescending' => 'Durata (decrescente)',
			'sortingCustom' => 'Ordine personalizzato',
			'tracksLoadError' => 'Impossibile caricare i brani',
			'removeTrackError' => 'Impossibile rimuovere il brano',
			'favoritesLoadError' => 'Impossibile caricare i preferiti',
			'favoritesEmpty' => 'Nessun brano preferito trovato',
			'removeFromFavorites' => 'Rimuovi dai preferiti',
			'playlistsLoadError' => 'Impossibile caricare le playlist',
			'playlistReorderError' => 'Impossibile riordinare la playlist',
			'playlistsEmpty' => 'Nessuna playlist trovata',
			'playlistEmpty' => 'Questa playlist è vuota',
			'playlistNameHint' => 'Nome della playlist',
			'playlistCreated' => ({required Object name}) => 'Playlist \'${name}\' creata',
			'playlistUpdated' => ({required Object name}) => 'Playlist \'${name}\' aggiornata',
			'playlistRemoved' => ({required Object name}) => 'Playlist \'${name}\' rimossa',
			'playlistsRemoved' => ({required Object playlistCount}) => 'Rimosse ${playlistCount} playlist',
			'removeFromPlaylist' => 'Rimuovi dalla playlist',
			'dynamicPlaylistName' => 'Nome della playlist dinamica',
			'dynamicPlaylistCreated' => ({required Object name}) => 'Playlist dinamica \'${name}\' creata',
			'dynamicPlaylistUpdated' => ({required Object name}) => 'Playlist dinamica \'${name}\' aggiornata',
			'dynamicPlaylistRemoved' => ({required Object name}) => 'Playlist dinamica \'${name}\' rimossa',
			'editTags' => 'Modifica tag',
			'editTrackTags' => 'Modifica i tag del brano',
			'tagsLoadError' => 'Impossibile caricare i tag',
			'tagsSaveError' => 'Impossibile salvare i tag',
			'tagsEmpty' => 'Nessun tag trovato',
			'tagName' => 'Nome del tag',
			'selectTracks' => 'Seleziona brani',
			'selectColor' => 'Seleziona colore',
			'allTags' => 'Tutti i tag',
			'anyTag' => 'Qualsiasi tag',
			'tagFilterEmptyResult' => 'Nessun brano corrisponde al filtro attuale',
			'theme' => 'Tema',
			'language' => 'Lingua',
			'loadBatchSize' => 'Dimensione del gruppo di caricamento',
			'loadBatchSizeTooltip' => 'Numero di brani caricati in ogni gruppo. Il caricamento di un nuovo gruppo avviene durante lo scorrimento o quando si apre un elenco di brani.',
			'artworkSize' => ({required Object size}) => '${size}px',
			'maximumArtworkSize' => 'Dimensione massima della copertina',
			'maximumArtworkSizeTooltip' => 'Numero massimo di pixel sul lato più lungo della copertina.',
			'system' => 'Sistema',
			'light' => 'Chiaro',
			'dark' => 'Scuro',
			_ => null,
		};
	}
}
