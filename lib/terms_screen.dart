import 'package:material_ui/material_ui.dart';

import 'tandem_theme.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const _terms = [
    'You will provide accurate personal and academic information.',
    'You will treat all students with respect and professionalism.',
    'You will attend scheduled tutoring sessions or communicate cancellations in advance.',
    'Tutors earn credits for completed sessions, while students spend credits when receiving assistance.',
    'You will provide honest ratings and reviews based on actual experiences.',
    'Harassment, bullying, discrimination, and inappropriate behaviour are not permitted.',
    'You will respect other users’ privacy and will not share their personal information without permission.',
    'You are responsible for maintaining the security of your account and login credentials.',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(19, 12, 19, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Close terms',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFE0E0E0),
                  foregroundColor: TandemColors.ink,
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: DefaultTextStyle(
                  style: const TextStyle(
                    color: TandemColors.gray,
                    fontSize: 14,
                    height: 1.24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Terms and Conditions',
                        style: TextStyle(
                          color: TandemColors.ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Welcome to Tandem! By creating an account and using our platform, you agree to the following terms.',
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'As a Tandem user, you agree that:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      for (final term in _terms)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              const Text('•'),
                              Expanded(child: Text(term)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tandem reserves the right to warn, suspend, or terminate accounts that violate these terms.',
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'We may update these Terms and Conditions when necessary. Users may be required to review and accept updated terms to continue using Tandem.',
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'For questions or concerns, please contact the Tandem support team.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Agree & Continue'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Disagree & Exit'),
            ),
          ],
        ),
      ),
    ),
  );
}
