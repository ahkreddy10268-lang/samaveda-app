import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/sv_colors.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';

/// bp/Field — outlined field, radius 16, label floating on the border.
/// States follow Figma: default (divider), focus (primary border and
/// label), error (error-aa border, label and helper), disabled (surface).
/// The error message replaces the helper and is announced.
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
  });

  final String label;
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
    final SvMotion m = SvMotion.of(context);
    final bool hasError = widget.error != null;
    final bool focused = _focus.hasFocus;
    final Color border = !widget.enabled
        ? c.divider
        : hasError
        ? c.errorAa
        : focused
        ? c.primary
        : c.divider;
    final double width = (focused || hasError) && widget.enabled ? 2 : 1.5;
    final Color labelColor = !widget.enabled
        ? c.textSecondaryAa
        : hasError
        ? c.errorAa
        : focused
        ? c.primary
        : c.textSecondaryAa;
    final Color fill = widget.enabled ? c.white : c.surface;
    OutlineInputBorder outline(Color col, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(SvRadius.xl),
      borderSide: BorderSide(color: col, width: w),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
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
            cursorColor: c.primary,
            style: SvType.fieldValue.copyWith(
              color: widget.enabled ? c.textPrimary : c.textSecondaryAa,
            ),
            decoration: InputDecoration(
              labelText: widget.label,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: SvType.label.copyWith(
                fontSize: 16,
                height: 18 / 16,
                color: labelColor,
              ),
              // Flutter draws the floating label at 75 %; 16 × 0.75 = 12 px as in Figma.
              floatingLabelStyle: SvType.label.copyWith(
                fontSize: 16,
                height: 18 / 16,
                color: labelColor,
              ),
              prefixText: widget.prefixText == null
                  ? null
                  : '${widget.prefixText}  ',
              prefixStyle: SvType.fieldValue.copyWith(color: c.textPrimary),
              filled: true,
              fillColor: fill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              enabledBorder: outline(border, width),
              focusedBorder: outline(border, width),
              disabledBorder: outline(border, 1.5),
              border: outline(border, width),
            ),
          ),
          AnimatedSize(
            duration: m.normal,
            alignment: Alignment.topLeft,
            child: (widget.error ?? widget.helper) == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: SvSpace.s8, left: 4),
                    child: Semantics(
                      liveRegion: hasError,
                      child: Text(
                        widget.error ?? widget.helper!,
                        style: SvType.meta.copyWith(
                          height: 16 / 12,
                          color: hasError ? c.errorAa : c.textSecondaryAa,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
