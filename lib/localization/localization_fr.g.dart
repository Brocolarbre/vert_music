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
class TranslationsFr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override String get confirm => 'Confirmer';
	@override String get cancel => 'Annuler';
	@override String get retry => 'Réessayer';
	@override String get search => 'Rechercher';
	@override String get select => 'Sélectionner';
	@override String get clear => 'Réinitialiser';
	@override String get error => 'Erreur';
	@override String get unknownArtist => 'Artiste inconnu';
	@override String trackCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		zero: 'Aucune piste',
		one: '${n} piste',
		other: '${n} pistes',
	);
	@override String get folders => 'Dossiers';
	@override String get tracks => 'Pistes';
	@override String get playlists => 'Listes de lecture';
	@override String get dynamicPlaylists => 'Listes de lecture dynamiques';
	@override String get tags => 'Étiquettes';
	@override String get favorites => 'Favoris';
	@override String get settings => 'Paramètres';
	@override String get searchHint => 'Rechercher une piste';
	@override String get searchEmptyResult => 'Aucune piste correspondante';
	@override String get audioAccessRequired => 'Accès audio requis';
	@override String get audioAccessDeniedDescription => 'Autoriser l\'accès aux fichiers audio depuis les paramètres de l\'appareil pour parcourir les pistes.';
	@override String get audioAccessPermanentlyDeniedDescription => 'Vert Music a besoin d\'accéder aux fichiers audio pour afficher les pistes.';
	@override String get openSettings => 'Ouvrir les paramètres';
	@override String get userEnabledAccess => 'J\'ai autorisé l\'accès';
	@override String get sortingAlphabeticalAscending => 'Titre (A-Z)';
	@override String get sortingAlphabeticalDescending => 'Titre (Z-A)';
	@override String get sortingDurationAscending => 'Durée (croissante)';
	@override String get sortingDurationDescending => 'Durée (décroissante)';
	@override String get sortingTrackCountAscending => 'Nombre de pistes (croissant)';
	@override String get sortingTrackCountDescending => 'Nombre de pistes (décroissant)';
	@override String get sortingCustom => 'Ordre personnalisé';
	@override String get layoutHorizontal => 'Horizontal';
	@override String get layoutVertical => 'Vertical';
	@override String get tracksLoadError => 'Impossible de charger les pistes';
	@override String get removeTrackError => 'Impossible de retirer la piste';
	@override String get favoritesLoadError => 'Impossible de charger les favoris';
	@override String get favoritesEmpty => 'Aucune piste favorite';
	@override String get removeFromFavorites => 'Retirer des favoris';
	@override String get playlistsLoadError => 'Impossible de charger les listes de lecture';
	@override String get playlistReorderError => 'Impossible de réordonner la liste de lecture';
	@override String get playlistsEmpty => 'Aucune liste de lecture';
	@override String get playlistEmpty => 'Cette liste de lecture est vide';
	@override String get playlistNameHint => 'Nom de la liste de lecture';
	@override String playlistCreated({required Object name}) => 'Liste de lecture \'${name}\' créée';
	@override String playlistUpdated({required Object name}) => 'Liste de lecture \'${name}\' modifiée';
	@override String playlistRemoved({required Object name}) => 'Liste de lecture \'${name}\' supprimée';
	@override String playlistsRemoved({required Object playlistCount}) => 'Supprimé ${playlistCount} listes de lecture';
	@override String get removeFromPlaylist => 'Retirer de la liste de lecture';
	@override String get playlistNameEmptyError => 'Le nom d\'une liste de lecture ne peut pas être vide.';
	@override String get playlistNameTakenError => 'Une liste de lecture avec ce nom existe déjà.';
	@override String get playlistEmptyError => 'Une liste de lecture doit contenir au moins une piste.';
	@override String get dynamicPlaylistName => 'Nom de la liste de lecture dynamique';
	@override String dynamicPlaylistCreated({required Object name}) => 'Liste de lecture dynamique \'${name}\' créée';
	@override String dynamicPlaylistUpdated({required Object name}) => 'Liste de lecture dynamique \'${name}\' modifiée';
	@override String dynamicPlaylistRemoved({required Object name}) => 'Liste de lecture dynamique \'${name}\' supprimée';
	@override String get dynamicPlaylistNameEmptyError => 'Le nom d\'une liste de lecture dynamique ne peut pas être vide.';
	@override String get dynamicPlaylistNameTakenError => 'Une liste de lecture dynamique avec ce nom existe déjà.';
	@override String get editTags => 'Modifier les étiquettes';
	@override String get editTrackTags => 'Modifier les étiquettes de la piste';
	@override String get tagsLoadError => 'Impossible de charger les étiquettes';
	@override String get tagsSaveError => 'Impossible d\'enregistrer les étiquettes';
	@override String get tagsEmpty => 'Aucune étiquette';
	@override String get tagName => 'Nom de l\'étiquette';
	@override String get selectTracks => 'Sélectionner les pistes';
	@override String get selectColor => 'Sélectionner la couleur';
	@override String get allTags => 'Tous';
	@override String get anyTag => 'Au moins un';
	@override String get tagFilterEmptyResult => 'Aucune piste ne correspond au filtre actuel';
	@override String get theme => 'Thème';
	@override String get language => 'Langue';
	@override String get loadBatchSize => 'Taille des groupes de chargement';
	@override String get loadBatchSizeTooltip => 'Nombre de pistes chargées dans chaque groupe. Un chargement par groupe se produit en défilant ou en ouvrant une liste de pistes.';
	@override String artworkSize({required Object size}) => '${size}px';
	@override String get maximumArtworkSize => 'Taille maximale de l\'illustration';
	@override String get maximumArtworkSizeTooltip => 'Nombre maximal de pixels sur le côté le plus long de l\'illustration.';
	@override String get system => 'Système';
	@override String get light => 'Clair';
	@override String get dark => 'Sombre';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'confirm' => 'Confirmer',
			'cancel' => 'Annuler',
			'retry' => 'Réessayer',
			'search' => 'Rechercher',
			'select' => 'Sélectionner',
			'clear' => 'Réinitialiser',
			'error' => 'Erreur',
			'unknownArtist' => 'Artiste inconnu',
			'trackCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, zero: 'Aucune piste', one: '${n} piste', other: '${n} pistes', ), 
			'folders' => 'Dossiers',
			'tracks' => 'Pistes',
			'playlists' => 'Listes de lecture',
			'dynamicPlaylists' => 'Listes de lecture dynamiques',
			'tags' => 'Étiquettes',
			'favorites' => 'Favoris',
			'settings' => 'Paramètres',
			'searchHint' => 'Rechercher une piste',
			'searchEmptyResult' => 'Aucune piste correspondante',
			'audioAccessRequired' => 'Accès audio requis',
			'audioAccessDeniedDescription' => 'Autoriser l\'accès aux fichiers audio depuis les paramètres de l\'appareil pour parcourir les pistes.',
			'audioAccessPermanentlyDeniedDescription' => 'Vert Music a besoin d\'accéder aux fichiers audio pour afficher les pistes.',
			'openSettings' => 'Ouvrir les paramètres',
			'userEnabledAccess' => 'J\'ai autorisé l\'accès',
			'sortingAlphabeticalAscending' => 'Titre (A-Z)',
			'sortingAlphabeticalDescending' => 'Titre (Z-A)',
			'sortingDurationAscending' => 'Durée (croissante)',
			'sortingDurationDescending' => 'Durée (décroissante)',
			'sortingTrackCountAscending' => 'Nombre de pistes (croissant)',
			'sortingTrackCountDescending' => 'Nombre de pistes (décroissant)',
			'sortingCustom' => 'Ordre personnalisé',
			'layoutHorizontal' => 'Horizontal',
			'layoutVertical' => 'Vertical',
			'tracksLoadError' => 'Impossible de charger les pistes',
			'removeTrackError' => 'Impossible de retirer la piste',
			'favoritesLoadError' => 'Impossible de charger les favoris',
			'favoritesEmpty' => 'Aucune piste favorite',
			'removeFromFavorites' => 'Retirer des favoris',
			'playlistsLoadError' => 'Impossible de charger les listes de lecture',
			'playlistReorderError' => 'Impossible de réordonner la liste de lecture',
			'playlistsEmpty' => 'Aucune liste de lecture',
			'playlistEmpty' => 'Cette liste de lecture est vide',
			'playlistNameHint' => 'Nom de la liste de lecture',
			'playlistCreated' => ({required Object name}) => 'Liste de lecture \'${name}\' créée',
			'playlistUpdated' => ({required Object name}) => 'Liste de lecture \'${name}\' modifiée',
			'playlistRemoved' => ({required Object name}) => 'Liste de lecture \'${name}\' supprimée',
			'playlistsRemoved' => ({required Object playlistCount}) => 'Supprimé ${playlistCount} listes de lecture',
			'removeFromPlaylist' => 'Retirer de la liste de lecture',
			'playlistNameEmptyError' => 'Le nom d\'une liste de lecture ne peut pas être vide.',
			'playlistNameTakenError' => 'Une liste de lecture avec ce nom existe déjà.',
			'playlistEmptyError' => 'Une liste de lecture doit contenir au moins une piste.',
			'dynamicPlaylistName' => 'Nom de la liste de lecture dynamique',
			'dynamicPlaylistCreated' => ({required Object name}) => 'Liste de lecture dynamique \'${name}\' créée',
			'dynamicPlaylistUpdated' => ({required Object name}) => 'Liste de lecture dynamique \'${name}\' modifiée',
			'dynamicPlaylistRemoved' => ({required Object name}) => 'Liste de lecture dynamique \'${name}\' supprimée',
			'dynamicPlaylistNameEmptyError' => 'Le nom d\'une liste de lecture dynamique ne peut pas être vide.',
			'dynamicPlaylistNameTakenError' => 'Une liste de lecture dynamique avec ce nom existe déjà.',
			'editTags' => 'Modifier les étiquettes',
			'editTrackTags' => 'Modifier les étiquettes de la piste',
			'tagsLoadError' => 'Impossible de charger les étiquettes',
			'tagsSaveError' => 'Impossible d\'enregistrer les étiquettes',
			'tagsEmpty' => 'Aucune étiquette',
			'tagName' => 'Nom de l\'étiquette',
			'selectTracks' => 'Sélectionner les pistes',
			'selectColor' => 'Sélectionner la couleur',
			'allTags' => 'Tous',
			'anyTag' => 'Au moins un',
			'tagFilterEmptyResult' => 'Aucune piste ne correspond au filtre actuel',
			'theme' => 'Thème',
			'language' => 'Langue',
			'loadBatchSize' => 'Taille des groupes de chargement',
			'loadBatchSizeTooltip' => 'Nombre de pistes chargées dans chaque groupe. Un chargement par groupe se produit en défilant ou en ouvrant une liste de pistes.',
			'artworkSize' => ({required Object size}) => '${size}px',
			'maximumArtworkSize' => 'Taille maximale de l\'illustration',
			'maximumArtworkSizeTooltip' => 'Nombre maximal de pixels sur le côté le plus long de l\'illustration.',
			'system' => 'Système',
			'light' => 'Clair',
			'dark' => 'Sombre',
			_ => null,
		};
	}
}
