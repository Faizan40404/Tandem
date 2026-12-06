import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'profile_screen.dart';
import 'screen_widgets.dart';
import 'session_request_screen.dart';
import 'student_directory.dart';
import 'tandem_theme.dart';

enum _Status {
  active(
    'Active',
    'Activated 1 year ago',
    Color(0xFFE6F0E1),
    Color(0xFF188944),
  ),
  warned('Warned', 'Warned 1 month ago', Color(0xFFFCF8DB), Color(0xFF947000)),
  suspended(
    'Suspended',
    'Suspended 2 days ago',
    Color(0xFFFBE8E5),
    Color(0xFFB42318),
  );

  const _Status(this.label, this.activity, this.color, this.outline);
  final String label;
  final String activity;
  final Color color;
  final Color outline;
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.directory});

  final StudentDirectory directory;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _statuses = <String, _Status>{
    'Naeem Qureshi': _Status.suspended,
    'Abdul Hakeem': _Status.warned,
  };

  static const _reportCounts = {
    'Naeem Qureshi': 30,
    'Abdul Hakeem': 12,
    'Anshara Adnan': 1,
    'Hafiz Talut': 1,
  };

  String? _rating;
  String? _status;
  String? _reports;

  _Status _statusFor(String id) => _statuses[id] ?? _Status.active;

  List<_Account> _accounts() => [
    for (final peer in demoPeers)
      _Account(
        id: peer.name,
        name: peer.name,
        portrait: PeerPortrait(peer: peer, radius: 25),
        rating: widget.directory.reviewSummary(peer).rating,
        reports: _reportCounts[peer.name] ?? 0,
      ),
    for (final profile in widget.directory.profiles)
      _Account(
        id: profile.email.toLowerCase(),
        name: profile.name,
        portrait: ProfileAvatar(profile: profile, radius: 25),
        rating: StudentProfile.rating,
        reports: 0,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _accounts().where(_matches);
    return Scaffold(
      appBar: const TandemHeader('Manage Accounts'),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FilterRow(
            children: [
              PillFilter(
                'Ratings',
                values: const ['5 stars', '4 stars and up', 'Below 4 stars'],
                value: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              PillFilter(
                'Status',
                values: _Status.values.map((status) => status.label).toList(),
                value: _status,
                onChanged: (value) => setState(() => _status = value),
              ),
              PillFilter(
                'Reports',
                values: const ['No reports', 'Reported'],
                value: _reports,
                onChanged: (value) => setState(() => _reports = value),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final account in visible) _account(account),
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No accounts match these filters.'),
            ),
        ],
      ),
    );
  }

  bool _matches(_Account account) {
    final rating = account.rating;
    final ratingMatches = switch (_rating) {
      '5 stars' => rating == 5,
      '4 stars and up' => rating != null && rating >= 4,
      'Below 4 stars' => rating != null && rating < 4,
      _ => true,
    };
    return ratingMatches &&
        (_status == null || _statusFor(account.id).label == _status) &&
        (_reports == null ||
            (_reports == 'Reported'
                ? account.reports > 0
                : account.reports == 0));
  }

  Widget _account(_Account account) {
    final status = _statusFor(account.id);
    final reports = account.reports;
    final rating = account.rating;
    return Card(
      key: ValueKey(account.id),
      elevation: 0,
      color: status.color,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        showTrailingIcon: false,
        tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        title: Row(
          spacing: 11,
          children: [
            account.portrait,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(status.activity, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (rating != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: '★ ',
                          style: TextStyle(color: Color(0xFF946700)),
                        ),
                        TextSpan(text: rating.toStringAsFixed(1)),
                      ],
                    ),
                    style: const TextStyle(fontSize: 12),
                  )
                else
                  const Text('No ratings', style: TextStyle(fontSize: 12)),
                Text.rich(
                  TextSpan(
                    text: 'Reports: ',
                    children: [
                      TextSpan(
                        text: '$reports',
                        style: TextStyle(
                          color: reports == 0 ? null : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
            child: SegmentedButton<_Status>(
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              style: SegmentedButton.styleFrom(
                foregroundColor: TandemColors.ink,
                backgroundColor: const Color(0xFFD3D9D6),
                selectedForegroundColor: Colors.white,
                selectedBackgroundColor: TandemColors.ink,
                side: BorderSide(color: status.outline),
                shape: const StadiumBorder(),
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                textStyle: const TextStyle(fontSize: 12),
              ),
              segments: [
                for (final option in _Status.values)
                  ButtonSegment<_Status>(
                    value: option,
                    label: Text(option.label),
                  ),
              ],
              selected: {status},
              onSelectionChanged: (selected) =>
                  setState(() => _statuses[account.id] = selected.single),
            ),
          ),
        ],
      ),
    );
  }
}

class _Account {
  const _Account({
    required this.id,
    required this.name,
    required this.portrait,
    required this.rating,
    required this.reports,
  });

  final String id;
  final String name;
  final Widget portrait;
  final double? rating;
  final int reports;
}
