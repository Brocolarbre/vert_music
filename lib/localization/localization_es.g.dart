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
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override String get confirm => 'Confirmar';
	@override String get cancel => 'Cancelar';
	@override String get retry => 'Reintentar';
	@override String get search => 'Buscar';
	@override String get select => 'Seleccionar';
	@override String get clear => 'Restablecer';
	@override String get unknownArtist => 'Artista desconocido';
	@override String trackCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		zero: 'Ninguna canción',
		one: '${n} canción',
		other: '${n} canciones',
	);
	@override String get folders => 'Carpetas';
	@override String get tracks => 'Canciones';
	@override String get playlists => 'Listas de reproducción';
	@override String get dynamicPlaylists => 'Listas de reproducción dinámicas';
	@override String get tags => 'Etiquetas';
	@override String get favorites => 'Favoritos';
	@override String get settings => 'Ajustes';
	@override String get searchHint => 'Buscar una canción';
	@override String get searchEmptyResult => 'No se encontraron canciones coincidentes';
	@override String get audioAccessRequired => 'Se requiere acceso al audio';
	@override String get audioAccessDeniedDescription => 'Permite el acceso a los archivos de audio en los ajustes del dispositivo para explorar las canciones.';
	@override String get audioAccessPermanentlyDeniedDescription => 'Vert Music necesita acceder a los archivos de audio para mostrar las canciones.';
	@override String get openSettings => 'Abrir ajustes';
	@override String get userEnabledAccess => 'He permitido el acceso';
	@override String get sortingAlphabeticalAscending => 'Título (A-Z)';
	@override String get sortingAlphabeticalDescending => 'Título (Z-A)';
	@override String get sortingDurationAscending => 'Duración (ascendente)';
	@override String get sortingDurationDescending => 'Duración (descendente)';
	@override String get sortingCustom => 'Orden personalizado';
	@override String get tracksLoadError => 'No se pudieron cargar las canciones';
	@override String get removeTrackError => 'No se pudo eliminar la canción';
	@override String get favoritesLoadError => 'No se pudieron cargar los favoritos';
	@override String get favoritesEmpty => 'No se encontraron canciones favoritas';
	@override String get removeFromFavorites => 'Eliminar de favoritos';
	@override String get playlistsLoadError => 'No se pudieron cargar las listas de reproducción';
	@override String get playlistReorderError => 'No se pudo reordenar la lista de reproducción';
	@override String get playlistsEmpty => 'No se encontraron listas de reproducción';
	@override String get playlistEmpty => 'Esta lista de reproducción está vacía';
	@override String get playlistNameHint => 'Nombre de la lista de reproducción';
	@override String playlistCreated({required Object name}) => 'Lista de reproducción \'${name}\' creada';
	@override String playlistUpdated({required Object name}) => 'Lista de reproducción \'${name}\' actualizada';
	@override String playlistRemoved({required Object name}) => 'Lista de reproducción \'${name}\' eliminada';
	@override String playlistsRemoved({required Object playlistCount}) => 'Se eliminaron ${playlistCount} listas de reproducción';
	@override String get removeFromPlaylist => 'Eliminar de la lista de reproducción';
	@override String get dynamicPlaylistName => 'Nombre de la lista de reproducción dinámica';
	@override String dynamicPlaylistCreated({required Object name}) => 'Lista de reproducción dinámica \'${name}\' creada';
	@override String dynamicPlaylistUpdated({required Object name}) => 'Lista de reproducción dinámica \'${name}\' actualizada';
	@override String dynamicPlaylistRemoved({required Object name}) => 'Lista de reproducción dinámica \'${name}\' eliminada';
	@override String get editTags => 'Editar etiquetas';
	@override String get editTrackTags => 'Editar etiquetas de la canción';
	@override String get tagsLoadError => 'No se pudieron cargar las etiquetas';
	@override String get tagsSaveError => 'No se pudieron guardar las etiquetas';
	@override String get tagsEmpty => 'No se encontraron etiquetas';
	@override String get tagName => 'Nombre de la etiqueta';
	@override String get selectTracks => 'Seleccionar canciones';
	@override String get selectColor => 'Seleccionar color';
	@override String get allTags => 'Todas las etiquetas';
	@override String get anyTag => 'Cualquier etiqueta';
	@override String get tagFilterEmptyResult => 'Ninguna canción coincide con el filtro actual';
	@override String get theme => 'Tema';
	@override String get language => 'Idioma';
	@override String get loadBatchSize => 'Tamaño del lote de carga';
	@override String get loadBatchSizeTooltip => 'Número de canciones que se cargan en cada lote. Se carga un nuevo lote al desplazarse o al abrir una lista de canciones.';
	@override String artworkSize({required Object size}) => '${size}px';
	@override String get maximumArtworkSize => 'Tamaño máximo de la portada';
	@override String get maximumArtworkSizeTooltip => 'Número máximo de píxeles en el lado más largo de la portada.';
	@override String get system => 'Sistema';
	@override String get light => 'Claro';
	@override String get dark => 'Oscuro';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'confirm' => 'Confirmar',
			'cancel' => 'Cancelar',
			'retry' => 'Reintentar',
			'search' => 'Buscar',
			'select' => 'Seleccionar',
			'clear' => 'Restablecer',
			'unknownArtist' => 'Artista desconocido',
			'trackCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, zero: 'Ninguna canción', one: '${n} canción', other: '${n} canciones', ), 
			'folders' => 'Carpetas',
			'tracks' => 'Canciones',
			'playlists' => 'Listas de reproducción',
			'dynamicPlaylists' => 'Listas de reproducción dinámicas',
			'tags' => 'Etiquetas',
			'favorites' => 'Favoritos',
			'settings' => 'Ajustes',
			'searchHint' => 'Buscar una canción',
			'searchEmptyResult' => 'No se encontraron canciones coincidentes',
			'audioAccessRequired' => 'Se requiere acceso al audio',
			'audioAccessDeniedDescription' => 'Permite el acceso a los archivos de audio en los ajustes del dispositivo para explorar las canciones.',
			'audioAccessPermanentlyDeniedDescription' => 'Vert Music necesita acceder a los archivos de audio para mostrar las canciones.',
			'openSettings' => 'Abrir ajustes',
			'userEnabledAccess' => 'He permitido el acceso',
			'sortingAlphabeticalAscending' => 'Título (A-Z)',
			'sortingAlphabeticalDescending' => 'Título (Z-A)',
			'sortingDurationAscending' => 'Duración (ascendente)',
			'sortingDurationDescending' => 'Duración (descendente)',
			'sortingCustom' => 'Orden personalizado',
			'tracksLoadError' => 'No se pudieron cargar las canciones',
			'removeTrackError' => 'No se pudo eliminar la canción',
			'favoritesLoadError' => 'No se pudieron cargar los favoritos',
			'favoritesEmpty' => 'No se encontraron canciones favoritas',
			'removeFromFavorites' => 'Eliminar de favoritos',
			'playlistsLoadError' => 'No se pudieron cargar las listas de reproducción',
			'playlistReorderError' => 'No se pudo reordenar la lista de reproducción',
			'playlistsEmpty' => 'No se encontraron listas de reproducción',
			'playlistEmpty' => 'Esta lista de reproducción está vacía',
			'playlistNameHint' => 'Nombre de la lista de reproducción',
			'playlistCreated' => ({required Object name}) => 'Lista de reproducción \'${name}\' creada',
			'playlistUpdated' => ({required Object name}) => 'Lista de reproducción \'${name}\' actualizada',
			'playlistRemoved' => ({required Object name}) => 'Lista de reproducción \'${name}\' eliminada',
			'playlistsRemoved' => ({required Object playlistCount}) => 'Se eliminaron ${playlistCount} listas de reproducción',
			'removeFromPlaylist' => 'Eliminar de la lista de reproducción',
			'dynamicPlaylistName' => 'Nombre de la lista de reproducción dinámica',
			'dynamicPlaylistCreated' => ({required Object name}) => 'Lista de reproducción dinámica \'${name}\' creada',
			'dynamicPlaylistUpdated' => ({required Object name}) => 'Lista de reproducción dinámica \'${name}\' actualizada',
			'dynamicPlaylistRemoved' => ({required Object name}) => 'Lista de reproducción dinámica \'${name}\' eliminada',
			'editTags' => 'Editar etiquetas',
			'editTrackTags' => 'Editar etiquetas de la canción',
			'tagsLoadError' => 'No se pudieron cargar las etiquetas',
			'tagsSaveError' => 'No se pudieron guardar las etiquetas',
			'tagsEmpty' => 'No se encontraron etiquetas',
			'tagName' => 'Nombre de la etiqueta',
			'selectTracks' => 'Seleccionar canciones',
			'selectColor' => 'Seleccionar color',
			'allTags' => 'Todas las etiquetas',
			'anyTag' => 'Cualquier etiqueta',
			'tagFilterEmptyResult' => 'Ninguna canción coincide con el filtro actual',
			'theme' => 'Tema',
			'language' => 'Idioma',
			'loadBatchSize' => 'Tamaño del lote de carga',
			'loadBatchSizeTooltip' => 'Número de canciones que se cargan en cada lote. Se carga un nuevo lote al desplazarse o al abrir una lista de canciones.',
			'artworkSize' => ({required Object size}) => '${size}px',
			'maximumArtworkSize' => 'Tamaño máximo de la portada',
			'maximumArtworkSizeTooltip' => 'Número máximo de píxeles en el lado más largo de la portada.',
			'system' => 'Sistema',
			'light' => 'Claro',
			'dark' => 'Oscuro',
			_ => null,
		};
	}
}
