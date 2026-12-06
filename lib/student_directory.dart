import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'profile_screen.dart';

typedef StudentReview = ({StudentProfile author, SessionReview review});
typedef _ReviewKey = ({String email, Peer peer, DateTime start});

class StudentDirectory {
  static const demoEmail = 'f240644@cfd.nu.edu.pk';

  final _profiles = {demoEmail: StudentProfile(email: demoEmail)};
  final _reviews = <_ReviewKey, SessionReview>{};

  Iterable<StudentProfile> get profiles => _profiles.values;

  StudentProfile? profileFor(String email) => _profiles[email.toLowerCase()];

  void saveProfile(StudentProfile profile) {
    _profiles[profile.email.toLowerCase()] = profile;
  }

  void removeProfile(String email) {
    final key = email.toLowerCase();
    _profiles.remove(key);
    _reviews.removeWhere((reviewKey, _) => reviewKey.email == key);
  }

  void saveReview(
    StudentProfile author,
    TutoringSession session,
    SessionReview review,
  ) {
    _reviews[_key(author, session)] = review;
  }

  SessionReview? reviewFor(StudentProfile author, TutoringSession session) =>
      _reviews[_key(author, session)];

  List<StudentReview> reviewsFor(Peer peer) => [
    for (final entry in _reviews.entries.toList().reversed)
      if (entry.key.peer == peer)
        (author: _profiles[entry.key.email]!, review: entry.value),
  ];

  ({int count, double? rating}) reviewSummary(Peer peer) {
    final stars = [
      for (final review in demoReviewsFor(peer)) review.stars,
      for (final review in reviewsFor(peer)) review.review.stars,
    ];
    return (
      count: stars.length,
      rating: stars.isEmpty
          ? peer.rating
          : stars.reduce((sum, rating) => sum + rating) / stars.length,
    );
  }

  _ReviewKey _key(StudentProfile author, TutoringSession session) => (
    email: author.email.toLowerCase(),
    peer: session.peer,
    start: session.start,
  );
}

class StudentDirectoryScope extends InheritedWidget {
  const StudentDirectoryScope({
    super.key,
    required this.directory,
    required super.child,
  });

  final StudentDirectory directory;

  static StudentDirectory of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<StudentDirectoryScope>()!
      .directory;

  @override
  bool updateShouldNotify(StudentDirectoryScope oldWidget) =>
      directory != oldWidget.directory;
}
