import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../components/sv_overlays.dart';
import '../components/sv_rows.dart';
import '../icons/sv_icons.dart';
import '../tokens/sv_colors.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';
import 'sv_motion_widgets.dart';

/// bp/Field — outlined field, radius 16, label floating on the border.
/// States follow Figma: default (divider), focus (primary border and
/// label), error (error-aa border, label and helper), disabled (surface).
/// The error message replaces the helper and is announced.
/// Search (Figma T05, A04) is this field with label "Search" and a [hint].
class SvField extends StatefulWidget {
  const SvField({
    super.key,
    required this.label,
    this.controller,
    this.helper,
    this.error,
    this.enabled = true,
    this.keyboardType,
    this.obscureText = false,
    this.onChanged,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.prefixText,
    this.autofocus = false,
    this.onSubmitted,
    this.hint,
    this.maxLines = 1,
  });

  final String label;

  /// Lines shown; more than one makes a message box.
  final int maxLines;

  /// Placeholder shown while the field is empty, e.g. "Search your students".
  final String? hint;
  final TextEditingController? controller;
  final String? helper;
  final String? error;
  final bool enabled;
  final TextInputType? keyboardType;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;

  /// Fixed text before the value, e.g. "+91" for a mobile number.
  final String? prefixText;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  State<SvField> createState() => _SvFieldState();
}

class _SvFieldState extends State<SvField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return _FieldShell(
      helper: widget.helper,
      error: widget.error,
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        enabled: widget.enabled,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        autofocus: widget.autofocus,
        onSubmitted: widget.onSubmitted,
        maxLines: widget.maxLines,
        minLines: widget.maxLines == 1 ? null : 3,
        cursorColor: c.primary,
        style: SvType.fieldValue.copyWith(
          color: widget.enabled ? c.textPrimary : c.textSecondaryAa,
        ),
        decoration: _decoration(
          c,
          label: widget.label,
          hint: widget.hint,
          enabled: widget.enabled,
          focused: _focus.hasFocus,
          hasError: widget.error != null,
          prefixText: widget.prefixText,
        ),
      ),
    );
  }
}

/// The bp/Field look shared by text, select and date fields.
InputDecoration _decoration(
  SvColors c, {
  required String label,
  required bool enabled,
  required bool focused,
  required bool hasError,
  String? hint,
  String? prefixText,
  Widget? suffix,
}) {
  final Color border = !enabled
      ? c.divider
      : hasError
      ? c.errorAa
      : focused
      ? c.primary
      : c.divider;
  final double width = (focused || hasError) && enabled ? 2 : 1.5;
  final Color labelColor = !enabled
      ? c.textSecondaryAa
      : hasError
      ? c.errorAa
      : focused
      ? c.primary
      : c.textSecondaryAa;
  OutlineInputBorder outline(Color col, double w) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(SvRadius.lg),
    borderSide: BorderSide(color: col, width: w),
  );
  // Flutter draws the floating label at 75 %; 16 × 0.75 = 12 px as in Figma.
  final TextStyle labelStyle = SvType.label.copyWith(
    fontSize: 16,
    height: 18 / 16,
    color: labelColor,
  );
  return InputDecoration(
    labelText: label,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    labelStyle: labelStyle,
    floatingLabelStyle: labelStyle,
    hintText: hint,
    hintStyle: SvType.fieldValue.copyWith(color: c.textSecondaryAa),
    prefixText: prefixText == null ? null : '$prefixText  ',
    prefixStyle: SvType.fieldValue.copyWith(color: c.textPrimary),
    suffixIcon: suffix,
    filled: true,
    fillColor: enabled ? c.white : c.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    enabledBorder: outline(border, width),
    focusedBorder: outline(border, width),
    disabledBorder: outline(border, 1.5),
    border: outline(border, width),
  );
}

/// Top room for the floating label, then the field, then helper or error.
/// The error replaces the helper and is announced.
class _FieldShell extends StatelessWidget {
  const _FieldShell({required this.child, this.helper, this.error});

  final Widget child;
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final bool hasError = error != null;
    final Widget message = (error ?? helper) == null
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8, left: 4),
            child: Semantics(
              liveRegion: hasError,
              child: Text(
                error ?? helper!,
                style: SvType.meta.copyWith(
                  height: 16 / 12,
                  color: hasError ? c.errorAa : c.textSecondaryAa,
                ),
              ),
            ),
          );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SvShake(trigger: error, child: child),
          // AnimatedSize with a zero duration (Reduce Motion) asserts, so the
          // message just appears there.
          if (m.reduced)
            message
          else
            AnimatedSize(
              duration: m.normal,
              alignment: Alignment.topLeft,
              child: message,
            ),
        ],
      ),
    );
  }
}

/// A bp/Field that opens a chooser instead of taking typing: the value in
/// field type, a 20 px accent icon at the end (as the Figma booking date
/// field and M06). Read as one button: "Label, value".
class _PickerField extends StatefulWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.iconTurns = 0,
    this.hint,
    this.helper,
    this.error,
  });

  final String label;
  final String? value;
  final SvIcon icon;

  /// Quarter turns for [icon]; the select turns the chevron to point down.
  final int iconTurns;
  final VoidCallback? onTap;
  final String? hint;
  final String? helper;
  final String? error;

  @override
  State<_PickerField> createState() => _PickerFieldState();
}

class _PickerFieldState extends State<_PickerField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool enabled = widget.onTap != null;
    final String? value = widget.value;
    return _FieldShell(
      helper: widget.helper,
      error: widget.error,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: '${widget.label}, ${value ?? widget.hint ?? 'not chosen'}',
        hint: widget.error,
        excludeSemantics: true,
        onTap: widget.onTap,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (bool f) => setState(() => _focused = f),
          borderRadius: BorderRadius.circular(SvRadius.lg),
          focusColor: const Color(0x00000000),
          child: InputDecorator(
            isEmpty: value == null,
            isFocused: _focused,
            decoration: _decoration(
              c,
              label: widget.label,
              hint: widget.hint,
              enabled: enabled,
              focused: _focused,
              hasError: widget.error != null,
              suffix: Padding(
                padding: const EdgeInsets.only(right: SvSpace.s12),
                child: RotatedBox(
                  quarterTurns: widget.iconTurns,
                  child: SvIconView(
                    widget.icon,
                    size: 20,
                    color: enabled ? c.accent : c.textSecondaryAa,
                  ),
                ),
              ),
            ),
            child: Text(
              value ?? '',
              style: SvType.fieldValue.copyWith(
                color: enabled ? c.textPrimary : c.textSecondaryAa,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// bp/Field as a select: opens a sheet of [options] (bp/SlotOption rows,
/// one choice). Disabled when [onChanged] is null.
class SvSelectField<T> extends StatelessWidget {
  const SvSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint,
    this.helper,
    this.error,
  });

  final String label;

  /// Each option's value and the text shown for it.
  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? hint;
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<T>? changed = onChanged;
    String? shown;
    for (final (T v, String text) in options) {
      if (v == value) shown = text;
    }
    return _PickerField(
      label: label,
      value: shown,
      icon: SvIcon.chevron,
      iconTurns: 1,
      hint: hint,
      helper: helper,
      error: error,
      onTap: changed == null
          ? null
          : () async {
              final (T,)? picked = await showSvSheet<(T,)>(
                context,
                label: label,
                child: Builder(
                  builder: (BuildContext ctx) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        label,
                        style: SvType.sectionTitle.copyWith(
                          color: SvColors.of(ctx).textPrimary,
                        ),
                      ),
                      for (final (T v, String text) in options)
                        Padding(
                          padding: const EdgeInsets.only(top: SvSpace.s8),
                          child: SvSlotOption(
                            time: text,
                            selected: v == value,
                            onTap: () => Navigator.of(ctx).pop((v,)),
                          ),
                        ),
                    ],
                  ),
                ),
              );
              if (picked != null) changed(picked.$1);
            },
    );
  }
}

/// bp/Field as a date: "Sat, 28 Nov 2026" and a calendar icon; opens the
/// date picker between [firstDate] and [lastDate]. Disabled when
/// [onChanged] is null.
class SvDateField extends StatelessWidget {
  const SvDateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.hint,
    this.helper,
    this.error,
  });

  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime>? onChanged;
  final String? hint;
  final String? helper;
  final String? error;

  static const List<String> _days = <String>[
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', //
  ];
  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "Sat, 28 Nov 2026".
  static String format(DateTime d) =>
      '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final ValueChanged<DateTime>? changed = onChanged;
    final DateTime? v = value;
    return _PickerField(
      label: label,
      value: v == null ? null : format(v),
      icon: SvIcon.calendar,
      hint: hint,
      helper: helper,
      error: error,
      onTap: changed == null
          ? null
          : () async {
              final DateTime now = DateTime.now();
              final DateTime start =
                  v ??
                  (now.isBefore(firstDate)
                      ? firstDate
                      : now.isAfter(lastDate)
                      ? lastDate
                      : now);
              final DateTime? d = await showDatePicker(
                context: context,
                initialDate: start,
                firstDate: firstDate,
                lastDate: lastDate,
                helpText: label,
              );
              if (d != null) changed(d);
            },
    );
  }
}
