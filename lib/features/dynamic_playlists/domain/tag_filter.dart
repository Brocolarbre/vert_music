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

  bool matches(Iterable<String> trackTags) {
    if (tags.isEmpty) {
      return true;
    }

    final trackTagsSet = trackTags.toSet();

    switch (mode) {
      case TagMatchMode.all:
        return tags.every(trackTagsSet.contains);
      case TagMatchMode.any:
        return tags.any(trackTagsSet.contains);
    }
  }
}