import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tandem/main.dart';
import 'package:tandem/peer_reviews_screen.dart';
import 'package:tandem/screen_widgets.dart';
import 'package:tandem/tandem_theme.dart';

Future<void> startApp(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  bool skip = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(const TandemApp());
  expect(find.text('Loading'), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pumpAndSettle();
  if (skip) await tapText(tester, 'Skip');
}

Future<void> tapText(WidgetTester tester, String label) async {
  final button = find.text(label).last;
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester, {bool admin = false}) async {
  if (admin) await tapText(tester, 'Admin');
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.first, 'student@example.com');
  await tester.enterText(fields.last, 'demo-password');
  await tapText(tester, 'Log In');
}

void main() {
  testWidgets('orange buttons are outlined during a press', (tester) async {
    await startApp(tester, skip: false);

    Future<void> checkPress(Finder button, String label) async {
      final material = find
          .descendant(of: button, matching: find.byType(Material))
          .first;
      Color? background() => tester.widget<Material>(material).color;
      BorderSide border() =>
          (tester.widget<Material>(material).shape! as OutlinedBorder).side;
      Color? textColor() =>
          DefaultTextStyle.of(tester.element(find.text(label))).style.color;

      expect(background(), TandemColors.orange);
      expect(textColor(), Colors.white);

      final press = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 120));
      expect(background(), Colors.transparent);
      expect(textColor(), TandemColors.orange);
      expect(border().color, TandemColors.orange);
      expect(border().style, BorderStyle.solid);

      await press.cancel();
      await tester.pumpAndSettle();
      expect(background(), TandemColors.orange);
      expect(textColor(), Colors.white);
      expect(border(), BorderSide.none);
    }

    await checkPress(find.widgetWithText(FilledButton, 'Next'), 'Next');
    await tapText(tester, 'Skip');
    await checkPress(find.widgetWithText(TextButton, 'User'), 'User');
  });

  testWidgets('raises the loading bars in order before onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(const TandemApp());

    double height(Color color) =>
        tester.getSize(find.byKey(ValueKey(color))).height;

    void expectTallest(Color color) {
      for (final other in [
        TandemColors.gray,
        TandemColors.ink,
        TandemColors.orange,
      ]) {
        if (other != color) expect(height(color), greaterThan(height(other)));
      }
    }

    expectTallest(TandemColors.orange);
    await tester.pump(const Duration(milliseconds: 530));
    expectTallest(TandemColors.gray);
    await tester.pump(const Duration(milliseconds: 530));
    expectTallest(TandemColors.ink);
    await tester.pump(const Duration(milliseconds: 530));
    expectTallest(TandemColors.orange);
    expect(find.text('Loading'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('Get the help you need'), findsOneWidget);
    expect(find.text('Loading'), findsNothing);
  });

  testWidgets('student tab headers cover the status bar inset', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPadding);
    await startApp(tester);
    await login(tester);

    for (final tab in ['Explore', 'Matches', 'Sessions', 'Profile']) {
      await tapText(tester, tab);
      final appBar = find.byType(AppBar);
      final title = find.descendant(
        of: appBar,
        matching: find.text(tab == 'Profile' ? 'My Profile' : 'Tandem'),
      );
      expect(tester.getTopLeft(appBar).dy, 0);
      expect(tester.getTopLeft(title).dy, greaterThanOrEqualTo(24));
    }
  });

  testWidgets('weekly availability uses time entry without a mode switch', (
    tester,
  ) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Profile');
    await tapText(tester, 'Manage your weekly Availability');
    await tapText(tester, 'Monday');
    await tester.tap(find.byTooltip('Edit Monday availability'));
    await tester.pumpAndSettle();

    final dialog = find.byType(TimePickerDialog);
    for (final title in ['Start time', 'End time']) {
      expect(
        find.descendant(of: dialog, matching: find.text(title)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.byType(TextFormField)),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: dialog, matching: find.byType(IconButton)),
        findsNothing,
      );
      await tapText(tester, 'OK');
    }

    expect(find.text('11:00 AM to 2:00 PM'), findsOneWidget);
    await tapText(tester, 'Confirm');
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('opens Manage Accounts as the only admin screen', (tester) async {
    await startApp(tester);
    await login(tester, admin: true);
    expect(find.text('Manage Accounts'), findsOneWidget);
    expect(find.text('Sessions'), findsNothing);
    expect(find.text('Sheraz Khan'), findsOneWidget);
    await tapText(tester, 'Sheraz Khan');
    final sherazCard = find.byKey(const ValueKey('Sheraz Khan'));
    final visibleLabels = tester.widgetList<Text>(
      find.descendant(of: sherazCard, matching: find.byType(Text)),
    );
    expect(
      visibleLabels.map((text) => text.data ?? text.textSpan?.toPlainText()),
      unorderedEquals([
        'Sheraz Khan',
        'Activated 1 year ago',
        '★ 5.0',
        'Reports: 0',
        'Active',
        'Warned',
        'Suspended',
      ]),
    );
    await tapText(tester, 'Sheraz Khan');
    final accounts = find.byType(Scrollable).first;
    for (final name in [
      'Sara Khan',
      'Shanzey Aly',
      'Sara Nadeem',
      'Adil Ali',
    ]) {
      await tester.scrollUntilVisible(
        find.text(name),
        140,
        scrollable: accounts,
      );
      expect(find.text(name), findsOneWidget);
    }
    tester.state<ScrollableState>(accounts).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter by Status'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Suspended');
    expect(find.text('Naeem Qureshi'), findsOneWidget);
    expect(find.text('Sheraz Khan'), findsNothing);
    await tapText(tester, 'Naeem Qureshi');
    expect(
      find.byWidgetPredicate((widget) => widget is SegmentedButton),
      findsOneWidget,
    );
    await tapText(tester, 'Warned');
    expect(find.text('Naeem Qureshi'), findsNothing);
  });

  testWidgets(
    'the clock marks ongoing sessions and cancellation removes them',
    (tester) async {
      await startApp(tester);
      await login(tester);
      await tapText(tester, 'Sessions');
      await tester.tap(find.byTooltip('Filter by Status'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelled'), findsNothing);
      await tapText(tester, 'Ongoing');

      expect(find.text('Yunas Masih'), findsOneWidget);
      expect(find.text('Amna Batool'), findsNothing);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.schedule)).semanticLabel,
        'Ongoing',
      );
      await tapText(tester, 'Yunas Masih');
      await tapText(tester, 'Cancel booking');
      await tapText(tester, 'Cancel session');
      expect(find.text('Yunas Masih'), findsNothing);
      expect(find.text('No sessions match these filters.'), findsOneWidget);
    },
  );

  testWidgets('filters students and opens peer reviews on a compact phone', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568));
    await login(tester);

    final filters = [
      for (final label in ['Course', 'Program', 'Semester'])
        find.byTooltip('Filter by $label'),
    ];
    final peerList = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(
      filters.map((filter) => tester.getTopLeft(filter).dy).toSet(),
      hasLength(1),
    );
    final courseFilter = tester.widget<PillFilter>(
      find.ancestor(of: filters.first, matching: find.byType(PillFilter)),
    );
    expect(courseFilter.values, hasLength(8));
    await tester.tap(filters.first);
    await tester.pumpAndSettle();
    await tapText(tester, 'DLD');
    expect(find.text('Sheraz Khan'), findsOneWidget);
    expect(find.text('Kainat Ameen'), findsNothing);
    await tester.tap(filters.first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Course');

    await tester.tap(filters[1]);
    await tester.pumpAndSettle();
    await tapText(tester, 'BS SE');
    expect(
      find.descendant(of: filters[1], matching: find.text('BS SE')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Kainat Ameen'),
      75,
      scrollable: peerList,
    );
    expect(find.text('Kainat Ameen'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Abdul Hakeem'),
      75,
      scrollable: peerList,
    );
    expect(find.text('Abdul Hakeem'), findsOneWidget);
    expect(find.text('Sheraz Khan'), findsNothing);
    expect(find.text('Sara Khan'), findsNothing);

    tester.state<ScrollableState>(peerList).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(filters[1]);
    await tester.pumpAndSettle();
    await tapText(tester, 'Program');
    expect(
      find.descendant(of: filters[1], matching: find.text('Program')),
      findsOneWidget,
    );
    final reviews = find.byKey(const ValueKey('reviews-Sara Khan'));
    await tester.scrollUntilVisible(reviews, 160, scrollable: peerList);
    expect(find.text('BS EE (6th Semester)'), findsOneWidget);
    await tester.tap(reviews);
    await tester.pumpAndSettle();
    expect(find.byType(PeerReviewsScreen), findsOneWidget);
    expect(find.text('Amna Batool'), findsOneWidget);

    final review = find.textContaining('Overall, a decent learning experience');
    final excerpt = tester.widget<Text>(review).data!;
    expect(excerpt, endsWith('…'));
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(review).data,
      endsWith('the pace felt a bit fast.'),
    );
    await tester.tap(find.byTooltip('Filter by Reviews'));
    await tester.pumpAndSettle();
    await tapText(tester, '4 stars');
    expect(find.text('Kainat Ameen'), findsOneWidget);
    expect(find.text('Amna Batool'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding advances and login validates on a compact phone', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), skip: false);
    expect(find.text('Get the help you need'), findsOneWidget);
    await tapText(tester, 'Next');
    expect(find.text('Pass your Help onto Others'), findsOneWidget);
    await tapText(tester, 'Back');
    expect(find.text('Get the help you need'), findsOneWidget);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Finish');
    await tapText(tester, 'Log In');
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('accepts terms, verifies email, and sets up a student profile', (
    tester,
  ) async {
    await startApp(tester);
    await tapText(tester, 'No account? Sign Up');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ahmed Ali');
    await tester.enterText(fields.at(1), 'name@university.edu.pk');
    await tester.enterText(fields.at(2), 'preview-password');
    await tester.enterText(fields.at(3), 'different-password');
    await tapText(tester, 'Sign Up');
    expect(find.text('Passwords must match.'), findsOneWidget);
    await tester.enterText(fields.at(3), 'preview-password');
    await tapText(tester, 'Sign Up');
    expect(find.text('Terms and Conditions'), findsOneWidget);
    await tapText(tester, 'Agree & Continue');
    expect(find.text('Verify your email'), findsOneWidget);
    for (final (index, digit) in '45687'.split('').indexed) {
      await tester.enterText(find.byType(TextField).at(index), digit);
    }
    await tapText(tester, 'Confirm email');
    expect(find.text('Email confirmed!'), findsOneWidget);
    await tapText(tester, 'Next');
    expect(find.text('Profile Setup'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -550));
    await tester.pumpAndSettle();
    await tapText(tester, 'Continue');
    await tapText(tester, 'Profile');
    expect(find.text('Ahmed Ali'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Log out');
    await login(tester, admin: true);
    await tester.scrollUntilVisible(
      find.text('Ahmed Ali'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Ahmed Ali');
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('name@university.edu.pk'), findsNothing);
  });

  testWidgets(
    'books and cancels a session, writes a review and opens student settings',
    (tester) async {
      await startApp(tester);
      await login(tester);
      expect(find.text('Tailor Study Partner\nto Your Needs'), findsOneWidget);

      await tester.tap(find.byTooltip('Save Sheraz Khan to matches'));
      await tapText(tester, 'Matches');
      expect(find.text('Find a study\npartner'), findsOneWidget);
      expect(find.text('Sheraz Khan'), findsOneWidget);
      expect(find.byTooltip('Remove Sheraz Khan from matches'), findsOneWidget);
      expect(find.byTooltip('Save Abdul Hakeem to matches'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('reviews-Abdul Hakeem')));
      await tester.pumpAndSettle();
      expect(find.byType(PeerReviewsScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tapText(tester, 'Sheraz Khan');
      expect(find.text('Peer Details'), findsOneWidget);
      expect(find.text('Mon · Wed    11:00 AM – 2:00 PM'), findsOneWidget);
      await tapText(tester, 'Request a session');
      expect(find.text('Session Request'), findsOneWidget);
      await tapText(tester, 'Send session request');
      expect(find.text('Select a course.'), findsOneWidget);
      await tapText(tester, 'Tutee');
      final course = find.byType(DropdownButtonFormField<String>);
      await tester.tap(course);
      await tester.pumpAndSettle();
      expect(find.text('Computer Architecture'), findsOneWidget);
      await tapText(tester, 'Computer Architecture');
      await tapText(tester, 'Tutor');
      await tester.tap(course);
      await tester.pumpAndSettle();
      await tapText(tester, 'DLD');
      await tester.enterText(find.byType(TextFormField).first, 'Interfaces');
      await tester.enterText(
        find.byType(TextFormField).last,
        'Please bring an example.',
      );
      await tapText(tester, 'Choose a date');
      final today = DateUtils.dateOnly(DateTime.now());
      final tomorrow = DateTime(today.year, today.month, today.day + 1);
      if (today.month != tomorrow.month) {
        await tester.tap(find.byTooltip('Next month'));
        await tester.pumpAndSettle();
      }
      await tapText(tester, '${tomorrow.day}');
      await tapText(tester, 'OK');
      await tapText(tester, 'Choose a time');
      await tapText(tester, 'OK');
      await tapText(tester, 'Send session request');
      expect(find.text('Session Request Sent!'), findsOneWidget);
      await tapText(tester, 'Explore More Peers');
      expect(find.text('Tailor Study Partner\nto Your Needs'), findsOneWidget);
      await tapText(tester, 'Sessions');
      expect(find.text('Session History'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Sheraz Khan'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tapText(tester, 'Sheraz Khan');
      expect(find.text('Session Detail'), findsOneWidget);
      expect(find.text('Interfaces'), findsOneWidget);
      expect(find.text('Please bring an example.'), findsOneWidget);
      await tapText(tester, 'Cancel booking');
      final keep = find.widgetWithText(FilledButton, 'Keep session');
      final cancel = find.widgetWithText(FilledButton, 'Cancel session');
      expect(
        tester.widget<FilledButton>(keep).style?.backgroundColor?.resolve({}),
        const Color(0xFFE2E5E5),
      );
      expect(
        tester.widget<FilledButton>(cancel).style?.backgroundColor?.resolve({}),
        Theme.of(tester.element(cancel)).colorScheme.error,
      );
      await tapText(tester, 'Keep session');
      expect(find.text('12'), findsOneWidget);
      await tapText(tester, 'Sheraz Khan');
      await tapText(tester, 'Cancel booking');
      await tapText(tester, 'Cancel session');
      expect(find.text('Sheraz Khan'), findsNothing);
      expect(find.text('13'), findsOneWidget);

      await tapText(tester, 'Shanzey Aly');
      expect(find.text('Tutee'), findsOneWidget);
      expect(find.text('BS IT (4th Semester)'), findsOneWidget);
      final infoPanel = find
          .ancestor(
            of: find.text('Session Info'),
            matching: find.byType(Material),
          )
          .first;
      expect(
        tester.getTopLeft(find.text('Write a Review')).dy -
            tester.getBottomLeft(infoPanel).dy,
        lessThan(45),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tapText(tester, 'Anshara Adnan');
      await tapText(tester, 'Write a Review');
      expect(find.text('Study Experience'), findsOneWidget);
      await tester.tap(find.byTooltip('5 stars'));
      await tester.enterText(find.byType(TextFormField), 'Clear explanation.');
      await tapText(tester, 'Submit');
      expect(find.text('Session Detail'), findsOneWidget);
      await tapText(tester, 'Clear…');
      expect(find.text('Clear explanation.'), findsOneWidget);
      await tapText(tester, 'Peer Reviews');
      expect(find.byType(PeerReviewsScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Profile');
      expect(find.text('My Profile'), findsOneWidget);
      await tapText(tester, 'Edit Profile');
      expect(find.text('Use initials instead'), findsNothing);
      expect(find.text('Change Profile Picture'), findsOneWidget);
      await tapText(tester, 'Calculus');
      expect(find.text('Edit course'), findsOneWidget);
      final dialog = find.byType(AlertDialog);
      await tester.enterText(
        find.descendant(of: dialog, matching: find.byType(TextFormField)),
        'Calculus I',
      );
      await tester.tap(
        find.descendant(of: dialog, matching: find.text('Save')),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save'),
        170,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tapText(tester, 'Save');
      expect(find.text('Calculus I'), findsOneWidget);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Privacy & security');
      expect(find.text('Privacy and Security'), findsOneWidget);
      await tapText(tester, 'Change Password');
      expect(find.text('Change Password'), findsOneWidget);
    },
  );
}
