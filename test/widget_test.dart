import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:my_transport_sl/app_state.dart';
import 'package:my_transport_sl/data/timetable.dart';
import 'package:my_transport_sl/main.dart';
import 'package:my_transport_sl/screens/home_screen.dart';
import 'package:my_transport_sl/widgets/service_row.dart';

void main() {
  testWidgets('countdown chip shows its text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: CountdownChip(text: 'In 10 min'))),
      ),
    );
    expect(find.text('In 10 min'), findsOneWidget);
  });

  testWidgets('opens on Home', (tester) async {
    final state = AppState(
      services:
          parseTimetable(File('assets/timetable.json').readAsStringSync()),
      now: 8 * 60,
    );
    await tester.pumpWidget(MyTransportApp(state: state));
    await tester.pump();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Teldeniya Bus Stop'), findsOneWidget);
  });

  testWidgets('shows bus names on Home and in the details', (tester) async {
    final state = AppState(
      services:
          parseTimetable(File('assets/timetable.json').readAsStringSync()),
      now: 21 * 60,
    );
    await tester.pumpWidget(MyTransportApp(state: state));
    await tester.pump();
    expect(find.text('Shanumi Super Line'), findsOneWidget);

    await tester.tap(find.text('Shanumi Super Line'));
    await tester.pumpAndSettle();
    expect(find.text('Service details'), findsOneWidget);
    expect(find.text('Shanumi Super Line'), findsOneWidget);
  });
}
