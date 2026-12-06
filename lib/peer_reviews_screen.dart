import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'profile_screen.dart';
import 'screen_widgets.dart';
import 'session_request_screen.dart';
import 'student_directory.dart';
import 'tandem_theme.dart';

class PeerReviewSummary extends StatelessWidget {
  const PeerReviewSummary({
    super.key,
    required this.rating,
    required this.count,
    required this.onPressed,
    this.compact = false,
  });

  final double? rating;
  final int count;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final displayRating = rating?.toStringAsFixed(1);
    final reviewCount = '$count ${count == 1 ? 'review' : 'reviews'}';
    final label =
        'Peer Reviews, '
        '${displayRating == null ? 'unrated' : '$displayRating stars'}, $reviewCount';
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: TandemColors.muted,
        padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 0),
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerLeft,
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      child: compact
          ? Semantics(
              label: label,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 3,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFDFAC00),
                    size: 20,
                  ),
                  ExcludeSemantics(child: Text(displayRating ?? '—')),
                ],
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFDFAC00),
                  size: 16,
                ),
                Text(
                  displayRating == null
                      ? reviewCount
                      : '$displayRating  ·  $reviewCount',
                  semanticsLabel: label,
                ),
              ],
            ),
    );
  }
}

class PeerReviewsScreen extends StatefulWidget {
  const PeerReviewsScreen({
    super.key,
    required this.peer,
    required this.viewer,
    required this.writtenReviews,
  });

  final Peer peer;
  final StudentProfile viewer;
  final List<StudentReview> writtenReviews;

  @override
  State<PeerReviewsScreen> createState() => _PeerReviewsScreenState();
}

class _PeerReviewsScreenState extends State<PeerReviewsScreen> {
  static const _ratings = [
    '5 stars',
    '4 stars',
    '3 stars',
    '2 stars',
    '1 star',
  ];
  String? _rating;

  bool _matches(int stars) => _rating == null || _rating == _ratings[5 - stars];

  @override
  Widget build(BuildContext context) {
    final entries = demoReviewsFor(widget.peer);
    final cards = [
      for (final (index, review) in widget.writtenReviews.indexed)
        if (_matches(review.review.stars))
          PeerReviewCard(
            key: ValueKey(('written', index)),
            name: review.author.name,
            avatar: ProfileAvatar(profile: review.author, radius: 28),
            stars: review.review.stars,
            text: review.review.text,
            age: review.author.email == widget.viewer.email
                ? 'Your review'
                : null,
          ),
      for (final (index, review) in entries.indexed)
        if (_matches(review.stars))
          PeerReviewCard(
            key: ValueKey(('demo', index)),
            name: review.reviewer.name,
            avatar: PeerPortrait(peer: review.reviewer, radius: 28),
            stars: review.stars,
            text: review.text,
            age: review.age,
          ),
    ];
    return Scaffold(
      appBar: const TandemHeader('Peer Reviews'),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: PillFilter(
                'Reviews',
                clearLabel: 'All reviews',
                values: _ratings,
                value: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                children: [
                  ...cards,
                  if (cards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _rating == null
                            ? 'No reviews for ${widget.peer.name} yet.'
                            : 'No reviews with $_rating.',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PeerReviewCard extends StatefulWidget {
  const PeerReviewCard({
    super.key,
    required this.name,
    required this.avatar,
    required this.stars,
    required this.text,
    this.age,
  });

  final String name;
  final Widget avatar;
  final int stars;
  final String text;
  final String? age;

  @override
  State<PeerReviewCard> createState() => _PeerReviewCardState();
}

class _PeerReviewCardState extends State<PeerReviewCard> {
  bool _expanded = false;

  String get _preview {
    final characters = widget.text.characters;
    final half = characters.take((characters.length + 1) ~/ 2).toString();
    final lastSpace = half.lastIndexOf(' ');
    final excerpt = lastSpace > 0 ? half.substring(0, lastSpace) : half;
    return '${excerpt.trimRight()}…';
  }

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 9),
    color: Colors.white,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xFFBCC3C4)),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            spacing: 12,
            children: [
              widget.avatar,
              Expanded(
                child: Text(
                  widget.name,
                  style: const TextStyle(
                    color: TandemColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Semantics(
                label: '${widget.stars} out of 5 stars',
                child: ExcludeSemantics(
                  child: Row(
                    spacing: 5,
                    children: [
                      for (var star = 1; star <= 5; star++)
                        Icon(
                          star <= widget.stars ? Icons.star : Icons.star_border,
                          size: 18,
                          color: const Color(0xFFA87800),
                        ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (widget.age case final age?)
                Text(
                  age,
                  style: const TextStyle(
                    color: TandemColors.gray,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
          if (widget.text.isNotEmpty)
            Material(
              color: const Color(0xFFEDEDED),
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                button: true,
                expanded: _expanded,
                hint: _expanded ? 'Collapse review' : 'Show the full review',
                child: InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Text(
                      _expanded ? widget.text : _preview,
                      style: const TextStyle(
                        color: TandemColors.gray,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
