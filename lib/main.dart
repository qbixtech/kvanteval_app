import 'package:flutter/material.dart';

import 'models/app_settings.dart';
import 'screens/app_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/kvantum_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KvantevalApp());
}

class KvantevalApp extends StatefulWidget {
  const KvantevalApp({super.key, this.state});

  /// Для тестов можно передать заранее подготовленное состояние.
  final AppState? state;

  @override
  State<KvantevalApp> createState() => _KvantevalAppState();
}

class _KvantevalAppState extends State<KvantevalApp> {
  late final AppState _state = widget.state ?? AppState();

  @override
  void initState() {
    super.initState();
    if (widget.state == null) {
      _state.load();
    }
  }

  @override
  void dispose() {
    if (widget.state == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppSettings>(
      valueListenable: _state.settingsNotifier,
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'Кванториум Оценка',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: AppTheme.light(settings.accent),
          darkTheme: AppTheme.dark(settings.accent),
          home: ListenableBuilder(
            listenable: _state,
            builder: (context, _) =>
                _state.loading ? const _BootSplash() : AppShell(state: _state),
          ),
        );
      },
    );
  }
}

class _BootSplash extends StatelessWidget {
  const _BootSplash();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      backgroundColor: p.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandMark(size: 64),
            const SizedBox(height: 16),
            Text(
              'Кванториум Оценка',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: p.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
