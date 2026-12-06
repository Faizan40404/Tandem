import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'screen_widgets.dart';
import 'tandem_theme.dart';

typedef AvailabilityWindow = ({TimeOfDay start, TimeOfDay end});

class StudentProfile {
  static const rating = 4.2;

  StudentProfile({
    required this.email,
    this.name = 'Adil Ali',
    this.program = 'BS Computer Science',
    this.semester = '5th',
    this.about = 'CS student who enjoys learning new things, meeting people, and having good conversations. Always happy to share knowledge, learn from others, and make new friends! :)',
    this.photo = true,
    this.photoBytes,
    List<String>? teaches,
    List<String>? needs,
  }) : teaches = teaches ?? ['PF', 'Calculus', 'OOP', 'OS', 'Data Structures'],
       needs = needs ?? ['Computer Architecture', 'HCI'];

  final String email;
  final String name;
  final String program;
  final String semester;
  final String about;
  final bool photo;
  final Uint8List? photoBytes;
  final List<String> teaches;
  final List<String> needs;

  String get shortProgram => switch (program) {
    'BS Computer Science' => 'BS CS',
    'BS Software Engineering' => 'BS SE',
    'BS Electrical Engineering' => 'BS EE',
    'BS Information Technology' => 'BS IT',
    _ => program,
  };

  String get academicDetails =>
      program.isEmpty ? '' : '$shortProgram ($semester Semester)';
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.profile,
    required this.availability,
    required this.onEdit,
  });

  final StudentProfile profile;
  final Map<int, AvailabilityWindow> availability;
  final ValueChanged<StudentProfile> onEdit;

  Future<void> _edit(BuildContext context) async {
    final modified = await Navigator.of(context).push<StudentProfile>(
      MaterialPageRoute<StudentProfile>(
        builder: (_) =>
            ProfileEditor(profile: profile, availability: availability),
      ),
    );
    if (context.mounted && modified != null) onEdit(modified);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 11, 16, 19),
    children: [
      Material(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 5),
          child: Row(
            spacing: 13,
            children: [
              ProfileAvatar(profile: profile, radius: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (profile.program.isNotEmpty)
                      Text(profile.academicDetails, style: _meta),
                    Text(profile.email, style: _meta),
                    const Row(
                      spacing: 4,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Color(0xFFDFAC00),
                        ),
                        Flexible(
                          child: Text(
                            '${StudentProfile.rating} (12 reviews)',
                            style: _meta,
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: TandemColors.link,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: const Size(0, 25),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: const TextStyle(fontSize: 11),
                        ),
                        onPressed: () => _edit(context),
                        child: const Text('Edit Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      const Text(
        'About me:',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      Text(
        profile.about,
        style: const TextStyle(
          color: TandemColors.muted,
          fontSize: 12,
          height: 1.28,
        ),
      ),
      const Divider(height: 26),
      CourseList(
        'Courses I can teach',
        courses: profile.teaches,
        compact: true,
      ),
      const Divider(height: 28),
      CourseList(
        'Courses I need help in',
        courses: profile.needs,
        needsHelp: true,
        compact: true,
      ),
      const Divider(height: 28),
      _AvailabilityLink(availability: availability),
    ],
  );

  static const _meta = TextStyle(color: TandemColors.muted, fontSize: 12);
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, required this.radius});

  final StudentProfile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = profile.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    final bytes = profile.photoBytes;
    final ImageProvider? image = bytes != null
        ? MemoryImage(bytes)
        : profile.photo
        ? const AssetImage('assets/images/user.jpg')
        : null;
    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      backgroundColor: const Color(0xFFF0F4F4),
      foregroundColor: TandemColors.ink,
      child: image != null
          ? null
          : Text(
              initials,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
    );
  }
}

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({
    super.key,
    required this.profile,
    required this.availability,
    this.setup = false,
  });

  final StudentProfile profile;
  final Map<int, AvailabilityWindow> availability;
  final bool setup;

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  late String _name = widget.profile.name;
  late String _program = widget.profile.program;
  late String _semester = widget.profile.semester;
  late String _about = widget.profile.about;
  late Uint8List? _photoBytes = widget.profile.photoBytes;
  bool _pickingPhoto = false;
  late final _teaches = [...widget.profile.teaches];
  late final _needs = [...widget.profile.needs];

  StudentProfile get _draft => StudentProfile(
    email: widget.profile.email,
    name: _name.trim(),
    program: _program.trim(),
    semester: _semester.trim(),
    about: _about.trim(),
    photo: widget.profile.photo,
    photoBytes: _photoBytes,
    teaches: List.of(_teaches),
    needs: List.of(_needs),
  );

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _pickPhoto() async {
    if (_pickingPhoto) return;
    _pickingPhoto = true;
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 88,
      );
      if (!mounted || image == null) return;
      final bytes = await image.readAsBytes();
      if (mounted) setState(() => _photoBytes = bytes);
    } on Exception {
      if (mounted) _message('Could not open that profile picture.');
    } finally {
      _pickingPhoto = false;
    }
  }

  Future<void> _editCourse(List<String> list, [String? course]) async {
    var value = course ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(course == null ? 'Add course' : 'Edit course'),
        content: TextFormField(
          initialValue: value,
          autofocus: true,
          onChanged: (text) => value = text,
          decoration: const InputDecoration(hintText: 'Course name'),
        ),
        actions: [
          if (course != null)
            TextButton(
              onPressed: () => Navigator.pop(context, ''),
              child: const Text('Remove'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = value.trim();
              if (name.isNotEmpty) Navigator.pop(context, name);
            },
            child: Text(course == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
    if (!mounted || result == null || result == course) return;
    if (result.isEmpty) {
      setState(() => list.remove(course));
      return;
    }
    if (list.any(
      (entry) => entry != course && entry.toLowerCase() == result.toLowerCase(),
    )) {
      _message('That course is already on this list.');
      return;
    }
    setState(() {
      if (course == null) {
        list.add(result);
      } else {
        list[list.indexOf(course)] = result;
      }
    });
  }

  void _save() {
    if (_name.trim().isEmpty) {
      _message('Enter your full name.');
      return;
    }
    Navigator.pop(context, _draft);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TandemHeader(widget.setup ? 'Profile Setup' : 'Edit Profile'),
    body: ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
      children: [
        if (widget.setup)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Help other students understand what you can teach and what you want to learn.',
            ),
          ),
        Center(
          child: ProfileAvatar(profile: _draft, radius: widget.setup ? 40 : 50),
        ),
        Center(
          child: TextButton(
            onPressed: _pickPhoto,
            style: TextButton.styleFrom(
              foregroundColor: TandemColors.link,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              widget.setup ? 'Add a profile photo' : 'Change Profile Picture',
            ),
          ),
        ),
        OutlineField(
          'Full name',
          initial: widget.profile.name,
          onChanged: (value) => setState(() => _name = value),
        ),
        const SizedBox(height: 10),
        OutlineField(
          'Degree / Program',
          initial: widget.profile.program,
          hint: 'BS Computer Science',
          onChanged: (value) => _program = value,
        ),
        const SizedBox(height: 10),
        OutlineField(
          'Semester',
          initial: widget.profile.semester,
          hint: 'Write your semester',
          onChanged: (value) => _semester = value,
        ),
        const SizedBox(height: 10),
        OutlineField(
          'About me',
          initial: widget.profile.about,
          hint: 'A short introduction about you…',
          lines: 4,
          onChanged: (value) => _about = value,
        ),
        const SizedBox(height: 13),
        CourseList(
          'Courses I can teach',
          courses: _teaches,
          onAdd: () => _editCourse(_teaches),
          onEdit: (value) => _editCourse(_teaches, value),
        ),
        const SizedBox(height: 13),
        CourseList(
          'Courses I need help in',
          courses: _needs,
          needsHelp: true,
          onAdd: () => _editCourse(_needs),
          onEdit: (value) => _editCourse(_needs, value),
        ),
        const SizedBox(height: 16),
        _AvailabilityLink(
          availability: widget.availability,
          setup: widget.setup,
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _save,
          child: Text(widget.setup ? 'Continue' : 'Save'),
        ),
      ],
    ),
  );
}

class CourseList extends StatelessWidget {
  const CourseList(
    this.title, {
    super.key,
    required this.courses,
    this.needsHelp = false,
    this.onAdd,
    this.onEdit,
    this.compact = false,
  });

  final String title;
  final List<String> courses;
  final bool needsHelp;
  final VoidCallback? onAdd;
  final ValueChanged<String>? onEdit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = needsHelp ? const Color(0xFFFFC9C9) : const Color(0xFFC9E4CA);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: compact ? 9 : 13,
      children: [
        Row(
          spacing: 9,
          children: [
            Icon(
              needsHelp
                  ? Icons.school_outlined
                  : Icons.volunteer_activism_outlined,
              color: needsHelp
                  ? const Color(0xFFE10000)
                  : const Color(0xFF008700),
              size: compact ? 24 : 29,
            ),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: compact ? 16 : 20,
                  fontWeight: compact ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Wrap(
            spacing: compact ? 7 : 10,
            runSpacing: 9,
            children: [
              for (final course in courses)
                _CourseChip(
                  course,
                  color: color,
                  icon: onEdit == null ? null : Icons.edit,
                  onPressed: onEdit == null ? null : () => onEdit!(course),
                  tooltip: 'Edit $course',
                  compact: compact,
                ),
              if (onAdd != null)
                _CourseChip(
                  'Add',
                  color: color,
                  icon: Icons.add,
                  onPressed: onAdd,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CourseChip extends StatelessWidget {
  const _CourseChip(
    this.label, {
    required this.color,
    this.icon,
    this.onPressed,
    this.tooltip,
    this.compact = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final chip = Material(
      color: color,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: onPressed == null ? 10 : 12,
            vertical: onPressed == null ? 4 : 5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (icon != null) Icon(icon, size: 17, color: Colors.black),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return tooltip == null || onPressed == null
        ? chip
        : Tooltip(message: tooltip!, child: chip);
  }
}

class _AvailabilityLink extends StatelessWidget {
  const _AvailabilityLink({required this.availability, this.setup = false});

  final Map<int, AvailabilityWindow> availability;
  final bool setup;

  @override
  Widget build(BuildContext context) => ListTile(
    tileColor: TandemColors.ink,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    dense: true,
    minTileHeight: 42,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    textColor: Colors.white,
    iconColor: Colors.white,
    leading: const Icon(Icons.calendar_month_outlined),
    trailing: const Icon(Icons.chevron_right),
    title: Text(
      setup
          ? 'Set your weekly Availability'
          : 'Manage your weekly Availability',
    ),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AvailabilityScreen(availability: availability),
      ),
    ),
  );
}

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key, required this.availability});

  final Map<int, AvailabilityWindow> availability;

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _defaultHours = (
    start: TimeOfDay(hour: 11, minute: 0),
    end: TimeOfDay(hour: 14, minute: 0),
  );
  late final _draft = Map<int, AvailabilityWindow>.of(widget.availability);

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  Future<void> _edit(int day) async {
    final current = _draft[day] ?? _defaultHours;
    final start = await showTimePicker(
      context: context,
      initialTime: current.start,
      helpText: 'Start time',
      initialEntryMode: TimePickerEntryMode.inputOnly,
    );
    if (!mounted || start == null) return;
    final end = await showTimePicker(
      context: context,
      initialTime: current.end,
      helpText: 'End time',
      initialEntryMode: TimePickerEntryMode.inputOnly,
    );
    if (!mounted || end == null) return;
    if (_minutes(end) <= _minutes(start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after the start time.')),
      );
      return;
    }
    setState(() => _draft[day] = (start: start, end: end));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TandemHeader('My availability'),
    body: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final (index, name) in _days.indexed) _day(index + 1, name),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: () {
              widget.availability
                ..clear()
                ..addAll(_draft);
              Navigator.pop(context);
            },
            child: const Text('Confirm'),
          ),
        ),
      ],
    ),
  );

  Widget _day(int day, String name) {
    final hours = _draft[day];
    return Card(
      color: const Color(0xFFF1F5F5),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 5),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        dense: true,
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        children: [
          ListTile(
            dense: true,
            leading: const Icon(Icons.schedule, size: 19),
            title: Text(
              hours == null
                  ? 'Unavailable'
                  : '${hours.start.format(context)} to ${hours.end.format(context)}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hours != null)
                  IconButton(
                    tooltip: 'Clear $name availability',
                    onPressed: () => setState(() => _draft.remove(day)),
                    icon: const Icon(Icons.clear),
                  ),
                IconButton(
                  tooltip: 'Edit $name availability',
                  onPressed: () => _edit(day),
                  icon: Icon(hours == null ? Icons.add : Icons.edit),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
