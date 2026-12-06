import 'package:material_ui/material_ui.dart';

import 'screen_widgets.dart';
import 'tandem_theme.dart';

class StudentPreferences {
  bool notifications = true;
  bool remember = true;
  bool online = true;
  bool discovery = true;
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    required this.onDelete,
  });

  final StudentPreferences preferences;
  final VoidCallback onDelete;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _exit() => Navigator.of(context).popUntil((route) => route.isFirst);

  Future<void> _delete() async {
    var understood = false;
    final agree = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Delete Tandem Account?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Once deleted you’ll lose access to the account, and all saved details across Tandem.',
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('I understand'),
                value: understood,
                onChanged: (value) => update(() => understood = value ?? false),
              ),
            ],
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: understood ? () => Navigator.pop(context, true) : null,
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
    if (mounted && agree == true) {
      widget.onDelete();
      _exit();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TandemHeader('Settings'),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'PREFERENCES',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        _SettingRow(
          'Notifications',
          subtitle: 'Session and message updates',
          toggle: widget.preferences.notifications,
          onToggle: (value) =>
              setState(() => widget.preferences.notifications = value),
        ),
        _SettingRow(
          'Privacy & security',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _PrivacyScreen(preferences: widget.preferences),
            ),
          ),
        ),
        _SettingRow(
          'Delete Account',
          color: const Color(0xFFC22525),
          onTap: _delete,
        ),
        const SizedBox(height: 60),
        Center(
          child: TextButton(onPressed: _exit, child: const Text('Log out')),
        ),
      ],
    ),
  );
}

class _PrivacyScreen extends StatefulWidget {
  const _PrivacyScreen({required this.preferences});

  final StudentPreferences preferences;

  @override
  State<_PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<_PrivacyScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TandemHeader('Privacy and Security'),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: CustomScrollView(
          slivers: [
            SliverList.list(
              children: [
                const SizedBox(height: 16),
                _sectionTitle('Security'),
                _SettingRow(
                  'Remember Me',
                  icon: Icons.key_outlined,
                  subtitle: 'Stay logged in on this device',
                  toggle: widget.preferences.remember,
                  onToggle: (value) =>
                      setState(() => widget.preferences.remember = value),
                ),
                _SettingRow(
                  'Change Password',
                  icon: Icons.lock_outline,
                  subtitle: 'Update your account password',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _ChangePasswordScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _sectionTitle('Privacy'),
                _SettingRow(
                  'Online Status',
                  icon: Icons.visibility_outlined,
                  subtitle: 'Control online visibility',
                  toggle: widget.preferences.online,
                  onToggle: (value) =>
                      setState(() => widget.preferences.online = value),
                ),
                _SettingRow(
                  'Profile Discovery',
                  icon: Icons.auto_awesome_outlined,
                  subtitle: 'Allow your profile to appear in recommendations',
                  toggle: widget.preferences.discovery,
                  onToggle: (value) =>
                      setState(() => widget.preferences.discovery = value),
                ),
              ],
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(7, 28, 7, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      const Row(
                        spacing: 8,
                        children: [
                          Icon(Icons.shield_outlined, size: 19),
                          Expanded(child: Text('Your Privacy matters to us')),
                        ],
                      ),
                      const Text(
                        'Learn how Tandem collects, uses, and protects your personal information.',
                        style: TextStyle(
                          color: TandemColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: TandemColors.link,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _PolicyScreen(),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Expanded(child: Text('Privacy Policy')),
                            Icon(Icons.open_in_new, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _sectionTitle(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    ),
  );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow(
    this.title, {
    this.subtitle,
    this.icon,
    this.toggle,
    this.onToggle,
    this.onTap,
    this.color = TandemColors.ink,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(30),
    ),
    child: ListTile(
      dense: true,
      leading: icon == null ? null : Icon(icon, size: 20),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: const TextStyle(color: TandemColors.muted, fontSize: 12),
            ),
      trailing: toggle == null
          ? Icon(Icons.chevron_right, color: color)
          : Switch(
              value: toggle!,
              onChanged: onToggle,
              activeThumbColor: Colors.white,
              activeTrackColor: const Color(0xFF07841B),
            ),
      onTap: onTap,
    ),
  );
}

class _ChangePasswordScreen extends StatefulWidget {
  const _ChangePasswordScreen();

  @override
  State<_ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<_ChangePasswordScreen> {
  var _old = '';
  var _next = '';
  var _confirmation = '';

  void _confirm() {
    if (_old.isEmpty || _next.isEmpty || _next != _confirmation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your old password and matching new passwords.'),
        ),
      );
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password form checked in this preview.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TandemHeader('Change Password'),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        OutlineField(
          'Old Password:',
          hint: 'Enter current password',
          password: true,
          onChanged: (value) => _old = value,
        ),
        const SizedBox(height: 12),
        OutlineField(
          'New Password:',
          hint: 'Enter New Password',
          password: true,
          onChanged: (value) => _next = value,
        ),
        const SizedBox(height: 12),
        OutlineField(
          'Confirm Password:',
          hint: 'Confirm New Password',
          password: true,
          onChanged: (value) => _confirmation = value,
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 10,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(onPressed: _confirm, child: const Text('Confirm')),
          ],
        ),
      ],
    ),
  );
}

class _PolicyScreen extends StatelessWidget {
  const _PolicyScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: [
        IconButton(
          tooltip: 'Close privacy policy',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ],
      automaticallyImplyLeading: false,
    ),
    body: const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 6, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 13,
        children: [
          Text(
            'Privacy Policy',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          Text(
            'Welcome to Tandem! Your privacy matters to us. This policy explains how Tandem uses and protects your personal information.',
          ),
          _PolicySection('When using Tandem, we may collect:', [
            'Personal information such as your name and email.',
            'Academic information, including courses and study preferences.',
            'Account activity, messages, and study session details.',
            'Profile information and notification preferences.',
          ]),
          _PolicySection('We use this information to:', [
            'Create and manage your account.',
            'Connect students with suitable study partners.',
            'Organize tutoring sessions and study activities.',
            'Maintain the safety and security of Tandem.',
          ]),
          _PolicySection('Your privacy matters', [
            'Manage profile discovery and online status in Settings.',
            'Change your password or delete your account from Settings.',
            'Use this local preview without sending information to a service.',
          ]),
          Text('Thank you for being part of Tandem!'),
        ],
      ),
    ),
  );
}

class _PolicySection extends StatelessWidget {
  const _PolicySection(this.title, this.items);

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 3,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      for (final item in items) Text('•  $item'),
    ],
  );
}
