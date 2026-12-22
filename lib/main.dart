import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'data/timetable.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final json = await rootBundle.loadString('assets/timetable.json');
  final state = AppState(services: parseTimetable(json));
  await state.loadChoices();
  state.startClock();
  runApp(MyTransportApp(state: state));
}

class MyTransportApp extends StatelessWidget {
  const MyTransportApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'My Transport.SL',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        // Follows the phone's text size, up to a point the rows can hold.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark
              .copyWith(statusBarColor: Colors.transparent),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.4,
            child: child!,
          ),
        ),
        home: const WelcomeScreen(),
      ),
    );
  }
}
