import 'package:material_ui/material_ui.dart';

import 'tandem_theme.dart';

class SessionRequestSentScreen extends StatelessWidget {
  const SessionRequestSentScreen({super.key, required this.sessionDate});

  final DateTime sessionDate;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 46,
                backgroundColor: Color(0xFFCBE6CD),
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: Color(0xFF088414),
                  foregroundColor: Colors.white,
                  child: Icon(Icons.check_rounded, size: 37),
                ),
              ),
              const SizedBox(height: 36),
              const Text(
                'Session Request Sent!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              Text(
                MaterialLocalizations.of(context).formatFullDate(sessionDate),
                textAlign: TextAlign.center,
                style: const TextStyle(color: TandemColors.gray, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(26, 4, 26, 24),
      child: FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Explore More Peers'),
      ),
    ),
  );
}
