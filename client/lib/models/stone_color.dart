enum StoneColor { black, white }

extension StoneColorExt on StoneColor {
  String get apiValue => this == StoneColor.black ? 'B' : 'W';
  static StoneColor fromApi(String v) => v == 'B' ? StoneColor.black : StoneColor.white;
}
