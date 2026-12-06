import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'login_screen.dart';
import 'tandem_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = [
    (asset: 'get-help', title: 'Get the help you need'),
    (asset: 'give-help', title: 'Pass your Help onto Others'),
    (asset: 'accomplish', title: 'Ace and Accomplish'),
  ];

  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: SizedBox(
              height: math.max(constraints.maxHeight, 540),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const TandemWordmark(size: 28, color: Colors.black),
                        FilledButton(
                          onPressed: _openLogin,
                          child: const Text('Skip'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      onPageChanged: (index) => setState(() => _index = index),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return _OnboardingSlide(
                          asset: slide.asset,
                          title: slide.title,
                        );
                      },
                    ),
                  ),
                  Semantics(
                    label: 'Slide ${_index + 1} of ${_slides.length}',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: index == _index ? 52 : 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: index == _index
                                ? TandemColors.ink
                                : const Color(0xFF858A8A),
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 5, 14, 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: _index == 0
                              ? null
                              : () => _goTo(_index - 1),
                          child: const Text('Back'),
                        ),
                        FilledButton(
                          onPressed: isLast
                              ? _openLogin
                              : () => _goTo(_index + 1),
                          child: Text(isLast ? 'Finish' : 'Next'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.asset, required this.title});

  final String asset;
  final String title;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      fit: StackFit.expand,
      children: [
        Align(
          child: Image.asset(
            'assets/images/$asset.jpg',
            width: constraints.maxWidth - 12,
            height: constraints.maxHeight * 0.49,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.78),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: TandemColors.ink,
                fontSize: 27,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
