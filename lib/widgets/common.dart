import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme.dart';

/// An icon exported from the Figma file.
class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {super.key, this.size = 15, this.color});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/icons/$name.svg',
        width: size,
        height: size,
        colorFilter:
            ColorFilter.mode(color ?? AppColors.text, BlendMode.srcIn),
      );
}

/// A rounded, tappable surface with a gradient or plain background.
class TapSurface extends StatelessWidget {
  const TapSurface({
    super.key,
    required this.child,
    required this.onTap,
    this.gradient,
    this.radius = 0,
    this.border = false,
    this.padding = EdgeInsets.zero,
    this.selected,
  });

  final Widget child;
  final VoidCallback onTap;
  final Gradient? gradient;
  final double radius;
  final bool border;
  final EdgeInsets padding;

  /// Set this for tabs and filters, so screen readers say which one is on.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: corners,
            border: border ? Border.all(color: AppColors.border) : null,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: corners,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// The white or blue bar at the top of a screen, below the phone's status bar.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.gradient,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: gradient == null ? Colors.white : null,
          gradient: gradient,
        ),
        child: SafeArea(
          bottom: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              // The back button's 48 px touch area reaches into the margin.
              padding: EdgeInsets.only(
                  left: leading is BackArrow ? 7 : 20, right: 20),
              child: Row(
                children: [
                  if (leading != null) leading!,
                  Expanded(
                    child: Text(title, style: textStyle(18, 23, bold)),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          ),
        ),
      );
}

/// Back button with a 48 px touch area.
class BackArrow extends StatelessWidget {
  const BackArrow({super.key, required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: label,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        icon: const AppIcon('back', size: 22),
      );
}

/// The blue panel on the home and details screens.
class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.hero),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.heroSheen),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: child,
            ),
          ),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: textStyle(19, 25, bold)),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      );
}

/// A white card with a border. Used for lists and details.
class WhiteCard extends StatelessWidget {
  const WhiteCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        child: SizedBox(
          width: double.infinity,
          child: Padding(padding: padding, child: child),
        ),
      );
}

class RowDivider extends StatelessWidget {
  const RowDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.border);
}

/// The pale blue information box.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          gradient: AppGradients.notice,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppIcon('info', size: 17, color: AppColors.notice),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: textStyle(12, 16, bold, AppColors.notice)),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(line,
                          style: textStyle(11, 15, medium, AppColors.notice)),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// A filled dot for a published time, or a ring for an estimated one.
class TimeDot extends StatelessWidget {
  const TimeDot({super.key, required this.published, required this.label});

  final bool published;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: published ? AppColors.text : Colors.white,
            border: Border.all(color: AppColors.text),
          ),
        ),
      );
}

/// Two choices side by side, such as Kandy and Mahiyangana.
class TwoWaySwitch<T> extends StatelessWidget {
  const TwoWaySwitch({
    super.key,
    required this.options,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final List<T> options;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          gradient: AppGradients.track,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (final (i, option) in options.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: TapSurface(
                  onTap: () => onChanged(option),
                  selected: option == value,
                  gradient: option == value ? AppGradients.selected : null,
                  radius: 8,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  child: Text(
                    label(option),
                    textAlign: TextAlign.center,
                    style: option == value
                        ? textStyle(13, 17, bold)
                        : textStyle(13, 17, semiBold, AppColors.muted),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}
