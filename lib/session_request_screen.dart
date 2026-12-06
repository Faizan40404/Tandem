import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'screen_widgets.dart';
import 'tandem_theme.dart';

typedef SessionRequest = ({
  String subject,
  String topic,
  String message,
  DateTime start,
  bool needsTutor,
});

class PeerPortrait extends StatelessWidget {
  const PeerPortrait({
    super.key,
    required this.peer,
    required this.radius,
    this.showPresence = false,
  });

  final Peer peer;
  final double radius;
  final bool showPresence;

  @override
  Widget build(BuildContext context) {
    final avatar = _avatar();
    if (!showPresence || !peer.isOnline) return avatar;
    return Stack(
      children: [
        avatar,
        Positioned(
          right: 3,
          bottom: 2,
          child: Semantics(
            label: 'Online',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF188944),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white),
              ),
              child: const SizedBox.square(dimension: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _avatar() {
    final portrait = peer.portrait;
    if (portrait != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage('assets/images/$portrait.jpg'),
      );
    }
    final initials = peer.name
        .split(' ')
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F8),
        shape: BoxShape.circle,
        border: Border.all(color: TandemColors.ink),
      ),
      child: Text(
        initials,
        style: TextStyle(fontSize: radius * .58, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class SessionRequestScreen extends StatefulWidget {
  const SessionRequestScreen({
    super.key,
    required this.peer,
    required this.rating,
    required this.activeSessions,
    required this.credits,
  });

  final Peer peer;
  final double? rating;
  final List<TutoringSession> activeSessions;
  final int credits;

  @override
  State<SessionRequestScreen> createState() => _SessionRequestScreenState();
}

class _SessionRequestScreenState extends State<SessionRequestScreen> {
  static const _selectionStyle = TextStyle(
    color: TandemColors.muted,
    fontSize: 14,
  );

  final _form = GlobalKey<FormState>();
  bool _needsTutor = true;
  String? _subject;
  String _topic = '';
  String _message = '';
  DateTime? _date;
  TimeOfDay? _time;

  void _selectRole(bool needsTutor) {
    if (needsTutor == _needsTutor) return;
    setState(() {
      _needsTutor = needsTutor;
      _subject = null;
    });
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = _date;
    final date = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
      initialDate: selected == null || selected.isBefore(today)
          ? today
          : selected,
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 11, minute: 0),
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (mounted && time != null) setState(() => _time = time);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _send() {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final subject = _subject;
    final date = _date;
    final time = _time;
    if (subject == null) return;
    if (date == null || time == null) {
      _showError('Choose your preferred date and time.');
      return;
    }
    final start = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!start.isAfter(DateTime.now())) {
      _showError('Choose a time in the future.');
      return;
    }
    final end = start.add(TutoringSession.defaultDuration);
    if (widget.activeSessions.any(
      (session) =>
          start.isBefore(session.start.add(session.duration)) &&
          session.start.isBefore(end),
    )) {
      _showError('You have another session at that time.');
      return;
    }
    if (_needsTutor && widget.credits < 1) {
      _showError('You need 1 credit to request a tutor.');
      return;
    }
    Navigator.pop<SessionRequest>(context, (
      subject: subject,
      topic: _topic.trim(),
      message: _message.trim(),
      start: start,
      needsTutor: _needsTutor,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final peer = widget.peer;
    final rating = widget.rating;
    final firstName = peer.name.split(' ').first;
    final date = _date;
    final subjects = _needsTutor ? peer.teaches : peer.needsHelp;
    return Scaffold(
      appBar: const TandemHeader('Session Request'),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Form(
                key: _form,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: const ShapeDecoration(
                        color: Color(0xFFF4F7F8),
                        shape: StadiumBorder(
                          side: BorderSide(color: Colors.black87),
                        ),
                      ),
                      child: Row(
                        spacing: 12,
                        children: [
                          PeerPortrait(peer: peer, radius: 24),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  peer.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Peer ${_needsTutor ? 'tutor' : 'tutee'}'
                                  '${rating == null ? '' : ' · ${rating.toStringAsFixed(1)} ★'}',
                                  style: const TextStyle(
                                    color: TandemColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _field(
                      'Course',
                      DropdownButtonFormField<String>(
                        key: ValueKey(_needsTutor),
                        initialValue: _subject,
                        isExpanded: true,
                        style: _selectionStyle,
                        decoration: OutlineField.decoration(
                          hint: 'Select a course',
                        ),
                        items: [
                          for (final course in subjects)
                            DropdownMenuItem(
                              value: course,
                              child: Text(
                                course,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) => _subject = value,
                        validator: (value) =>
                            value == null ? 'Select a course.' : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlineField(
                      'Topic to cover',
                      hint: 'e.g. Integration techniques',
                      onChanged: (value) => _topic = value,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a topic.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _field(
                      'Session Role',
                      Row(
                        spacing: 10,
                        children: [
                          _roleButton('Tutor', true),
                          _roleButton('Tutee', false),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _field(
                      'Preferred date',
                      _picker(
                        date == null
                            ? 'Choose a date'
                            : MaterialLocalizations.of(context)
                                  .formatMediumDate(date),
                        _pickDate,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _field(
                      'Preferred time',
                      _picker(
                        _time?.format(context) ?? 'Choose a time',
                        _pickTime,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlineField(
                      'Message to $firstName (optional)',
                      hint: 'Tell them what you would like to work on…',
                      onChanged: (value) => _message = value,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: FilledButton(
                onPressed: _send,
                child: const Text('Send session request'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 5,
    children: [OutlineField.labelText(label), child],
  );

  Widget _roleButton(String title, bool needsTutor) {
    final selected = _needsTutor == needsTutor;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: () => _selectRole(needsTutor),
        style: OutlinedButton.styleFrom(
          minimumSize: Size(needsTutor ? 106 : 86, 30),
          foregroundColor: selected ? TandemColors.link : TandemColors.muted,
          backgroundColor: selected ? const Color(0xFFEAF3FA) : Colors.white,
          side: const BorderSide(color: Colors.black87),
          visualDensity: VisualDensity.compact,
        ),
        child: Text(title, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _picker(String label, VoidCallback onPressed) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: TandemColors.muted,
      side: const BorderSide(color: Colors.black87),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      minimumSize: const Size(0, 45),
    ),
    child: Text(label, style: _selectionStyle),
  );
}
