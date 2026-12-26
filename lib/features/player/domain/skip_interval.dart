enum SkipType {
  op,
  ed,
  recap,
}

class SkipInterval {
  const SkipInterval({
    required this.type,
    required this.startSeconds,
    required this.endSeconds,
  });

  final SkipType type;
  final double startSeconds;
  final double endSeconds;

  bool contains(double positionSeconds) =>
      positionSeconds >= startSeconds && positionSeconds < (endSeconds - 1.5);
}
