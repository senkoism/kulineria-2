import 'package:flutter/material.dart';

/// Fixed brand palette and theme-resolved color tokens derived from the Kulineria UI Kit.
class AppColors {
  const AppColors._();

  // Base palette
  static const Color black = Color(0xFF000000);
  static const Color flame = Color(0xFFDE602A);
  static const Color walnut = Color(0xFF724319);
  static const Color porcelain = Color(0xFFFAF9F6);

  // Dark mode additions
  static const Color char = Color(0xFF1A120C);
  static const Color apricot = Color(0xFFFFB38A);
  static const Color darkMuted = Color(0xFFBFA999);
  static const Color darkLine = Color(0x29FAF9F6);
  static const Color darkSoft = Color(0x1FDE602A);

  // Light mode additions
  static const Color white = Color(0xFFFFFFFF);
  static const Color sand = Color(0xFFEFE3D3);
  static const Color espresso = Color(0xFF2B1B10);
  static const Color lightMuted = Color(0xFF6B5444);
  static const Color lightLine = Color(0x3D724319);
  static const Color lightFlameTint = Color(0x1ADE602A);

  // Semantic colors
  static const Color dangerLight = Color(0xFFB3261E);
  static const Color dangerDark = Color(0xFFFF8A80);
  static const Color starGold = Color(0xFFE08B1F);
  static const Color googleBlue = Color(0xFF4285F4);

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
  }
}

/// Theme extension providing semantic surface, text, and accent tokens to widgets.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.soft,
    required this.text,
    required this.muted,
    required this.line,
    required this.hi,
    required this.onHi,
    required this.alt,
    required this.onAlt,
    required this.navPill,
    required this.navActive,
    required this.danger,
    required this.onDanger,
    required this.star,
  });

  final Color bg;
  final Color surface;
  final Color soft;
  final Color text;
  final Color muted;
  final Color line;
  final Color hi;
  final Color onHi;
  final Color alt;
  final Color onAlt;
  final Color navPill;
  final Color navActive;
  final Color danger;
  final Color onDanger;
  final Color star;

  static const AppPalette light = AppPalette(
    bg: AppColors.porcelain,
    surface: AppColors.white,
    soft: AppColors.sand,
    text: AppColors.espresso,
    muted: AppColors.lightMuted,
    line: AppColors.lightLine,
    hi: AppColors.walnut,
    onHi: AppColors.porcelain,
    alt: AppColors.flame,
    onAlt: AppColors.white,
    navPill: AppColors.lightFlameTint,
    navActive: AppColors.flame,
    danger: AppColors.dangerLight,
    onDanger: AppColors.white,
    star: AppColors.starGold,
  );

  static const AppPalette dark = AppPalette(
    bg: AppColors.black,
    surface: AppColors.char,
    soft: AppColors.darkSoft,
    text: AppColors.porcelain,
    muted: AppColors.darkMuted,
    line: AppColors.darkLine,
    hi: AppColors.flame,
    onHi: AppColors.black,
    alt: AppColors.apricot,
    onAlt: AppColors.black,
    navPill: AppColors.darkSoft,
    navActive: AppColors.flame,
    danger: AppColors.dangerDark,
    onDanger: AppColors.black,
    star: AppColors.apricot,
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? soft,
    Color? text,
    Color? muted,
    Color? line,
    Color? hi,
    Color? onHi,
    Color? alt,
    Color? onAlt,
    Color? navPill,
    Color? navActive,
    Color? danger,
    Color? onDanger,
    Color? star,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      soft: soft ?? this.soft,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      hi: hi ?? this.hi,
      onHi: onHi ?? this.onHi,
      alt: alt ?? this.alt,
      onAlt: onAlt ?? this.onAlt,
      navPill: navPill ?? this.navPill,
      navActive: navActive ?? this.navActive,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      star: star ?? this.star,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      hi: Color.lerp(hi, other.hi, t)!,
      onHi: Color.lerp(onHi, other.onHi, t)!,
      alt: Color.lerp(alt, other.alt, t)!,
      onAlt: Color.lerp(onAlt, other.onAlt, t)!,
      navPill: Color.lerp(navPill, other.navPill, t)!,
      navActive: Color.lerp(navActive, other.navActive, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      star: Color.lerp(star, other.star, t)!,
    );
  }
}
