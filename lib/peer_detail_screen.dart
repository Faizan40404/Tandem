import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'peer_reviews_screen.dart';
import 'screen_widgets.dart';
import 'session_request_screen.dart';
import 'tandem_theme.dart';

class PeerDetailScreen extends StatelessWidget {
  const PeerDetailScreen({
    super.key,
    required this.peer,
    required this.rating,
    required this.reviewCount,
    required this.onOpenReviews,
    required this.activeSessions,
    required this.credits,
  });

  final Peer peer;
  final double? rating;
  final int reviewCount;
  final VoidCallback onOpenReviews;
  final List<TutoringSession> activeSessions;
  final int credits;

  Future<void> _request(BuildContext context) async {
    final request = await Navigator.of(context).push<SessionRequest>(
      MaterialPageRoute<SessionRequest>(
        builder: (_) => SessionRequestScreen(
          peer: peer,
          rating: rating,
          activeSessions: activeSessions,
          credits: credits,
        ),
      ),
    );
    if (context.mounted && request != null) Navigator.pop(context, request);
  }

  @override
  Widget build(BuildContext context) {
    final about = peer.about;
    return Scaffold(
      appBar: const TandemHeader('Peer Details'),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 36, 10, 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 12, 18),
                    child: Row(
                      spacing: 14,
                      children: [
                        PeerPortrait(peer: peer, radius: 34),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 3,
                            children: [
                              Text(
                                peer.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                peer.fullProgram ?? peer.program,
                                style: _secondary,
                              ),
                              const SizedBox(height: 4),
                              PeerReviewSummary(
                                rating: rating,
                                count: reviewCount,
                                onPressed: onOpenReviews,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: TandemColors.line),
                  if (about != null)
                    _section(
                      'About ${peer.name.split(' ').first}',
                      Text(about, style: _secondary),
                      padding: const EdgeInsets.fromLTRB(11, 22, 11, 21),
                    ),
                  if (about != null)
                    const Divider(height: 1, color: TandemColors.line),
                  _section(
                    'Can teach',
                    _subjects(peer.teaches, const Color(0xFFC9E4CA)),
                  ),
                  _section(
                    'Wants help with',
                    _subjects(peer.needsHelp, const Color(0xFFFFC9C9)),
                  ),
                  const Divider(height: 1, color: TandemColors.line),
                  _section(
                    'Availability',
                    Text(
                      peer.availability ??
                          'Discuss a time in your session request.',
                      style: _secondary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
              child: FilledButton(
                onPressed: () => _request(context),
                child: const Text('Request a session'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _secondary = TextStyle(
    color: TandemColors.muted,
    fontSize: 12,
    height: 1.3,
  );

  Widget _section(
    String title,
    Widget content, {
    EdgeInsets padding = const EdgeInsets.fromLTRB(11, 13, 11, 11),
  }) => Padding(
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        content,
      ],
    ),
  );

  Widget _subjects(List<String> courses, Color background) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final course in courses)
        DecoratedBox(
          decoration: ShapeDecoration(
            color: background,
            shape: const StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              course,
              style: const TextStyle(fontSize: 12, color: TandemColors.ink),
            ),
          ),
        ),
    ],
  );
}
