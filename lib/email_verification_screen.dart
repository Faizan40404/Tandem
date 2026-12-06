import 'package:material_ui/material_ui.dart';

import 'profile_screen.dart';
import 'tandem_theme.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    super.key,
    required this.email,
    required this.name,
    required this.availability,
  });

  final String email;
  final String name;
  final Map<int, AvailabilityWindow> availability;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _codes = List.generate(5, (_) => TextEditingController());
  bool _confirmed = false;

  @override
  void dispose() {
    for (final code in _codes) {
      code.dispose();
    }
    super.dispose();
  }

  void _message(String value) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  void _confirm() {
    if (_codes.map((code) => code.text).join() != '45687') {
      _message('Enter the five-digit code. Use 45687 in this preview.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _confirmed = true);
  }

  Future<void> _next() async {
    final profile = await Navigator.of(context).push<StudentProfile>(
      MaterialPageRoute<StudentProfile>(
        builder: (_) => ProfileEditor(
          setup: true,
          profile: StudentProfile(
            email: widget.email,
            name: widget.name,
            about: '',
            semester: '',
            photo: false,
            teaches: ['PF', 'Calculus'],
            needs: ['CA', 'HCI'],
          ),
          availability: widget.availability,
        ),
      ),
    );
    if (mounted && profile != null) Navigator.pop(context, profile);
  }

  @override
  Widget build(BuildContext context) => _confirmed ? _success() : _verify();

  Widget _verify() => Scaffold(
    body: SafeArea(
      child: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 68, 28, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Verify your email',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Please enter the 5-digit code sent to\n${widget.email}',
                    style: const TextStyle(color: TandemColors.muted),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Code*',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 7,
                    children: [
                      for (final (index, code) in _codes.indexed)
                        Expanded(
                          child: Semantics(
                            label: 'Digit ${index + 1}',
                            child: TextField(
                              controller: code,
                              keyboardType: TextInputType.number,
                              maxLength: 1,
                              textAlign: TextAlign.center,
                              onChanged: (value) {
                                if (value.isNotEmpty && index < 4) {
                                  FocusScope.of(context).nextFocus();
                                }
                              },
                              decoration: const InputDecoration(
                                counterText: '',
                                isDense: true,
                                filled: true,
                                fillColor: Color(0xFFF1F7FC),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: TandemColors.line,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: TandemColors.line,
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 45),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          _message('Preview verification code: 45687'),
                      child: const Text('Resend code'),
                    ),
                  ),
                  Center(
                    child: FilledButton(
                      onPressed: _confirm,
                      child: const Text('Confirm email'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 10,
            top: 10,
            child: IconButton(
              tooltip: 'Back',
              style: IconButton.styleFrom(
                backgroundColor: TandemColors.ink,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.chevron_left),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _success() => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 49,
                      backgroundColor: Color(0xFFCBE7CE),
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: Color(0xFF087C16),
                        child: Icon(Icons.check, color: Colors.white, size: 34),
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Text(
                      'Email confirmed!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your email address has been successfully confirmed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: TandemColors.gray),
                    ),
                  ],
                ),
              ),
            ),
            FilledButton(onPressed: _next, child: const Text('Next')),
          ],
        ),
      ),
    ),
  );
}
