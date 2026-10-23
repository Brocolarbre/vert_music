enum TagMatchMode {
  all,
  any,
}

class TagFilter {
  final Set<String> tags;
  final TagMatchMode mode;

  const TagFilter({
    required this.tags,
    this.mode = TagMatchMode.all,
  });

  bool matches(Iterable<String> trackTagNames) {
    if (tags.isEmpty) {
      return true;
    }

    final trackTags = trackTagNames.toSet();

    switch (mode) {
      case TagMatchMode.all:
        return tags.every(trackTags.contains);
      case TagMatchMode.any:
        return tags.any(trackTags.contains);
    }
  }
}