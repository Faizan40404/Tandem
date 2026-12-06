import 'package:material_ui/material_ui.dart';

import 'admin_screen.dart';
import 'auth_widgets.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'signup_screen.dart';
import 'student_directory.dart';
import 'tandem_theme.dart';

enum _Role { user, admin }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  _Role _role = _Role.user;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final email = _email.text.trim();
    final directory = StudentDirectoryScope.of(context);
    final page = _role == _Role.admin
        ? AdminScreen(directory: directory)
        : HomeScreen(email: email, directory: directory);
    _form.currentState!.reset();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _openSignup() async {
    final signup = await Navigator.of(context)
        .push<
          ({StudentProfile profile, Map<int, AvailabilityWindow> availability})
        >(MaterialPageRoute(builder: (_) => const SignupScreen()));
    if (mounted && signup != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(
            email: signup.profile.email,
            directory: StudentDirectoryScope.of(context),
            profile: signup.profile,
            initialAvailability: signup.availability,
          ),
        ),
      );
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
                  horizontal: 28,
                  vertical: 24,
                ),
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const TandemWordmark(size: 44),
                      const SizedBox(height: 12),
                      _RolePicker(
                        role: _role,
                        onChanged: (role) => setState(() => _role = role),
                      ),
                      const SizedBox(height: 35),
                      AuthField(
                        label: 'Email:',
                        hint: 'name@example.com',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        validator: validateEmail,
                      ),
                      const SizedBox(height: 26),
                      AuthField(
                        label: 'Password:',
                        hint: 'Enter your password',
                        isPassword: true,
                        onSubmitted: _submit,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Enter your password.'
                            : null,
                      ),
                      const SizedBox(height: 39),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(178, 46),
                        ),
                        onPressed: _submit,
                        child: const Text('Log In'),
                      ),
                      TextButton(
                        onPressed: _openSignup,
                        style: TextButton.styleFrom(
                          foregroundColor: TandemColors.link,
                          minimumSize: const Size(0, 42),
                          textStyle: const TextStyle(fontSize: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: const Text('No account? Sign Up'),
                      ),
                      const SizedBox(height: 30),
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

class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.role, required this.onChanged});

  final _Role role;
  final ValueChanged<_Role> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 148,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(
          left: 0,
          right: 0,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: TandemColors.segment,
              shape: StadiumBorder(),
            ),
            child: SizedBox(height: 30),
          ),
        ),
        Row(
          children: [
            for (final option in _Role.values)
              Expanded(
                child: Semantics(
                  selected: option == role,
                  child: TextButton(
                    onPressed: () => onChanged(option),
                    style:
                        (option == role
                                ? tandemOrangeButtonStyle
                                : TextButton.styleFrom(
                                    foregroundColor: TandemColors.ink,
                                  ))
                            .merge(
                              TextButton.styleFrom(
                                minimumSize: const Size(0, 30),
                                maximumSize: const Size.fromHeight(30),
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: const TextStyle(fontSize: 13),
                              ),
                            ),
                    child: Text(option == _Role.user ? 'User' : 'Admin'),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
