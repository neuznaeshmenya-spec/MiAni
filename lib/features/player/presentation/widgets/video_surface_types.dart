typedef PositionCallback = void Function(
  double positionSeconds,
  double durationSeconds,
);
typedef SeekRequestController = void Function(double targetSeconds);
