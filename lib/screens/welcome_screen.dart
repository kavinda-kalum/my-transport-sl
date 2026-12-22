import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app_state.dart';
import '../data/bus_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  // The same 2 second timeline as the Figma file, played once.
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).strings;
    final size = MediaQuery.sizeOf(context);
    final heroHeight = math.min(size.width * 447 / 390, size.height * 0.53);
    final english = s.lang == AppLang.en;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: heroHeight, child: _Hero(controller: _controller)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
              child: _Entrance(
                controller: _controller,
                begin: 0.135,
                end: 0.33,
                rise: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s('welcomeLabel'),
                      style: textStyle(
                          11, 15, bold, const Color(0xFF176076), 1.2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s('welcomeTitle'),
                      style: english
                          ? textStyle(
                              41, 44, bold, const Color(0xFF15282E), -1.2)
                          : textStyle(28, 40, bold, const Color(0xFF15282E)),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s('welcomeBody'),
                      style:
                          textStyle(15, 22, medium, const Color(0xFF47575C)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Entrance(
                    controller: _controller,
                    begin: 0.25,
                    end: 0.425,
                    rise: 8,
                    child: TapSurface(
                      onTap: _open,
                      gradient: AppGradients.button,
                      radius: 12,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 13),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s('openTimetable'),
                              style: textStyle(
                                  16, 24, bold, const Color(0xFF082B38)),
                            ),
                          ),
                          const AppIcon('arrow',
                              size: 21, color: Color(0xFF082B38)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Entrance(
                    controller: _controller,
                    begin: 0.295,
                    end: 0.465,
                    child: Text(
                      s('disclaimer'),
                      textAlign: TextAlign.center,
                      style:
                          textStyle(11, 15, medium, const Color(0xFF526368)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).strings;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.welcome),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.welcomeSheen),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s('appName'),
                        style:
                            textStyle(16, 22, bold, const Color(0xFF082B38)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0x6BEFFDFF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s('country'),
                        style: textStyle(
                            10, 13, bold, const Color(0xFF153F4B), 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ClipRect(
                  child: FittedBox(
                    fit: BoxFit.fitWidth,
                    child: SizedBox(
                      width: 390,
                      height: 300,
                      child: _Artwork(controller: controller),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The route line, bus emblem and place names, at the sizes used in Figma.
class _Artwork extends StatelessWidget {
  const _Artwork({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).strings;
    return Stack(
      children: [
        Positioned.fill(
          child: _Entrance(
            controller: controller,
            begin: 0.035,
            end: 0.25,
            fromOpacity: 0.3,
            child: SvgPicture.asset('assets/transit_lines.svg',
                width: 390, height: 300),
          ),
        ),
        Positioned(
          left: 137,
          top: 84,
          child: _Entrance(
            controller: controller,
            begin: 0,
            end: 0.25,
            rise: 12,
            fromScale: 0.91,
            child: Container(
              padding: const EdgeInsets.all(26.4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xE65FC0D6), Color(0xE645B4CE)],
                ),
                borderRadius: BorderRadius.circular(35),
                border: Border.all(color: const Color(0xB3D7FAFF)),
              ),
              child: const AppIcon('bus', size: 61, color: Color(0xFF082B38)),
            ),
          ),
        ),
        Positioned(
          left: 24,
          top: 242,
          child: _Entrance(
            controller: controller,
            begin: 0.095,
            end: 0.255,
            rise: 5,
            child: _PlaceLabel(s.direction(Direction.kandy)),
          ),
        ),
        Positioned(
          right: 44,
          top: 63,
          child: _Entrance(
            controller: controller,
            begin: 0.13,
            end: 0.29,
            rise: 5,
            child: _PlaceLabel(s.direction(Direction.mahi)),
          ),
        ),
      ],
    );
  }
}

class _PlaceLabel extends StatelessWidget {
  const _PlaceLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xE0EAFDFF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: textStyle(11, 15, semiBold, const Color(0xFF0A4050)),
        ),
      );
}

/// Fades a widget in, and can lift or grow it into place.
class _Entrance extends StatelessWidget {
  const _Entrance({
    required this.controller,
    required this.begin,
    required this.end,
    required this.child,
    this.rise = 0,
    this.fromOpacity = 0,
    this.fromScale = 1,
  });

  final AnimationController controller;
  final double begin;
  final double end;
  final double rise;
  final double fromOpacity;
  final double fromScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curve = Interval(begin, end, curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final t = curve.transform(controller.value);
        return Opacity(
          opacity: fromOpacity + (1 - fromOpacity) * t,
          child: Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: Transform.scale(
              scale: fromScale + (1 - fromScale) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
