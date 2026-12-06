import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'notifications_screen.dart';
import 'peer_detail_screen.dart';
import 'peer_reviews_screen.dart';
import 'profile_screen.dart';
import 'screen_widgets.dart';
import 'settings_screen.dart';
import 'session_detail_screen.dart';
import 'session_request_screen.dart';
import 'session_request_sent_screen.dart';
import 'student_directory.dart';
import 'tandem_icons.dart';
import 'tandem_theme.dart';

enum _Tab {
  explore('Explore', TandemGlyph.explore),
  matches('Matches', TandemGlyph.matches),
  sessions('Sessions', TandemGlyph.sessions),
  profile('Profile', TandemGlyph.profile);

  const _Tab(this.title, this.icon);

  final String title;
  final TandemGlyph icon;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.email,
    required this.directory,
    this.profile,
    this.initialAvailability,
  });

  final String email;
  final StudentDirectory directory;
  final StudentProfile? profile;
  final Map<int, AvailabilityWindow>? initialAvailability;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _exploreCourseOptions = [
    'DLD',
    'COAL',
    'Calculus',
    'Logic Design',
    'Entrepreneurship',
    'PF',
    'OOP',
    'DSA',
  ];

  final _favorites = <Peer>{};
  final _search = TextEditingController();
  late final _availability =
      widget.initialAvailability ??
      <int, AvailabilityWindow>{
        DateTime.tuesday: (
          start: TimeOfDay(hour: 11, minute: 0),
          end: TimeOfDay(hour: 14, minute: 0),
        ),
      };
  late StudentProfile _profile =
      widget.profile ??
      widget.directory.profileFor(widget.email) ??
      StudentProfile(email: StudentDirectory.demoEmail);
  final _preferences = StudentPreferences();
  late final List<TutoringSession> _sessions;
  _Tab _tab = _Tab.explore;
  int _credits = 13;
  String _query = '';
  String? _course;
  String? _program;
  String? _semester;
  String? _status;
  String? _sessionCourse;
  String? _duration;

  @override
  void initState() {
    super.initState();
    widget.directory.saveProfile(_profile);
    final profiles = {for (final peer in demoPeers) peer.name: peer};
    _sessions = [
      TutoringSession(
        profiles['Shanzey Aly']!,
        'Data Structures and Algorithms',
        DateTime(2026, 12, 12, 11, 30),
        SessionStatus.completed,
        credit: 1,
        topic: 'Binary Search Trees',
      ),
      TutoringSession(
        profiles['Anshara Adnan']!,
        'Data Structures and Algorithms',
        DateTime(2026, 12, 1, 11, 30),
        SessionStatus.completed,
        credit: 1,
        topic: 'Binary Search Trees',
      ),
      TutoringSession(
        profiles['Amna Batool']!,
        'Calculus',
        DateTime(2026, 11, 25, 9),
        SessionStatus.upcoming,
        duration: const Duration(minutes: 60),
      ),
      TutoringSession(
        profiles['Hafiz Talut']!,
        'Programming',
        DateTime(2026, 11, 20, 11),
        SessionStatus.upcoming,
        credit: 1,
        duration: const Duration(minutes: 60),
      ),
      TutoringSession(
        profiles['Yunas Masih']!,
        'Programming',
        DateTime(2026, 11, 13, 15),
        SessionStatus.ongoing,
      ),
      TutoringSession(
        profiles['Sadia Yasin']!,
        'Data Structures',
        DateTime(2026, 11, 11, 10),
        SessionStatus.completed,
      ),
    ];
    for (final session in _sessions) {
      session.review = widget.directory.reviewFor(_profile, session);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleFavorite(Peer peer) => setState(() {
    if (!_favorites.remove(peer)) _favorites.add(peer);
  });

  void _openReviews(Peer peer) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PeerReviewsScreen(
        peer: peer,
        viewer: _profile,
        writtenReviews: widget.directory.reviewsFor(peer),
      ),
    ),
  );

  Future<void> _openPeer(Peer peer) async {
    final summary = widget.directory.reviewSummary(peer);
    final request = await Navigator.of(context).push<SessionRequest>(
      MaterialPageRoute<SessionRequest>(
        builder: (_) => PeerDetailScreen(
          peer: peer,
          rating: summary.rating,
          reviewCount: summary.count,
          onOpenReviews: () => _openReviews(peer),
          activeSessions: _sessions
              .where((session) => session.status.isActive)
              .toList(),
          credits: _credits,
        ),
      ),
    );
    if (!mounted || request == null || (request.needsTutor && _credits < 1)) {
      return;
    }
    setState(() {
      _sessions.add(
        TutoringSession(
          peer,
          request.subject,
          request.start,
          SessionStatus.upcoming,
          credit: request.needsTutor ? -1 : 1,
          topic: request.topic,
          message: request.message,
        ),
      );
      if (request.needsTutor) _credits--;
      _tab = _Tab.sessions;
      _query = '';
      _search.clear();
      _status = null;
      _sessionCourse = null;
      _duration = null;
    });
    final explore = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SessionRequestSentScreen(sessionDate: request.start),
      ),
    );
    if (mounted && explore == true) _selectTab(_Tab.explore);
  }

  Future<void> _cancel(TutoringSession session) async {
    final refundsCredit = session.credit < 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel session?'),
        content: Text(
          refundsCredit
              ? 'This booking will be removed and 1 credit will be returned to your balance.'
              : 'This booking will be removed from Session History.',
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE2E5E5),
              foregroundColor: TandemColors.ink,
              side: BorderSide.none,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep session'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              side: BorderSide.none,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel session'),
          ),
        ],
      ),
    );
    if (!mounted ||
        confirmed != true ||
        !session.status.isActive ||
        !_sessions.contains(session)) {
      return;
    }
    setState(() {
      _sessions.remove(session);
      if (refundsCredit) _credits++;
    });
    _message(
      refundsCredit
          ? 'Session cancelled. 1 credit returned.'
          : 'Session cancelled.',
    );
  }

  void _showNotifications() => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));

  Future<void> _openSession(TutoringSession session) async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final cancel = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SessionDetailScreen(
          session: session,
          profile: _profile,
          onOpenReviews: () => _openReviews(session.peer),
          onReviewSaved: (review) => setState(() {
            session.review = review;
            widget.directory.saveReview(_profile, session, review);
          }),
        ),
      ),
    );
    if (mounted && cancel == true) await _cancel(session);
  }

  void _selectTab(_Tab tab) {
    if (_tab == tab) return;
    setState(() {
      _tab = tab;
      _query = '';
      _search.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _tab == _Tab.profile
        ? TandemHeader(
            'My Profile',
            onBack: () => _selectTab(_Tab.explore),
            action: IconButton(
              tooltip: 'Settings',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    preferences: _preferences,
                    onDelete: () =>
                        widget.directory.removeProfile(_profile.email),
                  ),
                ),
              ),
              icon: const Icon(Icons.settings),
            ),
          )
        : _TopBar(credits: _credits, onNotifications: _showNotifications),
    body: SafeArea(
      top: false,
      bottom: false,
      child: switch (_tab) {
        _Tab.explore => _peerList(matches: false),
        _Tab.matches => _peerList(matches: true),
        _Tab.sessions => _sessionList(),
        _Tab.profile => ProfilePage(
          profile: _profile,
          availability: _availability,
          onEdit: (profile) => setState(() {
            _profile = profile;
            widget.directory.saveProfile(profile);
          }),
        ),
      },
    ),
    bottomNavigationBar: ColoredBox(
      color: TandemColors.ink,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              for (final tab in _Tab.values)
                Expanded(
                  child: Semantics(
                    selected: tab == _tab,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _selectTab(tab),
                      child: Center(
                        heightFactor: 1,
                        child: Container(
                          width: 78,
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: tab == _tab
                                ? const Color(0xFF1C393E)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 2,
                            children: [
                              TandemIcon(
                                tab.icon,
                                size: 31,
                                color: Colors.white,
                              ),
                              Text(
                                tab.title,
                                style: TextStyle(
                                  color: tab == _tab
                                      ? const Color(0xFFBED0D1)
                                      : const Color(0xFF9AAFB0),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _peerList({required bool matches}) {
    final peers = (matches ? {..._favorites, ...suggestedPeers} : discoverPeers)
        .where(
          (peer) =>
              peer.matches(_query) &&
              (matches ||
                  ((_course == null || peer.teaches.contains(_course)) &&
                      (_program == null || peer.degreeProgram == _program) &&
                      (_semester == null ||
                          peer.program.contains(_semester!)))),
        );
    return ListView(
      key: PageStorageKey(matches ? 'matches' : 'explore'),
      children: [
        _listHeader(
          title: matches
              ? 'Find a study\npartner'
              : 'Tailor Study Partner\nto Your Needs',
          children: [
            if (matches) const Text('Learn together'),
            const SizedBox(height: 6),
            Row(
              spacing: 6,
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onSubmitted: (_) => _submitSearch(),
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search person by name',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: TandemColors.muted,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _submitSearch,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(72, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                  ),
                  child: const Text('Search'),
                ),
              ],
            ),
            if (!matches)
              FilterRow(
                children: [
                  PillFilter(
                    'Course',
                    values: _exploreCourseOptions,
                    value: _course,
                    onChanged: (value) => setState(() => _course = value),
                  ),
                  PillFilter(
                    'Program',
                    values:
                        discoverPeers
                            .map((peer) => peer.degreeProgram)
                            .toSet()
                            .toList()
                          ..sort(),
                    value: _program,
                    onChanged: (value) => setState(() => _program = value),
                  ),
                  PillFilter(
                    'Semester',
                    values: const ['3rd', '5th', '6th', '7th'],
                    value: _semester,
                    onChanged: (value) => setState(() => _semester = value),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (peers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No peers match your search.'),
          ),
        for (final peer in peers)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: _PeerCard(
              peer: peer,
              summary: widget.directory.reviewSummary(peer),
              favorite: _favorites.contains(peer),
              onOpen: () => _openPeer(peer),
              onFavorite: () => _toggleFavorite(peer),
              onOpenReviews: () => _openReviews(peer),
            ),
          ),
      ],
    );
  }

  void _submitSearch() {
    FocusScope.of(context).unfocus();
    setState(() => _query = _search.text.trim().toLowerCase());
  }

  Widget _sessionList() {
    final ordered = [..._sessions]
      ..sort((left, right) => right.start.compareTo(left.start));
    final visible = ordered.where(
      (session) =>
          (_status == null || session.status.label == _status) &&
          (_sessionCourse == null || session.subject == _sessionCourse) &&
          (_duration == null ||
              '${session.duration.inMinutes} minutes' == _duration),
    );
    return ListView(
      children: [
        _listHeader(
          title: 'Session History',
          children: [
            FilterRow(
              children: [
                PillFilter(
                  'Status',
                  values: [
                    for (final status in SessionStatus.values) status.label,
                  ],
                  value: _status,
                  onChanged: (value) => setState(() => _status = value),
                ),
                PillFilter(
                  'Course',
                  values: _sessions
                      .map((session) => session.subject)
                      .toSet()
                      .toList(),
                  value: _sessionCourse,
                  onChanged: (value) => setState(() => _sessionCourse = value),
                ),
                PillFilter(
                  'Duration',
                  values: const ['60 minutes', '75 minutes'],
                  value: _duration,
                  onChanged: (value) => setState(() => _duration = value),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No sessions match these filters.'),
          ),
        for (final session in visible)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 9),
            child: HistoryCard(
              session: session,
              onOpen: () => _openSession(session),
            ),
          ),
      ],
    );
  }

  Widget _listHeader({required String title, required List<Widget> children}) =>
      ColoredBox(
        color: TandemColors.segment,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 3, 17, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [_PageTitle(title), ...children],
          ),
        ),
      );
}

class _TopBar extends StatelessWidget implements PreferredSizeWidget {
  const _TopBar({required this.credits, required this.onNotifications});

  final int credits;
  final VoidCallback onNotifications;

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) => AppBar(
    automaticallyImplyLeading: false,
    toolbarHeight: preferredSize.height,
    titleSpacing: 0,
    backgroundColor: TandemColors.segment,
    foregroundColor: TandemColors.ink,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    titleTextStyle: Theme.of(context).textTheme.bodyMedium,
    title: Padding(
      padding: const EdgeInsets.fromLTRB(18, 7, 8, 7),
      child: Row(
        children: [
          const TandemWordmark(size: 27),
          const Spacer(),
          Tooltip(
            message: 'Credits',
            child: DecoratedBox(
              decoration: const ShapeDecoration(
                color: Color(0xFFF2F5F5),
                shape: StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Row(
                  spacing: 5,
                  children: [
                    const TandemIcon(
                      TandemGlyph.credits,
                      color: Color(0xFF174479),
                      size: 18,
                    ),
                    Text('$credits', semanticsLabel: '$credits credits'),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onNotifications,
            icon: const TandemIcon(
              TandemGlyph.notifications,
              size: 28,
              color: TandemColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class _PageTitle extends StatelessWidget {
  const _PageTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: TandemColors.ink,
      fontSize: 26,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _PeerCard extends StatelessWidget {
  const _PeerCard({
    required this.peer,
    required this.summary,
    required this.favorite,
    required this.onOpen,
    required this.onFavorite,
    required this.onOpenReviews,
  });

  final Peer peer;
  final ({int count, double? rating}) summary;
  final bool favorite;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final VoidCallback onOpenReviews;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFEDEDED),
    borderRadius: BorderRadius.circular(23),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 13, 10, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 13,
              children: [
                PeerPortrait(peer: peer, radius: 31, showPresence: true),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        peer.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(peer.program, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                PeerReviewSummary(
                  key: ValueKey('reviews-${peer.name}'),
                  rating: summary.rating,
                  count: summary.count,
                  onPressed: onOpenReviews,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      _subject('Teaches', peer.teaches.join(' • ')),
                      _subject('Needs Help', peer.needsHelp.join(' • ')),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: favorite
                      ? 'Remove ${peer.name} from matches'
                      : 'Save ${peer.name} to matches',
                  onPressed: onFavorite,
                  color: TandemColors.orange,
                  iconSize: 19,
                  icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _subject(String label, String value) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label: ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: value),
      ],
    ),
    style: const TextStyle(fontSize: 13, height: 1.33),
  );
}
