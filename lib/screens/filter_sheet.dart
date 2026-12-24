import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/timetable.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Asks for a time and lists the buses from then on.
Future<void> pickTime(BuildContext context, AppState state) async {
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
    state.setFilter(TimeFilter.custom, from: picked.hour * 60 + picked.minute);
  }
}

/// Opens the timetable filters. The list behind changes with each choice.
Future<void> showFilterSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const FilterSheet(),
    );

class FilterSheet extends StatelessWidget {
  const FilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.strings;
    final found = callsFrom(state.matches, state.from).length;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: SectionTitle(s('filterTitle'))),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: s('close'),
                  icon: const Icon(Icons.close, color: AppColors.muted),
                ),
              ],
            ),
            Text(s.filterNote(state.stop),
                style: textStyle(12, 17, medium, AppColors.muted)),
            const SizedBox(height: 14),
            _Pair(
              _Choice(
                state: state,
                field: FilterField.origin,
                label: s('filterFrom'),
                any: s('anyFrom'),
              ),
              _Choice(
                state: state,
                field: FilterField.destination,
                label: s('filterTo'),
                any: s('anyTo'),
              ),
            ),
            const SizedBox(height: 12),
            _Choice(
              state: state,
              field: FilterField.operatorName,
              label: s('busName'),
              any: s('anyName'),
            ),
            const SizedBox(height: 12),
            _Pair(
              _Choice(
                state: state,
                field: FilterField.busClass,
                label: s('serviceType'),
                any: s('anyType'),
              ),
              _TimeField(state: state),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TapSurface(
                    onTap: state.clearSearch,
                    border: true,
                    radius: 10,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(s('clear'),
                        textAlign: TextAlign.center,
                        style: textStyle(14, 20, bold, AppColors.muted)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TapSurface(
                    onTap: () => Navigator.of(context).pop(),
                    gradient: AppGradients.selected,
                    radius: 10,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    child: Text(s.showBuses(found),
                        textAlign: TextAlign.center,
                        style: textStyle(14, 20, bold, AppColors.onHero)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Two fields side by side.
class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
        ],
      );
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: textStyle(12, 16, bold)),
          const SizedBox(height: 5),
          child,
        ],
      );
}

/// A drop-down list for one filter.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.state,
    required this.field,
    required this.label,
    required this.any,
  });

  final AppState state;
  final FilterField field;
  final String label;
  final String any;

  @override
  Widget build(BuildContext context) {
    final value = state.search[field];
    final options = [
      for (final key in {...state.choices(field), if (value != null) value})
        (key, state.filterLabel(field, key)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));

    Widget text(String text, Color color) => Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle(14, 20, semiBold, color),
        );

    return _Labelled(
      label: label,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(
              color: value == null ? AppColors.border : AppColors.primary),
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String?>(
            value: value,
            isExpanded: true,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            focusColor: Colors.transparent,
            menuMaxHeight: 380,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            icon: const AppIcon('down', size: 16, color: AppColors.muted),
            onChanged: (v) => state.setSearch(field, v),
            items: [
              DropdownMenuItem(value: null, child: text(any, AppColors.muted)),
              for (final (key, name) in options)
                DropdownMenuItem(value: key, child: text(name, AppColors.text)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    return _Labelled(
      label: s('timeAfter'),
      child: SizedBox(
        height: 48,
        child: TapSurface(
          onTap: () => pickTime(context, state),
          border: true,
          radius: 10,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  switch (state.filter) {
                    TimeFilter.now => s('now'),
                    TimeFilter.allDay => s('allDay'),
                    TimeFilter.custom => formatMinutes(state.from),
                  },
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle(14, 20, semiBold),
                ),
              ),
              const AppIcon('clock', size: 16, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
