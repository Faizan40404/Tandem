import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'onboarding_screen.dart';
import 'student_directory.dart';
import 'tandem_theme.dart';

void main() => runApp(const TandemApp());

class TandemApp extends StatefulWidget {
  const TandemApp({super.key});

  @override
  State<TandemApp> createState() => _TandemAppState();
}

class _TandemAppState extends State<TandemApp> {
  final _directory = StudentDirectory();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tandem',
    debugShowCheckedModeBanner: false,
    theme: tandemTheme,
    builder: (context, child) => StudentDirectoryScope(
      directory: _directory,
      child: ColoredBox(
        color: const Color(0xFFF1F5F5),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: child!,
          ),
        ),
      ),
    ),
    home: const _SplashScreen(),
  );
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loading;

  @override
  void initState() {
    super.initState();
    _loading =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1600),
          )
          ..addStatusListener(_onLoadingStatus)
          ..forward();
  }

  void _onLoadingStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  void dispose() {
    _loading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Align(
            alignment: Alignment(0, -0.42),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TandemWordmark(size: 80),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.36),
            child: _LoadingMark(animation: _loading),
          ),
        ],
      ),
    ),
  );
}

class _LoadingMark extends StatelessWidget {
  const _LoadingMark({required this.animation});

  final Animation<double> animation;

  static const _colors = [
    TandemColors.gray,
    TandemColors.ink,
    TandemColors.orange,
  ];
  static const _raisedBars = [2, 0, 1, 2];
  static const _restingHeight = 96.0;
  static const _raisedHeight = 116.0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: _raisedHeight,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final position = animation.value * (_raisedBars.length - 1);
            final from = position.floor();
            final to = (from + 1).clamp(0, _raisedBars.length - 1);
            final progress = Curves.easeInOut.transform(position - from);
            return Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 10,
              children: [
                for (var bar = 0; bar < _colors.length; bar++)
                  _bar(
                    lerpDouble(
                      _raisedBars[from] == bar ? _raisedHeight : _restingHeight,
                      _raisedBars[to] == bar ? _raisedHeight : _restingHeight,
                      progress,
                    )!,
                    _colors[bar],
                  ),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: 26),
      const Text(
        'Loading',
        style: TextStyle(color: TandemColors.gray, fontSize: 17),
      ),
    ],
  );

  Widget _bar(double height, Color color) => Container(
    key: ValueKey(color),
    width: 21,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
  );
}
