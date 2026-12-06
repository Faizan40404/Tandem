import 'package:material_ui/material_ui.dart';

import 'auth_widgets.dart';
import 'email_verification_screen.dart';
import 'profile_screen.dart';
import 'tandem_theme.dart';
import 'terms_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _availability = <int, AvailabilityWindow>{};
  String _name = '';
  String _email = '';

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _openTerms() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final agreed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const TermsScreen()));
    if (!mounted || agreed == null) return;
    if (!agreed) {
      Navigator.of(context).pop();
      return;
    }
    final profile = await Navigator.of(context).push<StudentProfile>(
      MaterialPageRoute<StudentProfile>(
        builder: (_) => EmailVerificationScreen(
          email: _email,
          name: _name,
          availability: _availability,
        ),
      ),
    );
    if (mounted && profile != null) {
      Navigator.of(context)
          .pop((profile: profile, availability: _availability));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 30,
                ),
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const TandemWordmark(size: 44),
                      const SizedBox(height: 34),
                      AuthField(
                        label: 'Full Name:',
                        hint: 'e.g. Ahmed Ali',
                        onChanged: (value) => _name = value.trim(),
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? 'Enter your full name.'
                            : null,
                      ),
                      const SizedBox(height: 22),
                      AuthField(
                        label: 'University Email',
                        hint: 'name@university.edu.pk',
                        onChanged: (value) => _email = value.trim(),
                        keyboardType: TextInputType.emailAddress,
                        validator: validateEmail,
                      ),
                      const SizedBox(height: 22),
                      AuthField(
                        label: 'Password',
                        hint: 'Create a password',
                        controller: _password,
                        isPassword: true,
                        validator: (value) => (value?.isEmpty ?? true)
                            ? 'Enter a password.'
                            : null,
                      ),
                      const SizedBox(height: 22),
                      AuthField(
                        label: 'Confirm Password',
                        hint: 'Re-enter your password',
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirm your password.';
                          }
                          if (value != _password.text) {
                            return 'Passwords must match.';
                          }
                          return null;
                        },
                        onSubmitted: _openTerms,
                      ),
                      const SizedBox(height: 38),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(218, 46),
                        ),
                        onPressed: _openTerms,
                        child: const Text('Sign Up'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: TandemColors.link,
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                        child: const Text('Already have an account? Log in'),
                      ),
                      const SizedBox(height: 24),
                      const SocialSignIn(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
