import 'package:flutter/material.dart';

/// Направления (квантумы) детских технопарков «Кванториум».
///
/// Официальный федеральный перечень (2025) включает 16 направлений;
/// дополнительно добавлены «Нейроквантум» (нейросети, ИИ-агенты, вайбкодинг)
/// и «Универсальный» профиль для проектов вне перечня.
///
/// Веса компетенций подобраны так, чтобы их сумма всегда равнялась 6.5:
/// максимум = 4 × 6.5 = 26.0 балла (шкала и грейды не меняются).
enum Kvantum {
  auto(
    id: 'auto',
    label: 'Автоквантум',
    short: 'Авто',
    tagline: 'Наземный транспорт и автопилоты',
    icon: Icons.directions_car_rounded,
    color: Color(0xFFF2994A),
    weights: {
      'product': 1.25,
      'tech': 1.75,
      'research': 1.0,
      'communication': 0.75,
      'independence': 1.0,
      'perspectives': 0.75,
    },
  ),
  aero(
    id: 'aero',
    label: 'Аэроквантум',
    short: 'Аэро',
    tagline: 'Беспилотники, аэродинамика, пилотирование',
    icon: Icons.flight_rounded,
    color: Color(0xFF2FA8E0),
    weights: {
      'product': 1.25,
      'tech': 1.75,
      'research': 1.5,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.5,
    },
  ),
  bio(
    id: 'bio',
    label: 'Биоквантум',
    short: 'Био',
    tagline: 'Биотехнологии, экология, эксперимент',
    icon: Icons.eco_rounded,
    color: Color(0xFF3FA34D),
    weights: {
      'product': 1.0,
      'tech': 1.25,
      'research': 2.0,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  geo(
    id: 'geo',
    label: 'Геоквантум',
    short: 'Гео',
    tagline: 'ГИС, картография, пространственные данные',
    icon: Icons.public_rounded,
    color: Color(0xFFB98A2E),
    weights: {
      'product': 1.25,
      'tech': 1.25,
      'research': 1.75,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  cosmo(
    id: 'cosmo',
    label: 'Космоквантум',
    short: 'Космо',
    tagline: 'Космонавтика, спутники, ракетостроение',
    icon: Icons.rocket_launch_rounded,
    color: Color(0xFF4B55D8),
    weights: {
      'product': 1.0,
      'tech': 1.75,
      'research': 1.5,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  mari(
    id: 'mari',
    label: 'Мариквантум',
    short: 'Мари',
    tagline: 'Морские технологии и подводные аппараты',
    icon: Icons.sailing_rounded,
    color: Color(0xFF127C99),
    weights: {
      'product': 1.25,
      'tech': 1.75,
      'research': 1.25,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  nano(
    id: 'nano',
    label: 'Наноквантум',
    short: 'Нано',
    tagline: 'Нанотехнологии и новые материалы',
    icon: Icons.hub_rounded,
    color: Color(0xFF8E6CEF),
    weights: {
      'product': 1.0,
      'tech': 1.5,
      'research': 1.75,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  promdesign(
    id: 'promdesign',
    label: 'Промдизайнквантум',
    short: 'Промдизайн',
    tagline: 'Промышленный дизайн и макетирование',
    icon: Icons.design_services_rounded,
    color: Color(0xFFF26B8A),
    weights: {
      'product': 1.75,
      'tech': 1.25,
      'research': 1.0,
      'communication': 1.0,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  robo(
    id: 'robo',
    label: 'Промробоквантум',
    short: 'Промробо',
    tagline: 'Робототехника, автоматизация, электроника',
    icon: Icons.smart_toy_rounded,
    color: Color(0xFFE2574C),
    weights: {
      'product': 1.25,
      'tech': 2.0,
      'research': 1.0,
      'communication': 0.75,
      'independence': 1.0,
      'perspectives': 0.5,
    },
  ),
  optic(
    id: 'optic',
    label: 'Оптиквантум',
    short: 'Оптик',
    tagline: 'Оптика и фотоника',
    icon: Icons.flare_rounded,
    color: Color(0xFF26C6D6),
    weights: {
      'product': 1.0,
      'tech': 1.5,
      'research': 1.75,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  hitech(
    id: 'hitech',
    label: 'Хайтек',
    short: 'Хайтек',
    tagline: 'Прототипирование, станки, 3D-печать',
    icon: Icons.precision_manufacturing_rounded,
    color: Color(0xFF455A64),
    weights: {
      'product': 1.5,
      'tech': 1.75,
      'research': 0.75,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 1.0,
    },
  ),
  energy(
    id: 'energy',
    label: 'Энерджиквантум',
    short: 'Энерджи',
    tagline: 'Энергетика и энергосистемы',
    icon: Icons.bolt_rounded,
    color: Color(0xFFF2C230),
    weights: {
      'product': 1.25,
      'tech': 1.75,
      'research': 1.25,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  data(
    id: 'data',
    label: 'Data-квантум',
    short: 'Data',
    tagline: 'Работа с данными и аналитика',
    icon: Icons.bar_chart_rounded,
    color: Color(0xFF4C6FFF),
    weights: {
      'product': 1.25,
      'tech': 1.75,
      'research': 1.0,
      'communication': 1.0,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  it(
    id: 'it',
    label: 'IT-квантум',
    short: 'IT',
    tagline: 'Программирование и ИТ-решения',
    icon: Icons.code_rounded,
    color: Color(0xFF0E9AA7),
    weights: {
      'product': 1.25,
      'tech': 2.0,
      'research': 1.0,
      'communication': 0.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  vrar(
    id: 'vrar',
    label: 'VR/AR-квантум',
    short: 'VR/AR',
    tagline: 'Виртуальная и дополненная реальность',
    icon: Icons.view_in_ar_rounded,
    color: Color(0xFFB14BE0),
    weights: {
      'product': 1.25,
      'tech': 1.75,
      'research': 0.75,
      'communication': 1.0,
      'independence': 0.75,
      'perspectives': 1.0,
    },
  ),
  media(
    id: 'media',
    label: 'Медиаквантум',
    short: 'Медиа',
    tagline: 'Медиапроекты и креативный контент',
    icon: Icons.movie_rounded,
    color: Color(0xFFD946A8),
    weights: {
      'product': 1.25,
      'tech': 1.0,
      'research': 1.0,
      'communication': 1.75,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  ),
  neuro(
    id: 'neuro',
    label: 'Нейроквантум',
    short: 'Нейро',
    tagline: 'Нейросети, ИИ-агенты и вайбкодинг',
    icon: Icons.psychology_rounded,
    color: Color(0xFF7B61FF),
    weights: {
      'product': 1.0,
      'tech': 2.0,
      'research': 1.0,
      'communication': 0.75,
      'independence': 1.0,
      'perspectives': 0.75,
    },
  ),
  universal(
    id: 'universal',
    label: 'Универсальный',
    short: 'Универсальный',
    tagline: 'Базовый профиль для проектов вне перечня',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF7A8B99),
    weights: {
      'product': 1.5,
      'tech': 1.5,
      'research': 1.0,
      'communication': 1.0,
      'independence': 0.75,
      'perspectives': 0.75,
    },
  );

  const Kvantum({
    required this.id,
    required this.label,
    required this.short,
    required this.tagline,
    required this.icon,
    required this.color,
    required this.weights,
  });

  final String id;
  final String label;
  final String short;
  final String tagline;
  final IconData icon;
  final Color color;

  /// Веса 6 компетенций. Ключи совпадают с id компетенций из evaluation.dart.
  /// Сумма весов каждого профиля равна 6.5 (максимум 26 баллов).
  final Map<String, double> weights;

  static Kvantum fromId(String? id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return Kvantum.universal;
  }
}
