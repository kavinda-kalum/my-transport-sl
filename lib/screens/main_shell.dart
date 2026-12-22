import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/app_nav_bar.dart';
import 'home_screen.dart';
import 'timetable_screen.dart';

/// Holds the Home and Timetable tabs.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return PopScope(
      // The phone's back button goes from Timetable to Home before leaving.
      canPop: state.tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) state.setTab(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: state.tab,
          children: const [HomeScreen(), TimetableScreen()],
        ),
        bottomNavigationBar:
            AppNavBar(current: state.tab, onSelect: state.setTab),
      ),
    );
  }
}
