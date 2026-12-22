enum AppLang { en, si, ta }

/// The two directions a bus can travel. The names match "direction" in
/// assets/timetable.json.
enum Direction { kandy, mahi }

enum BusStop { teldeniya, digana }

/// One piece of text in all three languages.
class LocalText {
  const LocalText(this.en, this.si, this.ta);

  factory LocalText.fromJson(Map<String, dynamic> json) => LocalText(
        json['en'] as String,
        json['si'] as String,
        json['ta'] as String,
      );

  final String en;
  final String si;
  final String ta;

  /// Splits "Ampara / Kalmunai" into one entry for each town.
  List<LocalText> get towns {
    final e = en.split(' / ');
    final s = si.split(' / ');
    final t = ta.split(' / ');
    if (e.length != s.length || e.length != t.length) return [this];
    return [for (var i = 0; i < e.length; i++) LocalText(e[i], s[i], t[i])];
  }

  String of(AppLang lang) => switch (lang) {
        AppLang.en => en,
        AppLang.si => si,
        AppLang.ta => ta,
      };
}

/// One bus from the timetable. [minutes] is its time at Teldeniya, counted
/// from midnight.
class BusService {
  const BusService({
    required this.id,
    required this.direction,
    required this.minutes,
    required this.published,
    required this.busClass,
    required this.origin,
    required this.destination,
    required this.operatorName,
    required this.stopsAtDigana,
  });

  factory BusService.fromJson(Map<String, dynamic> json) {
    final parts = (json['time'] as String).split(':');
    final from = json['from'] as Map<String, dynamic>?;
    final operatorJson = json['operator'] as Map<String, dynamic>?;
    return BusService(
      id: json['id'] as String,
      direction: Direction.values.byName(json['direction'] as String),
      minutes: int.parse(parts[0]) * 60 + int.parse(parts[1]),
      published: json['published'] as bool,
      busClass: json['class'] as String,
      origin: from == null ? null : LocalText.fromJson(from),
      destination: LocalText.fromJson(json['to'] as Map<String, dynamic>),
      operatorName:
          operatorJson == null ? null : LocalText.fromJson(operatorJson),
      stopsAtDigana: json['stopsAtDigana'] as bool? ?? true,
    );
  }

  final String id;
  final Direction direction;
  final int minutes;
  final bool published;

  /// lux, semi, norm or ctb.
  final String busClass;
  final LocalText? origin;
  final LocalText destination;
  final LocalText? operatorName;
  final bool stopsAtDigana;
}
