import '__TOKENS__/app_colors.g.dart';
import '__TOKENS__/app_spacing.g.dart';
import '__TOKENS__/app_text_styles.g.dart';
import 'package:flutter/services.dart';
import '__MATERIAL__';

/// A text field with its label above it, where it stays readable while typing.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    super.key,
  });

  final String label;
  final ValueChanged<String> onChanged;
  final String? initialValue;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Merged, so a screen reader announces the label with the field.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Text(label, style: AppTextStyles.label.copyWith(color: colors.textMuted)),
          TextFormField(
            initialValue: initialValue,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            textCapitalization: textCapitalization,
            decoration: InputDecoration(errorText: errorText),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
