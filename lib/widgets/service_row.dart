import 'package:flutter/material.dart';

import '../data/timetable.dart';
import '../strings.dart';
import '../theme.dart';
import 'common.dart';

/// "In 10 min" with the bus icon.
class CountdownChip extends StatelessWidget {
  const CountdownChip({super.key, required this.text, this.large = false});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) => Container(
        padding: large
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 5)
            : const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: large ? const Color(0xFFCEF0F7) : AppColors.chip,
          borderRadius: BorderRadius.circular(large ? 8 : 5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon('bus', size: large ? 17 : 13, color: AppColors.chipText),
            SizedBox(width: large ? 5 : 3),
            Text(
              text,
              style: large
                  ? textStyle(13, 18, bold, AppColors.chipText)
                  : textStyle(11, 14, semiBold, AppColors.chipText),
            ),
          ],
        ),
      );
}

/// "Mahiyangana · CTB". Leaves out the origin when it is unknown.
String serviceSubtitle(StopCall call, Strings s) => [
      call.service.origin?.of(s.lang),
      s.busClass(call.service.busClass),
    ].whereType<String>().join(' · ');

/// One bus in the timetable list.
class ServiceRow extends StatelessWidget {
  const ServiceRow({
    super.key,
    required this.call,
    required this.now,
    required this.strings,
    required this.onTap,
    this.highlight = false,
  });

  final StopCall call;
  final int now;
  final Strings strings;
  final VoidCallback onTap;

  /// True for the next bus.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final departed = call.minutes < now;
    return Opacity(
      opacity: departed ? 0.6 : 1,
      child: ColoredBox(
        color: highlight ? const Color(0xFFF1FAFC) : Colors.transparent,
        child: TapSurface(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(call.service.destination.of(strings.lang),
                        style: textStyle(14, 18, bold)),
                    if (call.service.operatorName case final name?)
                      Text(name.of(strings.lang),
                          style:
                              textStyle(12, 16, semiBold, AppColors.notice)),
                    const SizedBox(height: 3),
                    Text(serviceSubtitle(call, strings),
                        style: textStyle(11, 14, medium, AppColors.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TimeDot(
                        published: call.published,
                        label:
                            strings(call.published ? 'published' : 'estimated'),
                      ),
                      const SizedBox(width: 6),
                      Text(call.time, style: textStyle(16, 20, bold)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  CountdownChip(text: strings.countdown(call.minutes - now)),
                ],
              ),
              const SizedBox(width: 8),
              const AppIcon('chevron', color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the last bus of the day has gone.
class NoMoreBuses extends StatelessWidget {
  const NoMoreBuses({super.key, required this.calls, required this.strings});

  final List<StopCall> calls;
  final Strings strings;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings('none'), style: textStyle(13, 18, semiBold)),
            if (calls.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(strings.firstTomorrow(calls.first.time),
                  style: textStyle(12, 16, medium, AppColors.muted)),
            ],
          ],
        ),
      );
}
