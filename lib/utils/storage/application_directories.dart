import 'package:path_provider/path_provider.dart';

enum ApplicationDirectory {
  documents,
  support,
  cache,
  temporary,
}

class ApplicationDirectories {
  final String documents;
  final String support;
  final String cache;
  final String temporary;

  const ApplicationDirectories._({
    required this.documents,
    required this.support,
    required this.cache,
    required this.temporary,
  });

  static Future<ApplicationDirectories> load() async {
    return ApplicationDirectories._(
      documents: (await getApplicationDocumentsDirectory()).path,
      support: (await getApplicationSupportDirectory()).path,
      cache: (await getApplicationCacheDirectory()).path,
      temporary: (await getTemporaryDirectory()).path,
    );
  }
}