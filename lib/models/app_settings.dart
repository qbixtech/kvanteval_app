import 'package:flutter/material.dart';

/// Акцентные палитры, привязанные к фирменным цветам «Кванториума»
/// и концепции «Изумруд Q».
enum AccentPalette {
  mint('Изумруд', Color(0xFF1FC98E)),
  sky('Бренд-синий', Color(0xFF1BAAE3)),
  lime('Лайм', Color(0xFFA2C617)),
  orange('Оранж', Color(0xFFE63312));

  const AccentPalette(this.label, this.swatch);

  final String label;
  final Color swatch;
}

/// Стиль навигации: капсульная (пилюля + плавающий rail) или классическая.
enum NavStyle {
  capsule('Капсульная'),
  classic('Классическая');

  const NavStyle(this.label);

  final String label;
}

/// Настройки интерфейса. Хранятся в том же JSON, что проекты и эксперт.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accent = AccentPalette.mint,
    this.navStyle = NavStyle.capsule,
    this.compactCards = false,
  });

  final ThemeMode themeMode;
  final AccentPalette accent;
  final NavStyle navStyle;
  final bool compactCards;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AccentPalette? accent,
    NavStyle? navStyle,
    bool? compactCards,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accent: accent ?? this.accent,
      navStyle: navStyle ?? this.navStyle,
      compactCards: compactCards ?? this.compactCards,
    );
  }

  Map<String, dynamic> toJson() => {
    'theme': themeMode.name,
    'accent': accent.name,
    'navStyle': navStyle.name,
    'compactCards': compactCards,
  };

  factory AppSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AppSettings();
    return AppSettings(
      themeMode: switch (json['theme']) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      accent: AccentPalette.values.firstWhere(
        (item) => item.name == json['accent'],
        orElse: () => AccentPalette.mint,
      ),
      navStyle: NavStyle.values.firstWhere(
        (item) => item.name == json['navStyle'],
        orElse: () => NavStyle.capsule,
      ),
      compactCards: json['compactCards'] == true,
    );
  }
}
