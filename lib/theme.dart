import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF149CC2);
  static const background = Color(0xFFF7F7F3);
  static const border = Color(0xFFE1E3DC);
  static const text = Color(0xFF202326);
  static const muted = Color(0xFF555E61);
  static const onHero = Color(0xFF0C3241);
  static const heroTitle = Color(0xFF0A2632);
  static const chip = Color(0xFFDDF4F8);
  static const chipText = Color(0xFF134A5B);
  static const notice = Color(0xFF24506A);
}

/// Gradients converted from the Figma file.
class AppGradients {
  static const hero = LinearGradient(
    begin: Alignment(-0.66, -1.71),
    end: Alignment(0.66, 1.71),
    colors: [Color(0xFF7BDAEB), Color(0xFF149CC2), Color(0xFF117C9F)],
    stops: [0.146, 0.520, 0.959],
  );

  static const heroSheen = LinearGradient(
    begin: Alignment(-0.19, 1.54),
    end: Alignment(0.19, -1.54),
    colors: [
      Color(0x00D7FCFF),
      Color(0x59D7FCFF),
      Color(0x21D7FCFF),
      Color(0x00D7FCFF),
    ],
    stops: [0.475, 0.626, 0.734, 0.906],
  );

  static const welcome = LinearGradient(
    begin: Alignment(-1.24, -0.647),
    end: Alignment(1.24, 0.647),
    colors: [
      Color(0xFFD9F8FB),
      Color(0xFF91DCE9),
      Color(0xFF149CC2),
      Color(0xFF0D6B89),
    ],
    stops: [0.156, 0.352, 0.641, 0.938],
  );

  static const welcomeSheen = LinearGradient(
    begin: Alignment(-1.05, 0.96),
    end: Alignment(1.05, -0.96),
    colors: [Color(0x00E7FFFF), Color(0x75E7FFFF), Color(0x00E7FFFF)],
    stops: [0.475, 0.631, 0.801],
  );

  static const bar = LinearGradient(
    colors: [Color(0xFF91DDEA), Color(0xFF5BBED5), Color(0xFF149CC2)],
    stops: [0, 0.55, 1],
  );

  static const selected = LinearGradient(
    begin: Alignment(-0.06, -1.5),
    end: Alignment(0.06, 1.5),
    colors: [
      Color(0xE8F4FEFF),
      Color(0xB8B2E7F2),
      Color(0x7878CADE),
      Color(0x4A149CC2),
    ],
    stops: [0.09, 0.31, 0.56, 0.86],
  );

  static const track = LinearGradient(
    colors: [Color(0xFFE8F7FA), Color(0xFFFAFDFD), Color(0xFFE7F5F8)],
    stops: [0, 0.57, 1],
  );

  static const card = LinearGradient(
    begin: Alignment(-0.06, -1.5),
    end: Alignment(0.06, 1.5),
    colors: [Color(0x30FFFFFF), Color(0x29F2FBFC), Color(0x14149CC2)],
    stops: [0.09, 0.45, 0.86],
  );

  static const notice =
      LinearGradient(colors: [Color(0xFFDDF2F6), Color(0xFFEBF8FA)]);

  static const button = LinearGradient(
    begin: Alignment(-0.06, -1.5),
    end: Alignment(0.06, 1.5),
    colors: [Color(0xFF86DAEA), Color(0xFF59C4D9), Color(0xFF2AABC9)],
    stops: [0.08, 0.43, 0.87],
  );
}

/// Short way to write a text style. [height] is the line height in pixels.
TextStyle textStyle(
  double size,
  double height,
  FontWeight weight, [
  Color color = AppColors.text,
  double spacing = 0,
]) =>
    TextStyle(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
    );

const medium = FontWeight.w500;
const semiBold = FontWeight.w600;
const bold = FontWeight.w700;

final appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Inter',
  fontFamilyFallback: const ['Yaldevi', 'NotoSansTamil'],
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
);
