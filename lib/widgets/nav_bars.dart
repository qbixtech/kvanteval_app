import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'kvantum_logo.dart';

class AppDestination {
  const AppDestination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<AppDestination> appDestinations = [
  AppDestination(
    'Проекты',
    Icons.assignment_outlined,
    Icons.assignment_rounded,
  ),
  AppDestination(
    'Аналитика',
    Icons.analytics_outlined,
    Icons.analytics_rounded,
  ),
  AppDestination('Данные', Icons.folder_outlined, Icons.folder_rounded),
  AppDestination('Настройки', Icons.settings_outlined, Icons.settings_rounded),
];

/// Капсульная нижняя навигация: тёмная пилюля с 4 вкладками и круглой
/// кнопкой «+» по центру.
class CapsuleBottomNav extends StatelessWidget {
  const CapsuleBottomNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onAdd,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final barColor = p.isDark
        ? const Color(0xFF123027)
        : const Color(0xFF0F2A22);
    final inactive = Colors.white.withValues(alpha: 0.62);

    Widget item(int i) => Expanded(
      child: _CapsuleItem(
        destination: appDestinations[i],
        selected: index == i,
        activeColor: p.accent,
        inactiveColor: inactive,
        onTap: () => onSelect(i),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: SizedBox(
          height: 82,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 64,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: p.isDark ? 0.35 : 0.22,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    item(0),
                    item(1),
                    const SizedBox(width: 72),
                    item(2),
                    item(3),
                  ],
                ),
              ),
              Positioned(top: 0, child: _CenterAddButton(onTap: onAdd)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapsuleItem extends StatelessWidget {
  const _CapsuleItem({
    required this.destination,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: selected
                  ? activeColor.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(
              selected ? destination.selectedIcon : destination.icon,
              size: 22,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  const _CenterAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      label: 'Добавить проект',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [p.fabStart, p.fabEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: p.accent.withValues(alpha: 0.45),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(Icons.add_rounded, size: 32, color: p.onAccent),
        ),
      ),
    );
  }
}

/// Классическая нижняя панель (светлая, без плавающей капсулы).
class ClassicBottomNav extends StatelessWidget {
  const ClassicBottomNav({
    super.key,
    required this.index,
    required this.onSelect,
  });

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.outline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < appDestinations.length; i++)
                Expanded(
                  child: _ClassicItem(
                    destination: appDestinations[i],
                    selected: index == i,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassicItem extends StatelessWidget {
  const _ClassicItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = selected ? p.accentInk : p.ink2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? destination.selectedIcon : destination.icon,
            size: 22,
            color: color,
          ),
          const SizedBox(height: 2),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Боковая панель планшета/веба: плавающий тёмный rail (капсульный стиль)
/// или классический светлый rail.
class AppSideRail extends StatelessWidget {
  const AppSideRail({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onAdd,
    required this.capsule,
    required this.extended,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final bool capsule;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final width = extended ? 208.0 : 92.0;
    final railColor = capsule
        ? (p.isDark ? const Color(0xFF123027) : const Color(0xFF0F2A22))
        : p.surface;
    final selectedBg = capsule
        ? p.accent.withValues(alpha: 0.18)
        : p.primaryContainer;
    final activeColor = capsule ? p.accent : p.accentInk;
    final inactiveColor = capsule
        ? Colors.white.withValues(alpha: 0.62)
        : p.ink2;
    final brandTextColor = capsule ? Colors.white : p.ink;

    final content = Column(
      children: [
        const SizedBox(height: 18),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: extended ? 16 : 0),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              const BrandMark(size: 40),
              if (extended) ...[
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Кванториум',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: brandTextColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < appDestinations.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _RailItem(
              destination: appDestinations[i],
              selected: index == i,
              extended: extended,
              selectedBg: selectedBg,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onSelect(i),
            ),
          ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: _RailAddButton(
            onTap: onAdd,
            capsule: capsule,
            extended: extended,
          ),
        ),
      ],
    );

    if (capsule) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
        child: Container(
          width: width,
          decoration: BoxDecoration(
            color: railColor,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.18),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: content,
        ),
      );
    }

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: railColor,
        border: Border(right: BorderSide(color: p.outline)),
      ),
      child: content,
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.selectedBg,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final bool extended;
  final Color selectedBg;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;
    final icon = Icon(
      selected ? destination.selectedIcon : destination.icon,
      size: 22,
      color: color,
    );
    final label = Text(
      destination.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: extended ? 12.5 : 9.5,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        color: color,
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        height: 54,
        padding: EdgeInsets.symmetric(horizontal: extended ? 12 : 0),
        decoration: BoxDecoration(
          color: selected ? selectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: extended
            ? Row(
                children: [
                  icon,
                  const SizedBox(width: 10),
                  Flexible(child: label),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [icon, const SizedBox(height: 2), label],
              ),
      ),
    );
  }
}

class _RailAddButton extends StatelessWidget {
  const _RailAddButton({
    required this.onTap,
    required this.capsule,
    required this.extended,
  });

  final VoidCallback onTap;
  final bool capsule;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final label = extended ? 'Новый проект' : null;
    return Semantics(
      button: true,
      label: 'Добавить проект',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          width: extended ? 176 : 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            shape: extended ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: extended ? BorderRadius.circular(18) : null,
            gradient: LinearGradient(
              colors: [p.fabStart, p.fabEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: p.accent.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: extended ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: 26, color: p.onAccent),
              if (label != null) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: p.onAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
