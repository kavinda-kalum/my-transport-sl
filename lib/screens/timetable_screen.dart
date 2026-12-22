import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/bus_service.dart';
import '../data/timetable.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/service_row.dart';
import 'details_screen.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.strings;
    final town = state.town;
    final all = [
      for (final c in state.calls(state.direction))
        if (town == null ||
            c.service.destination.towns.any((t) => t.en == town.en))
          c,
    ];
    final shown = callsFrom(all, state.from);
    final nextIndex = shown.indexWhere((c) => c.minutes >= state.now);

    return Column(
      children: [
        TopBar(
          title: s('timetable'),
          gradient: AppGradients.bar,
          leading: BackArrow(
            onPressed: () => state.setTab(0),
            label: s('back'),
          ),
        ),
        _Filters(state: state),
        Expanded(
          child: ListView(
            primary: false,
            // Starts again at the top when the list changes.
            key: ValueKey(
                '${state.stop}${state.direction}${state.filter}${state.customFrom}${town?.en}'),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              SectionTitle(
                s.towards(state.direction),
                trailing: Text(
                  state.filter == TimeFilter.allDay
                      ? s.services(shown.length)
                      : s.countFrom(shown.length, formatMinutes(state.from)),
                  style: textStyle(12, 16, semiBold, AppColors.muted),
                ),
              ),
              const SizedBox(height: 11),
              WhiteCard(
                child: shown.isEmpty
                    ? NoMoreBuses(calls: all, strings: s)
                    : Column(
                        children: [
                          for (final (i, call) in shown.indexed) ...[
                            if (i > 0) const RowDivider(),
                            ServiceRow(
                              call: call,
                              now: state.now,
                              strings: s,
                              highlight: i == nextIndex,
                              onTap: () => openDetails(context, call),
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 11),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  for (final published in [true, false])
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: TimeDot(published: published, label: ''),
                        ),
                        const SizedBox(width: 6),
                        Text(s(published ? 'published' : 'estimated'),
                            style:
                                textStyle(11, 15, semiBold, AppColors.muted)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 11),
              NoticeCard(
                title: s('notLive'),
                lines: [
                  s('notLiveBody'),
                  if (state.stop == BusStop.digana) s.diganaNote,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final AppState state;

  Future<void> _pickTime(BuildContext context) async {
    final start = state.customFrom ?? state.now;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      state.setFilter(TimeFilter.custom,
          from: picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PopupMenuButton<BusStop>(
            tooltip: s('changeStop'),
            initialValue: state.stop,
            onSelected: state.setStop,
            position: PopupMenuPosition.under,
            itemBuilder: (_) => [
              for (final stop in BusStop.values)
                PopupMenuItem(value: stop, child: Text(s.stopTitle(stop))),
            ],
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon('pin', size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(s.stopTitle(state.stop),
                        style: textStyle(15, 20, bold)),
                  ),
                  const SizedBox(width: 6),
                  const AppIcon('down', size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          TwoWaySwitch<Direction>(
            options: Direction.values,
            value: state.direction,
            label: s.direction,
            onChanged: state.setDirection,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              if (state.town != null)
                _FilterChip(
                  label: '${state.town!.of(s.lang)}  ✕',
                  on: true,
                  onTap: state.clearTown,
                ),
              _FilterChip(
                label: s('now'),
                on: state.filter == TimeFilter.now,
                onTap: () => state.setFilter(TimeFilter.now),
              ),
              _FilterChip(
                label: s('allDay'),
                on: state.filter == TimeFilter.allDay,
                onTap: () => state.setFilter(TimeFilter.allDay),
              ),
              _FilterChip(
                label: state.filter == TimeFilter.custom
                    ? s.fromTime(formatMinutes(state.from))
                    : s('pickTime'),
                icon: 'clock',
                on: state.filter == TimeFilter.custom,
                onTap: () => _pickTime(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.on,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final color = on ? AppColors.onHero : AppColors.muted;
    return TapSurface(
      onTap: onTap,
      selected: on,
      gradient: on ? AppGradients.selected : null,
      border: !on,
      radius: 9,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, color: color),
            const SizedBox(width: 6),
          ],
          Text(label, style: textStyle(12, 16, on ? bold : semiBold, color)),
        ],
      ),
    );
  }
}
