import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/bus_service.dart';
import '../data/timetable.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.strings;

    return Column(
      children: [
        TopBar(
          title: s('appName'),
          leading: const Padding(
            padding: EdgeInsets.only(right: 12),
            child: _BusMark(),
          ),
          trailing: const _LanguageMenu(),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: TwoWaySwitch<BusStop>(
            options: BusStop.values,
            value: state.stop,
            label: s.stop,
            onChanged: state.setStop,
          ),
        ),
        Expanded(
          child: ListView(
            primary: false,
            padding: EdgeInsets.zero,
            children: [
              _StopHero(state: state),
              for (final d in Direction.values)
                _DirectionSection(key: ValueKey(d), direction: d),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: NoticeCard(
                  title: s('timetableOnly'),
                  lines: [
                    s('timetableOnlyBody'),
                    if (state.stop == BusStop.digana) s.diganaNote,
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BusMark extends StatelessWidget {
  const _BusMark();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: const Color(0xFFE2F3F7),
          borderRadius: BorderRadius.circular(9),
        ),
        child: const AppIcon('bus', size: 19),
      );
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu();

  static const _names = {
    AppLang.en: 'English',
    AppLang.si: 'සිංහල',
    AppLang.ta: 'தமிழ்',
  };
  static const _short = {
    AppLang.en: 'EN',
    AppLang.si: 'සිං',
    AppLang.ta: 'தமி',
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return PopupMenuButton<AppLang>(
      tooltip: state.strings('language'),
      initialValue: state.lang,
      onSelected: state.setLang,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final lang in AppLang.values)
          PopupMenuItem(value: lang, child: Text(_names[lang]!)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.only(left: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon('globe', size: 16),
            const SizedBox(width: 6),
            Text(_short[state.lang]!, style: textStyle(12, 16, bold)),
            const SizedBox(width: 6),
            const AppIcon('down', size: 12),
          ],
        ),
      ),
    );
  }
}

/// The stop's name, the time now and the number of buses.
class _StopHero extends StatelessWidget {
  const _StopHero({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    final total = Direction.values
        .fold(0, (sum, d) => sum + state.calls(d).length);
    return HeroPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.stopTitle(state.stop),
            style: textStyle(24, 32, bold, AppColors.heroTitle),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const AppIcon('clock', color: AppColors.onHero),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${formatMinutes(state.now)} ${s('slTime')} · ${s.services(total)}',
                  style: textStyle(12, 16, semiBold, AppColors.onHero),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          gradient: AppGradients.notice,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(text, style: textStyle(10, 13, bold, AppColors.notice)),
      );
}

/// One direction, with a heading that opens and closes its list of towns.
class _DirectionSection extends StatefulWidget {
  const _DirectionSection({super.key, required this.direction});

  final Direction direction;

  @override
  State<_DirectionSection> createState() => _DirectionSectionState();
}

class _DirectionSectionState extends State<_DirectionSection> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.strings;
    final calls = state.calls(widget.direction);
    final towns = busesByTown(calls, state.now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: Colors.white,
          child: Semantics(
            expanded: _open,
            child: TapSurface(
              onTap: () => setState(() => _open = !_open),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.towards(widget.direction),
                            style: textStyle(18, 24, bold)),
                        const SizedBox(height: 2),
                        Text(
                          s.services(calls.length),
                          style: textStyle(12, 16, medium, AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Label(s('estArrivals')),
                  const SizedBox(width: 12),
                  RotatedBox(
                    quarterTurns: _open ? 2 : 0,
                    child: const AppIcon('down', size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
        const RowDivider(),
        if (_open)
          for (final town in towns) ...[
            _TownRow(
              buses: town,
              now: state.now,
              strings: s,
              onAllTimes: () => state.openTimetable(
                towards: widget.direction,
                town: town.town,
              ),
            ),
            const RowDivider(),
          ],
      ],
    );
  }
}

/// A town on the left, and its next three buses on the right.
class _TownRow extends StatelessWidget {
  const _TownRow({
    required this.buses,
    required this.now,
    required this.strings,
    required this.onAllTimes,
  });

  final TownBuses buses;
  final int now;
  final Strings strings;
  final VoidCallback onAllTimes;

  @override
  Widget build(BuildContext context) {
    final gone = buses.next.isEmpty;
    final shown = gone ? [buses.firstOfDay] : buses.next;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.chipText,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // Shrinks a long name instead of breaking it mid-word.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      buses.town.of(strings.lang),
                      style: textStyle(16, 24, bold, Colors.white),
                    ),
                  ),
                ),
                TapSurface(
                  onTap: onAllTimes,
                  radius: 8,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      const AppIcon('clock', color: AppColors.notice),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          strings('allTimes'),
                          style:
                              textStyle(12, 16, semiBold, AppColors.notice),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 44,
                margin: const EdgeInsets.only(top: 6),
                color: const Color(0xFFCDDFE2),
              ),
            Expanded(
              child: i < shown.length
                  ? _Arrival(
                      call: shown[i],
                      now: now,
                      strings: strings,
                      tomorrow: gone,
                    )
                  : const _NoArrival(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Filled when there are fewer than three buses left.
class _NoArrival extends StatelessWidget {
  const _NoArrival();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            '--',
            textAlign: TextAlign.center,
            style: textStyle(15, 24, medium, AppColors.muted),
          ),
        ),
      );
}

const _classColors = {
  'lux': Color(0xFFE08A1E),
  'semi': Color(0xFF7A5AC2),
  'norm': Color(0xFF3FA34D),
  'ctb': Color(0xFFD13F3F),
};

/// The wait, time, bus type and bus name. Tapping it opens that bus.
class _Arrival extends StatelessWidget {
  const _Arrival({
    required this.call,
    required this.now,
    required this.strings,
    required this.tomorrow,
  });

  final StopCall call;
  final int now;
  final Strings strings;
  final bool tomorrow;

  /// Writes the numbers large and the units small: "36" then "min".
  List<TextSpan> _countdown() {
    final text =
        tomorrow ? strings('tomorrow') : strings.wait(call.minutes - now);
    if (!text.contains(RegExp(r'\d'))) {
      return [
        TextSpan(
            text: text, style: textStyle(13, 26, bold, AppColors.chipText)),
      ];
    }
    return [
      for (final part in RegExp(r'\d+|\D+').allMatches(text))
        TextSpan(
          text: part[0],
          style: part[0]!.startsWith(RegExp(r'\d'))
              ? textStyle(21, 26, bold, AppColors.chipText)
              : textStyle(11, 26, semiBold, AppColors.muted),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => TapSurface(
        onTap: () => openDetails(context, call, tomorrow: tomorrow),
        radius: 8,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          children: [
            // Fixed heights keep the three buses level when text shrinks.
            SizedBox(
              height: 27,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(TextSpan(children: _countdown())),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon('bus', size: 14, color: AppColors.muted),
                  const SizedBox(width: 3),
                  Text(call.time, style: textStyle(12, 17, semiBold)),
                ],
              ),
            ),
            Container(
              width: 40,
              height: 3,
              margin: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                color: _classColors[call.service.busClass],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(
              height: 16,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  strings.busClass(call.service.busClass),
                  style: textStyle(11, 15, medium, AppColors.muted),
                ),
              ),
            ),
            if (call.service.operatorName case final name?)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  name.of(strings.lang),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textStyle(11, 14, semiBold, AppColors.notice),
                ),
              ),
          ],
        ),
      );
}
