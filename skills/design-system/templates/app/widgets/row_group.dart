import '__TOKENS__/app_colors.g.dart';
import '__TOKENS__/app_radius.g.dart';
import '__MATERIAL__';

/// Rows on one shared rounded surface, with dividers between them.
class RowGroup extends StatelessWidget {
  const RowGroup({required this.rows, super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.m),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(), row],
        ],
      ),
    );
  }
}
