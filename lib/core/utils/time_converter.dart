abstract final class TimeConverter {
  static String timeToString(int time) {
    Duration duration = Duration(milliseconds: time);

    String hours = duration.inHours.toString().padLeft(2, '0');
    String minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    String seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return duration.inHours == 0 ? '$minutes:$seconds' : '$hours:$minutes:$seconds';
  }
}