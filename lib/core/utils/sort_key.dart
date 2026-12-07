import 'package:diacritic/diacritic.dart';

class SortKey {
  static final _spaces = RegExp(r'\s+');

  static String of(String value) {
    if (value.isEmpty) return '';

    return removeDiacritics(value)
        .toLowerCase()
        .trim()
        .replaceAll(_spaces, ' ');
  }
}
