import 'package:material_ui/material_ui.dart';

import 'tandem_theme.dart';

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email address.';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address.';
  return null;
}

class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.validator,
    this.controller,
    this.onChanged,
    this.keyboardType,
    this.isPassword = false,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final FormFieldValidator<String> validator;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool isPassword;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    onChanged: onChanged,
    obscureText: isPassword,
    autocorrect: false,
    enableSuggestions: false,
    keyboardType: isPassword ? TextInputType.visiblePassword : keyboardType,
    textInputAction: onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    validator: validator,
    style: const TextStyle(color: TandemColors.ink, fontSize: 16),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: const TextStyle(color: TandemColors.muted, fontSize: 20),
      hintStyle: const TextStyle(color: TandemColors.muted, fontSize: 16),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: TandemColors.line),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: TandemColors.ink),
      ),
    ),
  );
}

class SocialSignIn extends StatelessWidget {
  const SocialSignIn({super.key});

  static const _providers = ['Google', 'LinkedIn', 'Facebook'];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Row(
        spacing: 18,
        children: [
          Expanded(child: Divider(color: TandemColors.line)),
          Text(
            'Or continue with',
            style: TextStyle(color: TandemColors.muted, fontSize: 14),
          ),
          Expanded(child: Divider(color: TandemColors.line)),
        ],
      ),
      const SizedBox(height: 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final provider in _providers)
            IconButton(
              tooltip: 'Continue with $provider',
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text('$provider sign-in is a preview.')),
                ),
              icon: Image.asset(
                'assets/images/${provider.toLowerCase()}.png',
                width: 44,
                height: 44,
                excludeFromSemantics: true,
              ),
            ),
        ],
      ),
    ],
  );
}
