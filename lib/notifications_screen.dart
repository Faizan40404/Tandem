import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'screen_widgets.dart';
import 'tandem_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _read = <int>{};
  String? _requestResponse;

  static final _messages = [
    ('Tandem', 'You logged in to your account', false),
    (notificationSara.name, 'Sent you a session request', true),
    (notificationZonia.name, 'Accepted your session request', false),
    ('Tandem', 'You logged out of your account', false),
    (notificationAbdul.name, 'Rejected your session request', false),
  ];

  Future<void> _open(int index) async {
    final (name, summary, request) = _messages[index];
    setState(() => _read.add(index));
    final response = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => _MessageScreen(
          name: name,
          summary: summary,
          request: request,
          response: _requestResponse,
        ),
      ),
    );
    if (mounted && response != null) {
      setState(() => _requestResponse = response);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TandemHeader(
      'Notifications',
      action: Padding(
        padding: EdgeInsets.only(right: 15),
        child: Icon(Icons.notifications_active),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(14),
      children: [
        for (final (index, message) in _messages.indexed)
          Card(
            elevation: 0,
            color: _read.contains(index) || index == 2
                ? const Color(0xFFD6DDDE)
                : const Color(0xFFEEEEEE),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _open(index),
              leading: _Initial(name: message.$1),
              title: Text(
                message.$1,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                message.$3 && _requestResponse != null
                    ? _requestResponse!
                    : message.$2,
                style: const TextStyle(color: TandemColors.muted, fontSize: 12),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: TandemColors.ink,
    foregroundColor: Colors.white,
    radius: 25,
    child: Text(
      name[0],
      style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
    ),
  );
}

class _MessageScreen extends StatelessWidget {
  const _MessageScreen({
    required this.name,
    required this.summary,
    required this.request,
    required this.response,
  });

  final String name;
  final String summary;
  final bool request;
  final String? response;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TandemHeader(
      name,
      action: const Padding(
        padding: EdgeInsets.only(right: 15),
        child: Icon(Icons.notifications_active),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _Initial(name: name),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            name == 'Tandem' ? 'System notification' : 'Personal notification',
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Saturday, Nov 21 · 11:40 AM',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: TandemColors.gray),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: const Color(0xFFD6DDDE),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  name == 'Tandem' ? 'ACCOUNT ACTIVITY' : 'MESSAGE',
                  style: const TextStyle(
                    fontSize: 10,
                    color: TandemColors.muted,
                  ),
                ),
                Text(
                  request ? 'Sent you a session request' : summary,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (request) ...[
                  const Text(
                    'Need help in Linear Algebra\nSession Date: Nov 12, 2026\nSession Time: 11:45 AM to 1:00 PM',
                  ),
                  if (response == null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(
                            context,
                            'Session request rejected',
                          ),
                          child: const Text('Reject'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(
                            context,
                            'Session request accepted',
                          ),
                          child: const Text('Accept'),
                        ),
                      ],
                    )
                  else
                    Text(response!),
                ],
                if (name == 'Tandem') ...[
                  Text('$summary.'),
                  const Text(
                    'If this was you, no action is needed. If you don’t recognize this activity, change your password to keep your account secure.',
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
