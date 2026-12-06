import '__TOKENS__/app_colors.g.dart';
import '__TOKENS__/app_spacing.g.dart';
import '__TOKENS__/app_text_styles.g.dart';
import '__MATERIAL__';

/// A labelled single choice between chips, with an optional error below. Passing a null
/// [onSelected] makes it read-only: it then shows the chosen value as plain text.
class ChoiceChipField<T extends Enum> extends StatelessWidget {
  const ChoiceChipField({
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  final String label;
  final List<T> values;
  final T? selected;
  // The widget is only ever used with its exact enum type, so the callbacks' contravariant use of T
  // is safe.
  // ignore: unsafe_variance
  final String Function(T value) labelOf;
  // Safe for the same reason as [labelOf].
  // ignore: unsafe_variance
  final ValueChanged<T>? onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onSelected = this.onSelected;
    final errorText = this.errorText;
    final selected = this.selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTextStyles.label.copyWith(color: colors.textMuted)),
        if (onSelected == null)
          Text(selected == null ? '' : labelOf(selected), style: AppTextStyles.body)
        else
          // No run spacing: the chips' tap targets are taller than the chips themselves.
          Wrap(
            spacing: AppSpacing.s,
            children: [
              for (final value in values)
                ChoiceChip(
                  label: Text(labelOf(value)),
                  selected: value == selected,
                  onSelected: (_) => onSelected(value),
                ),
            ],
          ),
        if (errorText != null)
          Text(errorText, style: AppTextStyles.label.copyWith(color: colors.danger)),
      ],
    );
  }
}
