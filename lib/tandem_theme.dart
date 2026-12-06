import 'package:material_ui/material_ui.dart';

abstract final class TandemColors {
  static const ink = Color(0xFF02262B);
  static const orange = Color(0xFFCF5300);
  static const muted = Color(0xFF59677F);
  static const line = Color(0xFFDCEAF6);
  static const link = Color(0xFF2475A9);
  static const segment = Color(0xFFC9D1D2);
  static const gray = Color(0xFF5D5D5D);
}

final tandemOrangeButtonStyle = ButtonStyle(
  backgroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return null;
    return states.contains(WidgetState.pressed)
        ? Colors.transparent
        : TandemColors.orange;
  }),
  foregroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return null;
    return states.contains(WidgetState.pressed)
        ? TandemColors.orange
        : Colors.white;
  }),
  side: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.pressed)
        ? const BorderSide(color: TandemColors.orange, width: 1.5)
        : BorderSide.none,
  ),
  overlayColor: WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.pressed) ? Colors.transparent : null,
  ),
  animationDuration: Duration.zero,
);

final tandemTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: TandemColors.ink,
    primary: TandemColors.orange,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: TandemColors.ink,
  ),
  scaffoldBackgroundColor: Colors.white,
  fontFamily: 'Roboto',
  filledButtonTheme: FilledButtonThemeData(
    style: tandemOrangeButtonStyle.merge(
      FilledButton.styleFrom(
        minimumSize: const Size(104, 46),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style:
        OutlinedButton.styleFrom(
          foregroundColor: TandemColors.orange,
          disabledForegroundColor: TandemColors.gray,
          minimumSize: const Size(104, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? TandemColors.segment
                  : TandemColors.orange,
            ),
          ),
        ),
  ),
);

class TandemWordmark extends StatelessWidget {
  const TandemWordmark({
    super.key,
    required this.size,
    this.color = TandemColors.ink,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    'Tandem',
    textAlign: TextAlign.center,
    style: TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.1,
    ),
  );
}
