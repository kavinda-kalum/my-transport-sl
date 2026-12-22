import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
import 'common.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.current, required this.onSelect});

  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).strings;
    final tabs = [('home', s('home')), ('list', s('timetable'))];
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(gradient: AppGradients.track),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Row(
            children: [
              for (final (i, tab) in tabs.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _tab(tab.$1, tab.$2, i)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(String icon, String label, int index) {
    final on = index == current;
    return TapSurface(
      onTap: () => onSelect(index),
      selected: on,
      gradient: on ? AppGradients.selected : null,
      radius: 12,
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 21, color: on ? AppColors.text : AppColors.muted),
          const SizedBox(height: 3),
          Text(
            label,
            style: on
                ? textStyle(11, 14, bold)
                : textStyle(11, 14, medium, AppColors.muted),
          ),
        ],
      ),
    );
  }
}
