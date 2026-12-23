import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/bus_service.dart';
import '../data/timetable.dart';
import '../theme.dart';
import '../widgets/app_nav_bar.dart';
import '../widgets/common.dart';
import '../widgets/service_row.dart';

/// Set [tomorrow] when today's bus has already gone.
void openDetails(BuildContext context, StopCall call,
    {bool tomorrow = false}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DetailsScreen(call: call, tomorrow: tomorrow),
    ),
  );
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.call, this.tomorrow = false});

  final StopCall call;
  final bool tomorrow;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.strings;
    final service = call.service;
    final origin = service.origin;
    final startsHere =
        origin != null && origin.en == s.stopNameEn(call.stop);
    final subtitle = origin == null ? null : s.from(origin.of(s.lang));
    final busName = service.operatorName?.of(s.lang);

    return Scaffold(
      bottomNavigationBar: AppNavBar(
        current: 1,
        onSelect: (tab) {
          state.setTab(tab);
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
      body: Column(
        children: [
          TopBar(
            title: s('details'),
            leading: BackArrow(
              onPressed: () => Navigator.of(context).pop(),
              label: s('back'),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                HeroPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AppIcon('bus',
                              size: 17, color: AppColors.onHero),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              s.towards(service.direction).toUpperCase(),
                              style: textStyle(
                                  11, 15, bold, AppColors.onHero, 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        service.destination.of(s.lang),
                        style: s.lang == AppLang.en
                            ? textStyle(35, 40, bold)
                            : textStyle(29, 42, bold),
                      ),
                      if (busName != null) ...[
                        const SizedBox(height: 6),
                        Text(busName,
                            style: textStyle(
                                18, 24, bold, AppColors.heroTitle)),
                      ],
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        Text(subtitle,
                            style: textStyle(
                                15, 20, medium, AppColors.onHero)),
                      ],
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0x6BCBF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border:
                              Border.all(color: const Color(0x80D7FAFF)),
                        ),
                        child: Text(
                          s.busClass(service.busClass),
                          style:
                              textStyle(11, 14, bold, AppColors.heroTitle),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 17, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TimeCard(call: call, state: state, tomorrow: tomorrow),
                      const SizedBox(height: 15),
                      SectionTitle(s('route')),
                      const SizedBox(height: 15),
                      WhiteCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 7),
                        child: Column(
                          children: [
                            if (origin != null && !startsHere) ...[
                              _RouteStop(
                                label: s('origin'),
                                name: origin.of(s.lang),
                              ),
                              const RowDivider(),
                            ],
                            _RouteStop(
                              label: startsHere
                                  ? '${s('origin')} · ${s('yourStop')}'
                                  : s('yourStop'),
                              name: s.stopTitle(call.stop),
                              isYourStop: true,
                            ),
                            const RowDivider(),
                            _RouteStop(
                              label: s('destination'),
                              name: service.destination.of(s.lang),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      NoticeCard(
                        title: s('notTracking'),
                        lines: [
                          s(call.published ? 'publishedBody' : 'estimateBody'),
                          if (call.stop == BusStop.digana) s.diganaNote,
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.call,
    required this.state,
    required this.tomorrow,
  });

  final StopCall call;
  final AppState state;
  final bool tomorrow;

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    final kind = s(call.published ? 'published' : 'estimated');
    return WhiteCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIcon('clock', size: 16, color: AppColors.muted),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  s.timeAt(call.stop).toUpperCase(),
                  style: textStyle(11, 15, bold, AppColors.muted, 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(call.time, style: textStyle(32, 38, bold)),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child:
                              TimeDot(published: call.published, label: ''),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(kind,
                              style: textStyle(
                                  11, 15, semiBold, AppColors.muted)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CountdownChip(
                text: tomorrow
                    ? s('tomorrow')
                    : s.countdown(call.minutes - state.now),
                large: true,
              ),
              Text(
                '${s.fromTime(formatMinutes(state.now))} · ${s('slTime')}',
                style: textStyle(11, 15, medium, AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteStop extends StatelessWidget {
  const _RouteStop({
    required this.label,
    required this.name,
    this.isYourStop = false,
  });

  final String label;
  final String name;
  final bool isYourStop;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isYourStop
                    ? const Color(0xFFE2F3F7)
                    : AppColors.background,
              ),
              child: AppIcon(isYourStop ? 'bus' : 'arrow', size: 14),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: textStyle(11, 14, semiBold, AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(name, style: textStyle(14, 18, bold)),
                ],
              ),
            ),
          ],
        ),
      );
}
