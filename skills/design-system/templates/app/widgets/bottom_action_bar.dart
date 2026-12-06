import '__TOKENS__/app_colors.g.dart';
import '__TOKENS__/app_sizes.g.dart';
import '__TOKENS__/app_spacing.g.dart';
import '__MATERIAL__';

/// Keeps a screen's main action in reach at the bottom. Use it as the `bottomNavigationBar` of a
/// `Scaffold`: the keyboard then covers it instead of pushing it over the content.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.sm,
                AppSpacing.m,
                AppSpacing.m,
              ),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
