import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/bus_service.dart';
import 'data/timetable.dart';
import 'strings.dart';

enum TimeFilter { now, allDay, custom }

/// Everything the screens share: the timetable, the clock and the choices the
/// passenger has made.
class AppState extends ChangeNotifier {
  AppState({required this.services, int? now}) : now = now ?? sriLankaMinutes();

  final List<BusService> services;

  int now;
  BusStop stop = BusStop.teldeniya;
  Direction direction = Direction.kandy;
  TimeFilter filter = TimeFilter.now;
  int? customFrom;

  /// What the timetable is filtered by. Empty lists every bus.
  BusFilter search = const BusFilter();
  AppLang lang = AppLang.en;
  int tab = 0;

  Timer? _timer;

  Strings get strings => Strings.of(lang);

  /// The earliest time shown on the timetable screen.
  int get from => switch (filter) {
        TimeFilter.now => now,
        TimeFilter.allDay => 0,
        TimeFilter.custom => customFrom ?? now,
      };

  List<StopCall> calls(Direction d) => callsAt(services, stop, d);

  /// The buses in the current direction that match [search].
  List<StopCall> get matches => [
        for (final c in calls(direction))
          if (search.matches(c.service)) c,
      ];

  /// The choices for [field] that still find a bus with the other filters on.
  /// Both directions count, because a place can be in either one.
  Set<String> choices(FilterField field) {
    final others = search.copyWith(field, null);
    return {
      for (final d in Direction.values)
        for (final c in calls(d))
          if (others.matches(c.service)) ...filterKeys(c.service, field),
    };
  }

  /// A filter value in the current language.
  String filterLabel(FilterField field, String key) {
    if (field == FilterField.busClass) return strings.busClass(key);
    for (final service in services) {
      for (final text in filterTexts(service, field)) {
        if (text.en == key) return text.of(lang);
      }
    }
    return key;
  }

  /// Keeps the clock and countdowns up to date.
  void startClock() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      final next = sriLankaMinutes();
      if (next != now) {
        now = next;
        notifyListeners();
      }
    });
  }

  /// Restores the language and stop from the last visit.
  Future<void> loadChoices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLang = prefs.getString('lang');
      final savedStop = prefs.getString('stop');
      lang = AppLang.values.asNameMap()[savedLang] ?? lang;
      stop = BusStop.values.asNameMap()[savedStop] ?? stop;
    } catch (_) {
      // Saved choices are a convenience. The app works without them.
    }
  }

  Future<void> _save(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {
      // As above.
    }
  }

  void setLang(AppLang value) {
    lang = value;
    notifyListeners();
    unawaited(_save('lang', value.name));
  }

  void setStop(BusStop value) {
    stop = value;
    notifyListeners();
    unawaited(_save('stop', value.name));
  }

  void setDirection(Direction value) {
    if (value == direction) return;
    direction = value;
    // Places belong to one direction. The bus name and type can stay.
    search = search
        .copyWith(FilterField.origin, null)
        .copyWith(FilterField.destination, null);
    if (matches.isEmpty) search = const BusFilter();
    notifyListeners();
  }

  void setFilter(TimeFilter value, {int? from}) {
    filter = value;
    if (from != null) customFrom = from;
    notifyListeners();
  }

  /// Changes one filter. Turns to the other direction when only that one has
  /// matching buses, such as for a bus from Kandy.
  void setSearch(FilterField field, String? value) {
    search = search.copyWith(field, value);
    if (matches.isEmpty) {
      final other = direction == Direction.kandy
          ? Direction.mahi
          : Direction.kandy;
      if (calls(other).any((c) => search.matches(c.service))) {
        direction = other;
      }
    }
    notifyListeners();
  }

  void clearSearch() {
    search = const BusFilter();
    filter = TimeFilter.now;
    customFrom = null;
    notifyListeners();
  }

  void setTab(int value) {
    tab = value;
    search = const BusFilter();
    notifyListeners();
  }

  /// Opens the timetable. With a [town], shows its buses for the whole day.
  void openTimetable({Direction? towards, LocalText? town}) {
    if (towards != null) direction = towards;
    search = town == null
        ? const BusFilter()
        : BusFilter({FilterField.destination: town.en});
    if (town != null) filter = TimeFilter.allDay;
    tab = 1;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Gives every screen access to [AppState] and rebuilds it on changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
