import 'package:material_ui/material_ui.dart';

import 'tandem_theme.dart';

class TandemHeader extends StatelessWidget implements PreferredSizeWidget {
  const TandemHeader(this.title, {super.key, this.onBack, this.action});

  final String title;
  final VoidCallback? onBack;
  final Widget? action;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: TandemColors.ink,
    foregroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    toolbarHeight: preferredSize.height,
    elevation: 0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    leading: onBack != null || Navigator.canPop(context)
        ? IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack ?? () => Navigator.maybePop(context),
            icon: const Icon(Icons.chevron_left),
          )
        : null,
    title: Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
    actions: [?action],
  );
}

class FilterRow extends StatelessWidget {
  const FilterRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 7,
    children: [for (final filter in children) Expanded(child: filter)],
  );
}

class PillFilter extends StatefulWidget {
  const PillFilter(
    this.hint, {
    super.key,
    required this.values,
    required this.value,
    required this.onChanged,
    this.clearLabel,
  });

  final String hint;
  final List<String> values;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? clearLabel;

  @override
  State<PillFilter> createState() => _PillFilterState();
}

class _PillFilterState extends State<PillFilter> {
  final _controller = MenuController();
  static const _border = Color(0xFFB8C1C3);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => MenuAnchor(
      controller: _controller,
      consumeOutsideTap: true,
      style: MenuStyle(
        alignment: AlignmentDirectional.topStart,
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(2),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        side: const WidgetStatePropertyAll(BorderSide(color: _border)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      menuChildren: [
        SizedBox(
          width: constraints.maxWidth.clamp(146.0, double.infinity).toDouble(),
          child: MenuItemButton(
            style: _menuButtonStyle(TandemColors.ink),
            onPressed: () => widget.onChanged(null),
            child: SizedBox(
              width: constraints.maxWidth.clamp(146.0, double.infinity) - 16,
              child: _label(widget.hint, Icons.keyboard_arrow_up),
            ),
          ),
        ),
        _separator,
        if (widget.value != null || widget.clearLabel != null) ...[
          _option(widget.clearLabel ?? 'All', null),
          _separator,
        ],
        for (final (index, option) in widget.values.indexed) ...[
          if (index > 0) _separator,
          _option(option, option),
        ],
      ],
      builder: (context, controller, child) => Tooltip(
        message: 'Filter by ${widget.hint}',
        child: OutlinedButton(
          onPressed: controller.open,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            backgroundColor: Colors.white,
            foregroundColor: TandemColors.muted,
            side: const BorderSide(color: _border),
            shape: const StadiumBorder(),
          ),
          child: _label(widget.value ?? widget.hint, Icons.keyboard_arrow_down),
        ),
      ),
    ),
  );

  static const _separator = Divider(height: 1, thickness: 1, color: _border);

  Widget _label(String label, IconData icon) => Row(
    spacing: 3,
    children: [
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
      ),
      Icon(icon, size: 16),
    ],
  );

  ButtonStyle _menuButtonStyle(Color foreground) => MenuItemButton.styleFrom(
    minimumSize: const Size(0, 32),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    foregroundColor: foreground,
    shape: const RoundedRectangleBorder(),
  );

  Widget _option(String label, String? value) => MenuItemButton(
    style: _menuButtonStyle(
      widget.value == value ? TandemColors.muted : TandemColors.ink,
    ),
    onPressed: () => widget.onChanged(value),
    child: Text(label, style: const TextStyle(fontSize: 12)),
  );
}

class OutlineField extends StatelessWidget {
  const OutlineField(
    this.label, {
    super.key,
    required this.onChanged,
    this.initial,
    this.hint,
    this.lines = 1,
    this.password = false,
    this.validator,
  });

  final String label;
  final String? initial;
  final String? hint;
  final int lines;
  final bool password;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;

  static Widget labelText(String label) => Text(
    label,
    style: const TextStyle(
      color: TandemColors.ink,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    ),
  );

  static InputDecoration decoration({String? hint, int lines = 1}) {
    final radius = BorderRadius.circular(lines == 1 ? 24 : 19);
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: TandemColors.muted),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: radius),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 5,
    children: [
      labelText(label),
      TextFormField(
        initialValue: initial,
        maxLines: lines,
        obscureText: password,
        onChanged: onChanged,
        validator: validator,
        style: const TextStyle(color: TandemColors.ink, fontSize: 14),
        decoration: decoration(hint: hint, lines: lines),
      ),
    ],
  );
}
