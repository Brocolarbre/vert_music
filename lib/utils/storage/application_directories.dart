import 'package:path_provider/path_provider.dart';

enum ApplicationDirectory {
  documents,
  support,
  cache,
  temporary,
}

class ApplicationDirectories {
  static Future<String> getPath(ApplicationDirectory directory) async {
    switch (directory) {
      case ApplicationDirectory.documents:
        return (await getApplicationDocumentsDirectory()).path;
      case ApplicationDirectory.support:
        return (await getApplicationSupportDirectory()).path;
      case ApplicationDirectory.cache:
        return (await getApplicationCacheDirectory()).path;
      case ApplicationDirectory.temporary:
        return (await getTemporaryDirectory()).path;
    }
  }
}