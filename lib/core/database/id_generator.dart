import 'package:uuid/uuid.dart';

abstract final class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String generate() => _uuid.v4();
}