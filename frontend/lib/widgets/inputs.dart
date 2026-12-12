import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

// ======================= INPUT =======================

class AkField extends StatelessWidget {
  final String label;
  final bool optional, obscure, enabled;
  final TextEditingController controller;
  final String? hint, error;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final TextInputType? keyboardType;

  const AkField({
    super.key,
    required this.label,
    required this.controller,
    this.optional = false,
    this.obscure = false,
    this.enabled = true,
    this.hint,
    this.error,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.suffix,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    OutlineInputBorder b(Color col, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: col, width: w));
    final hasErr = error != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text.rich(TextSpan(text: label, style: tt.labelMedium, children: [
        if (optional)
          TextSpan(
              text: ' (opsional)',
              style: tt.bodyMedium?.copyWith(color: c.text2)),
      ])),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        obscureText: obscure,
        enabled: enabled,
        maxLines: obscure ? 1 : maxLines,
        minLines: obscure ? 1 : (maxLines > 1 ? (maxLines < 3 ? maxLines : 3) : 1),
        maxLength: maxLength,
        onChanged: onChanged,
        keyboardType: keyboardType,
        style: tt.bodyLarge,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: tt.bodyLarge?.copyWith(color: c.text2),
          filled: true,
          fillColor: enabled ? c.surface : c.surfaceAlt,
          suffixIcon: suffix,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: b(hasErr ? c.err : c.borderStrong, hasErr ? 2 : 1.5),
          enabledBorder: b(hasErr ? c.err : c.borderStrong, hasErr ? 2 : 1.5),
          disabledBorder: b(c.border, 1.5),
          focusedBorder: b(hasErr ? c.err : c.primary, 2),
        ),
      ),
      if (hasErr)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.error_outline, size: 16, color: c.err),
            const SizedBox(width: 6),
            Expanded(
                child: Text(error!,
                    style: tt.bodyMedium?.copyWith(color: c.err))),
          ]),
        ),
    ]);
  }
}

class InfoBanner extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool error;
  const InfoBanner(this.text,
      {super.key, this.icon = Icons.schedule, this.error = false});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = error ? c.err : c.pend;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: error ? c.errBg : c.pendBg,
          borderRadius: BorderRadius.circular(16),
          border: error ? Border.all(color: c.err) : null),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: fg),
        const SizedBox(width: 12),
        Expanded(
            child: Text(text,
                style: context.tt.labelMedium?.copyWith(color: fg))),
      ]),
    );
  }
}

