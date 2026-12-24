import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_transport_sl/app_state.dart';
import 'package:my_transport_sl/data/bus_service.dart';
import 'package:my_transport_sl/data/timetable.dart';

void main() {
  late AppState state;
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    state = AppState(
      services:
          parseTimetable(File('assets/timetable.json').readAsStringSync()),
      now: 8 * 60,
    );
  });

  List<String> times() => [for (final c in state.matches) c.time];

  test('a place in the other direction turns the timetable round', () {
    expect(state.direction, Direction.kandy);
    state.setSearch(FilterField.origin, 'Kandy');
    expect(state.direction, Direction.mahi);
    state.setSearch(FilterField.destination, 'Siripura');
    expect(times(), ['10:55', '11:30', '16:25']);
  });

  test('every choice offered finds a bus', () {
    state.setSearch(FilterField.origin, 'Colombo');
    for (final field in FilterField.values) {
      for (final key in state.choices(field)) {
        final search = state.search.copyWith(field, key);
        expect(state.services.any(search.matches), isTrue,
            reason: '$field $key');
      }
    }
    expect(state.choices(FilterField.destination), isNot(contains('Kandy')));
  });

  test('changing direction drops the places but keeps the bus name', () {
    state.setSearch(FilterField.operatorName, 'Shanthi Super Service');
    state.setSearch(FilterField.destination, 'Kandy');
    expect(times(), ['07:30']);
    state.setDirection(Direction.mahi);
    expect(times(), ['10:55']);
  });

  test('clear shows every bus from now', () {
    state.setSearch(FilterField.busClass, 'lux');
    state.setFilter(TimeFilter.custom, from: 600);
    state.clearSearch();
    expect(state.matches, hasLength(37));
    expect(state.from, state.now);
  });

  test('a bus to two towns is found under both', () {
    for (final town in ['Ampara', 'Kalmunai']) {
      state.clearSearch();
      state.setSearch(FilterField.destination, town);
      expect(times(), contains('07:05'));
    }
  });
}
