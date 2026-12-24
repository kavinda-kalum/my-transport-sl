import 'dart:convert';

import 'bus_service.dart';

/// Estimated bus travel time between Teldeniya and Digana.
/// Change this one number to correct every Digana time.
const int teldeniyaToDiganaMinutes = 15;

const int _day = 24 * 60;

/// A bus at one stop, with the time it is due there.
class StopCall {
  const StopCall({
    required this.service,
    required this.stop,
    required this.minutes,
    required this.published,
  });

  final BusService service;
  final BusStop stop;
  final int minutes;

  /// False for every Digana time, because those are worked out.
  final bool published;

  String get time => formatMinutes(minutes);
}

List<BusService> parseTimetable(String json) => (jsonDecode(json) as List)
    .map((e) => BusService.fromJson(e as Map<String, dynamic>))
    .toList();

/// The time a bus is due at [stop].
///
/// A bus to Kandy passes Teldeniya first, so Digana is later. A bus to
/// Mahiyangana passes Digana first, so Digana is earlier. The result wraps
/// round midnight: 00:04 at Teldeniya is 23:49 at Digana.
int minutesAt(BusService service, BusStop stop) {
  if (stop == BusStop.teldeniya) return service.minutes;
  final offset = service.direction == Direction.kandy
      ? teldeniyaToDiganaMinutes
      : -teldeniyaToDiganaMinutes;
  return (service.minutes + offset) % _day;
}

/// Every bus at [stop] in one direction, in time order.
List<StopCall> callsAt(
  List<BusService> services,
  BusStop stop,
  Direction direction,
) {
  final calls = [
    for (final s in services)
      if (s.direction == direction &&
          (stop == BusStop.teldeniya || s.stopsAtDigana))
        StopCall(
          service: s,
          stop: stop,
          minutes: minutesAt(s, stop),
          published: stop == BusStop.teldeniya && s.published,
        ),
  ];
  calls.sort((a, b) => a.minutes.compareTo(b.minutes));
  return calls;
}

List<StopCall> callsFrom(List<StopCall> calls, int from) =>
    calls.where((c) => c.minutes >= from).toList();

/// The parts of a bus that passengers can filter by.
enum FilterField { origin, destination, operatorName, busClass }

/// The filters chosen on the timetable screen. Places and bus names are kept
/// by their English text, so they stay chosen when the language changes.
class BusFilter {
  const BusFilter([this.values = const {}]);

  final Map<FilterField, String> values;

  bool get isEmpty => values.isEmpty;

  String? operator [](FilterField field) => values[field];

  /// A copy with [field] changed, or removed when [value] is null.
  BusFilter copyWith(FilterField field, String? value) => BusFilter({
        for (final e in values.entries)
          if (e.key != field) e.key: e.value,
        if (value != null) field: value,
      });

  bool matches(BusService service) => values.entries
      .every((e) => filterKeys(service, e.key).contains(e.value));
}

/// What [service] can be found under in [field]. A bus to "Ampara / Kalmunai"
/// has two destinations, and a bus with no known name has none.
List<String> filterKeys(BusService service, FilterField field) =>
    switch (field) {
      FilterField.busClass => [service.busClass],
      _ => [for (final t in filterTexts(service, field)) t.en],
    };

List<LocalText> filterTexts(BusService service, FilterField field) =>
    switch (field) {
      FilterField.origin => service.origin?.towns ?? const [],
      FilterField.destination => service.destination.towns,
      FilterField.operatorName => [
          if (service.operatorName case final name?) name,
        ],
      FilterField.busClass => const [],
    };

/// The buses that end at one town.
class TownBuses {
  const TownBuses({
    required this.town,
    required this.next,
    required this.firstOfDay,
    required this.perDay,
  });

  final LocalText town;

  /// Buses still to come today. Three at most, and empty after the last one.
  final List<StopCall> next;

  /// The first bus of the day, shown as tomorrow's bus when [next] is empty.
  final StopCall firstOfDay;
  final int perDay;
}

/// Groups [calls] by the town each bus goes to, with the soonest town first.
/// Towns with no more buses today come last.
List<TownBuses> busesByTown(List<StopCall> calls, int now) {
  final names = <String, LocalText>{};
  final groups = <String, List<StopCall>>{};
  for (final call in calls) {
    for (final town in call.service.destination.towns) {
      names[town.en] = town;
      groups.putIfAbsent(town.en, () => []).add(call);
    }
  }

  final towns = [
    for (final entry in groups.entries)
      TownBuses(
        town: names[entry.key]!,
        next: callsFrom(entry.value, now).take(3).toList(),
        firstOfDay: entry.value.first,
        perDay: entry.value.length,
      ),
  ];

  int wait(TownBuses t) =>
      t.next.isEmpty ? _day + t.firstOfDay.minutes : t.next.first.minutes;
  towns.sort((a, b) {
    final byTime = wait(a).compareTo(wait(b));
    return byTime != 0 ? byTime : a.town.en.compareTo(b.town.en);
  });
  return towns;
}

String formatMinutes(int minutes) {
  final h = (minutes ~/ 60).toString().padLeft(2, '0');
  final m = (minutes % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

/// Minutes since midnight in Sri Lanka (UTC+05:30), whatever time zone the
/// phone is set to.
int sriLankaMinutes([DateTime? at]) {
  final t = (at ?? DateTime.now())
      .toUtc()
      .add(const Duration(hours: 5, minutes: 30));
  return t.hour * 60 + t.minute;
}
