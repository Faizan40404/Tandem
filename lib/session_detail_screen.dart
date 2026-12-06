import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'peer_reviews_screen.dart';
import 'profile_screen.dart';
import 'screen_widgets.dart';
import 'session_request_screen.dart';
import 'tandem_theme.dart';

class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.session, required this.onOpen});

  final TutoringSession session;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final givesCredit = session.credit > 0;
    final creditColor = givesCredit
        ? const Color(0xFF07821C)
        : const Color(0xFFD02927);
    final statusColor = switch (session.status) {
      SessionStatus.upcoming => const Color(0xFFC52625),
      SessionStatus.completed => const Color(0xFF14821E),
      SessionStatus.ongoing => const Color(0xFF9A7400),
    };
    final statusIcon = switch (session.status) {
      SessionStatus.upcoming => Icons.calendar_today_outlined,
      SessionStatus.completed => Icons.check_circle_outline,
      SessionStatus.ongoing => Icons.schedule,
    };
    return Material(
      color: givesCredit ? const Color(0xFFE5F0E1) : const Color(0xFFFBE7E4),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          child: Row(
            spacing: 10,
            children: [
              PeerPortrait(peer: session.peer, radius: 26),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.peer.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      MaterialLocalizations.of(context)
                          .formatFullDate(session.start),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    '${givesCredit ? '+' : ''}${session.credit}',
                    style: TextStyle(
                      color: creditColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text('Credit', style: TextStyle(fontSize: 11)),
                ],
              ),
              Icon(
                statusIcon,
                color: statusColor,
                semanticLabel: session.status.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({
    super.key,
    required this.session,
    required this.profile,
    required this.onOpenReviews,
    required this.onReviewSaved,
  });

  final TutoringSession session;
  final StudentProfile profile;
  final VoidCallback onOpenReviews;
  final ValueChanged<SessionReview> onReviewSaved;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  Future<void> _writeReview() async {
    final review = await Navigator.of(context).push<SessionReview>(
      MaterialPageRoute<SessionReview>(
        builder: (_) => ReviewScreen(peer: widget.session.peer),
      ),
    );
    if (!mounted || review == null) return;
    setState(() => widget.onReviewSaved(review));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final profile = widget.profile;
    final end = session.start.add(session.duration);
    final review = session.review;
    final message = session.message;
    return Scaffold(
      appBar: const TandemHeader('Session Detail'),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6DDDE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  spacing: 7,
                  children: [
                    _participant(
                      ProfileAvatar(profile: profile, radius: 29),
                      profile.name,
                      profile.academicDetails,
                      session.credit > 0 ? 'Tutor' : 'Tutee',
                    ),
                    _participant(
                      PeerPortrait(peer: session.peer, radius: 29),
                      session.peer.name,
                      session.peer.program,
                      session.credit > 0 ? 'Tutee' : 'Tutor',
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Material(
                      color: const Color(0xFFE0E5E5),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 13, 16, 17),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Session Info',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Divider(height: 9, color: Color(0xFFF1F4F4)),
                            Expanded(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                spacing: 13,
                                children: [
                                  _info(
                                    Icons.menu_book_outlined,
                                    'Course',
                                    session.subject,
                                  ),
                                  _info(
                                    Icons.notes,
                                    'Topic',
                                    session.topic ?? session.subject,
                                  ),
                                  _info(
                                    Icons.calendar_month_outlined,
                                    'Date',
                                    MaterialLocalizations.of(context)
                                        .formatFullDate(session.start),
                                  ),
                                  _info(
                                    Icons.watch_later,
                                    'Time',
                                    '${TimeOfDay.fromDateTime(session.start).format(context)} to '
                                        '${TimeOfDay.fromDateTime(end).format(context)}',
                                  ),
                                  if (message != null && message.isNotEmpty)
                                    _info(
                                      Icons.chat_bubble_outline,
                                      'Message',
                                      message,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (review != null) ...[
                    const SizedBox(height: 12),
                    PeerReviewCard(
                      name: profile.name,
                      avatar: ProfileAvatar(profile: profile, radius: 24),
                      stars: review.stars,
                      text: review.text,
                      age: 'Your review',
                    ),
                    OutlinedButton(
                      onPressed: widget.onOpenReviews,
                      child: const Text('Peer Reviews'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          session.status == SessionStatus.completed && review == null
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: FilledButton(
                onPressed: _writeReview,
                child: const Text('Write a Review'),
              ),
            )
          : session.status.isActive
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(14, 6, 14, 15),
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Cancel booking'),
              ),
            )
          : null,
    );
  }

  Widget _participant(
    Widget image,
    String name,
    String subtitle,
    String role,
  ) => Material(
    color: const Color(0xFFEFF1F1),
    borderRadius: BorderRadius.circular(18),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        spacing: 12,
        children: [
          image,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: const ShapeDecoration(
                    color: TandemColors.ink,
                    shape: StadiumBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    child: Text(
                      role,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _info(IconData icon, String title, String content) => Row(
    spacing: 12,
    children: [
      Icon(icon, color: TandemColors.ink, size: 28),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(content),
          ],
        ),
      ),
    ],
  );
}

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.peer});

  final Peer peer;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  String _text = '';
  int _stars = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TandemHeader('Study Experience'),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      children: [
        const Text(
          'How was your experience?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                tooltip: '$star ${star == 1 ? 'star' : 'stars'}',
                onPressed: () => setState(() => _stars = star),
                color: const Color(0xFFAD7500),
                icon: Icon(
                  star <= _stars ? Icons.star : Icons.star_border,
                  size: 31,
                ),
              ),
          ],
        ),
        const SizedBox(height: 25),
        OutlineField(
          'Tell additional details (optional)',
          hint: 'Share your experience with ${widget.peer.name}…',
          lines: 5,
          onChanged: (value) => _text = value,
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: _stars == 0
                    ? null
                    : () => Navigator.pop(context, (
                        stars: _stars,
                        text: _text.trim(),
                      )),
                child: const Text('Submit'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
