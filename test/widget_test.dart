import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
