import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_transport_sl/data/bus_service.dart';
import 'package:my_transport_sl/data/timetable.dart';
import 'package:my_transport_sl/strings.dart';

void main() {
  final services =
      parseTimetable(File('assets/timetable.json').readAsStringSync());

  StopCall call(BusStop stop, Direction direction, String id) =>
      callsAt(services, stop, direction).firstWhere((c) => c.service.id == id);

  test('loads all 134 services', () {
    expect(services, hasLength(134));
    expect(callsAt(services, BusStop.teldeniya, Direction.kandy),
        hasLength(36));
    expect(
        callsAt(services, BusStop.teldeniya, Direction.mahi), hasLength(98));
  });

  test('lists 26 buses to Kandy from 08:00', () {
    final calls = callsAt(services, BusStop.teldeniya, Direction.kandy);
    expect(callsFrom(calls, 8 * 60), hasLength(26));
    expect(busesByTown(calls, 8 * 60).first.next.map((c) => c.time),
        ['08:05', '08:30', '08:45']);
  });

  test('groups buses by town, soonest first', () {
    final toKandy = busesByTown(
        callsAt(services, BusStop.teldeniya, Direction.kandy), 8 * 60);
    expect(toKandy.map((t) => t.town.en), ['Kandy', 'Colombo', 'Trincomalee']);
    // The only Trincomalee bus leaves at 05:30, so the next is tomorrow.
    expect(toKandy.last.next, isEmpty);
    expect(toKandy.last.firstOfDay.time, '05:30');

    final toMahi = busesByTown(
        callsAt(services, BusStop.teldeniya, Direction.mahi), 8 * 60);
    expect(toMahi, hasLength(15));
    // The Ampara / Kalmunai bus counts for both towns.
    final kalmunai = toMahi.firstWhere((t) => t.town.en == 'Kalmunai');
    expect(kalmunai.perDay, 2);
  });

  test('Digana is later towards Kandy and earlier towards Mahiyangana', () {
    final toKandy = call(BusStop.digana, Direction.kandy, 'kandy-09');
    final toMahi = call(BusStop.digana, Direction.mahi, 'mahi-31');
    expect(toKandy.minutes, 8 * 60 + 10 + teldeniyaToDiganaMinutes);
    expect(toMahi.minutes, 8 * 60 + 45 - teldeniyaToDiganaMinutes);
    expect(toKandy.published, isFalse);
  });

  test('Digana times wrap round midnight and stay in order', () {
    final calls = callsAt(services, BusStop.digana, Direction.mahi);
    expect(calls.last.minutes, 24 * 60 + 4 - teldeniyaToDiganaMinutes);
    for (var i = 1; i < calls.length; i++) {
      expect(calls[i].minutes, greaterThanOrEqualTo(calls[i - 1].minutes));
    }
  });

  test('countdown wording', () {
    final s = Strings.of(AppLang.en);
    expect(s.countdown(10), 'In 10 min');
    expect(s.countdown(75), 'In 1h 15m');
    expect(s.countdown(120), 'In 2h');
    expect(s.countdown(0), 'Due now');
    expect(s.countdown(-1), 'Departed');
  });

  test('uses Sri Lanka time', () {
    expect(sriLankaMinutes(DateTime.utc(2026, 1, 1, 20)), 90);
  });
}
