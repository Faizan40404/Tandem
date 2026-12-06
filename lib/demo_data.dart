class Peer {
  const Peer(
    this.name,
    this.program,
    this.teaches,
    this.needsHelp,
    this.rating,
    this.portrait, {
    this.about,
    this.availability,
    this.isOnline = false,
    this.fullProgram,
  });

  final String name;
  final String program;
  final List<String> teaches;
  final List<String> needsHelp;
  final double? rating;
  final String? portrait;
  final String? about;
  final String? availability;
  final bool isOnline;
  final String? fullProgram;

  String get degreeProgram => program.split(' (').first;

  bool matches(String query) => [
    name,
    program,
    ...teaches,
    ...needsHelp,
  ].any((text) => text.toLowerCase().contains(query));
}

const discoverPeers = [
  Peer(
    'Sheraz Khan',
    'BS CS (5th Semester)',
    ['DLD', 'COAL'],
    ['Computer Architecture'],
    5.0,
    'peer1',
    isOnline: true,
    about: 'I like working through digital logic and assembly problems with classmates.',
    availability: 'Mon · Wed    11:00 AM – 2:00 PM',
  ),
  Peer(
    'Kainat Ameen',
    'BS SE (3rd Semester)',
    ['Calculus', 'Multi-variable Calculus'],
    ['Linear Algebra'],
    5.0,
    'peer2',
    isOnline: true,
    about: 'I enjoy helping classmates find the steps that make a calculus problem click.',
    availability: 'Tue · Thu    2:00 PM – 5:00 PM',
  ),
  Peer(
    'Abdul Hakeem',
    'BS SE (7th Semester)',
    ['Diagram Design', 'Logic Design'],
    ['Engineering Economics'],
    3.0,
    'peer4',
    availability: 'Mon · Thu    3:00 PM – 6:00 PM',
  ),
  Peer(
    'Naeem Qureshi',
    'BS SE (7th Semester)',
    ['Entrepreneurship', 'Business Analytics'],
    ['Engineering Economics'],
    2.0,
    'session4',
    availability: 'Wed · Fri    10:00 AM – 1:00 PM',
  ),
  Peer(
    'Sara Khan',
    'BS EE (6th Semester)',
    ['PF', 'Calculus', 'OOP', 'DSA'],
    ['Artificial Intelligence', 'Computer Network'],
    4.8,
    null,
    about:
        'I enjoy breaking down difficult concepts and helping classmates '
        'prepare for exams. Friendly, patient, and happy to learn from others too.',
    availability: 'Mon · Wed · Fri    4:00 PM – 7:00 PM',
    fullProgram: 'BS Electrical Engineering · 6th Semester',
  ),
];

final suggestedPeers = [
  for (final name in ['Abdul Hakeem', 'Kainat Ameen', 'Naeem Qureshi'])
    discoverPeers.singleWhere((peer) => peer.name == name),
];

const demoPeers = [
  ...discoverPeers,
  Peer(
    'Anshara Adnan',
    'BS CS (5th Semester)',
    ['Linear Algebra', 'Programming'],
    ['Calculus'],
    5.0,
    'session1',
  ),
  Peer(
    'Hafiz Talut',
    'BS CS (5th Semester)',
    ['Programming'],
    ['Calculus'],
    5.0,
    'session3',
  ),
  Peer(
    'Ananya Patel',
    'BS CS (3rd Semester)',
    ['Databases'],
    ['Calculus'],
    5.0,
    'session8',
  ),
  Peer(
    'Amna Batool',
    'BS CS (5th Semester)',
    ['Calculus'],
    ['HCI'],
    5.0,
    'session5',
  ),
  Peer(
    'Yunas Masih',
    'BS CS (5th Semester)',
    ['Programming'],
    ['Calculus'],
    5.0,
    'session6',
  ),
  Peer(
    'Sadia Yasin',
    'BS CS (5th Semester)',
    ['Data Structures'],
    ['HCI'],
    5.0,
    null,
  ),
  Peer(
    'Shanzey Aly',
    'BS IT (4th Semester)',
    ['Programming'],
    ['Data Structures and Algorithms'],
    5.0,
    'session2',
  ),
  notificationSara,
  notificationZonia,
  notificationAbdul,
];

const notificationSara = Peer(
  'Sara Nadeem',
  '',
  ['Linear Algebra'],
  [],
  null,
  null,
);
const notificationZonia = Peer('Zonia Amer', '', [], [], null, null);
const notificationAbdul = Peer('Abdul Rauf', '', [], [], null, null);

typedef SessionReview = ({int stars, String text});

typedef DemoReview = ({Peer reviewer, int stars, String text, String age});

const _demoReviewEntries = <String, List<(String, int, String, String)>>{
  'Sara Khan': [
    (
      'Amna Batool',
      3,
      'Overall, a decent learning experience. The tutor was knowledgeable and the sessions were useful, but sometimes the pace felt a bit fast.',
      '1 hour ago',
    ),
    (
      'Kainat Ameen',
      4,
      'Really great tutor! Explains everything clearly and makes even difficult topics easy to understand. Very patient, helpful, and always willing to answer questions.',
      '2 days ago',
    ),
    (
      'Anshara Adnan',
      5,
      'An excellent tutor! Breaks down difficult ideas into simple steps and makes every lesson comfortable. Always patient, kind, and happy to go over examples again.',
      '15 days ago',
    ),
    (
      'Sheraz Khan',
      5,
      'The practice questions helped me spot where I was getting stuck.',
      '16 days ago',
    ),
    (
      'Hafiz Talut',
      5,
      'We worked through a coding example together and then I tried one on my own.',
      '18 days ago',
    ),
    (
      'Shanzey Aly',
      5,
      'The diagrams made the topic much easier to understand.',
      '20 days ago',
    ),
    (
      'Sadia Yasin',
      5,
      'Sara came prepared with examples and gave me time to ask questions.',
      '22 days ago',
    ),
    (
      'Ananya Patel',
      5,
      'I felt comfortable asking about the steps I had missed in class.',
      '24 days ago',
    ),
    (
      'Naeem Qureshi',
      5,
      'The problem we solved together finally made the formula click.',
      '25 days ago',
    ),
    (
      'Abdul Hakeem',
      5,
      'I appreciated getting feedback on my approach before seeing the answer.',
      '26 days ago',
    ),
    (
      'Yunas Masih',
      5,
      'The follow-up exercises were good practice for my quiz.',
      '28 days ago',
    ),
    (
      'Amna Batool',
      5,
      'The session gave me a clearer way to organize my revision notes.',
      '1 month ago',
    ),
  ],
  'Sheraz Khan': [
    (
      'Hafiz Talut',
      5,
      'The examples made it easier to see how interfaces work in practice.',
      '2 days ago',
    ),
    (
      'Anshara Adnan',
      5,
      'We worked from a truth table to the final circuit, one step at a time.',
      '5 days ago',
    ),
    (
      'Kainat Ameen',
      5,
      'Sheraz explained what each instruction did before we ran the code.',
      '9 days ago',
    ),
  ],
  'Kainat Ameen': [
    (
      'Amna Batool',
      5,
      'Kainat explained each step and checked that I could solve a similar question on my own.',
      '4 days ago',
    ),
    (
      'Shanzey Aly',
      5,
      'The graphs made the partial derivatives much easier to follow.',
      '8 days ago',
    ),
    (
      'Sheraz Khan',
      5,
      'We had enough time to practice both examples and check our answers.',
      '12 days ago',
    ),
  ],
  'Abdul Hakeem': [
    (
      'Sheraz Khan',
      3,
      'The diagrams were helpful. More time for practice would have made the session better.',
      '5 days ago',
    ),
    (
      'Kainat Ameen',
      4,
      'The walkthrough helped me understand the notation in the assignment.',
      '9 days ago',
    ),
    (
      'Hafiz Talut',
      2,
      'We ran out of time before I could try the diagram myself.',
      '2 weeks ago',
    ),
  ],
  'Naeem Qureshi': [
    (
      'Ananya Patel',
      2,
      'We covered the topic briefly, but I still had questions when the session ended.',
      '1 week ago',
    ),
    (
      'Abdul Hakeem',
      1,
      'I was looking for feedback on my own analysis and left with the same questions.',
      '2 weeks ago',
    ),
    (
      'Yunas Masih',
      3,
      'The example was relevant, though the practice section felt rushed.',
      '3 weeks ago',
    ),
  ],
  'Shanzey Aly': [
    (
      'Anshara Adnan',
      5,
      'Shanzey helped me trace the program and find an error I had missed.',
      '6 days ago',
    ),
    (
      'Hafiz Talut',
      5,
      'The practice exercise was a good way to check I understood the loop.',
      '8 days ago',
    ),
  ],
};

List<DemoReview> demoReviewsFor(Peer peer) {
  final entries = _demoReviewEntries[peer.name];
  if (entries == null) return const [];
  return [
    for (final (name, stars, text, age) in entries)
      (
        reviewer: demoPeers.singleWhere((student) => student.name == name),
        stars: stars,
        text: text,
        age: age,
      ),
  ];
}

enum SessionStatus {
  upcoming('Upcoming'),
  ongoing('Ongoing'),
  completed('Completed');

  const SessionStatus(this.label);

  final String label;

  bool get isActive => this != completed;
}

class TutoringSession {
  TutoringSession(
    this.peer,
    this.subject,
    this.start,
    this.status, {
    this.credit = -1,
    this.topic,
    this.message,
    this.duration = defaultDuration,
  });

  static const defaultDuration = Duration(minutes: 75);

  final Peer peer;
  final String subject;
  final DateTime start;
  final int credit;
  final String? topic;
  final String? message;
  final Duration duration;
  final SessionStatus status;
  SessionReview? review;
}
