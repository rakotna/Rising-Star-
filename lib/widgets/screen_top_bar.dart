import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class ScreenTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const ScreenTopBar({
    super.key,
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceContainerLow
            : AppColors.lightSurfaceContainerLowest,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? AppColors.darkOutlineVariant
                : AppColors.lightOutlineVariant,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FilledButton.tonalIcon(
            onPressed: onBack,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: isDark
                  ? AppColors.darkSurfaceContainer
                  : AppColors.lightSurfaceContainerLow,
              foregroundColor:
                  isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.arrow_back, size: 22),
            label: Text(
              isMg ? 'Hiverina' : 'Retour',
              style: AppTypography.labelLg(
                isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleLg(
                  isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
                ),
              ),
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: state.toggleLang,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: isDark
                  ? AppColors.darkPrimaryContainer
                  : AppColors.lightPrimaryContainer,
              foregroundColor: isDark
                  ? AppColors.darkOnPrimaryContainer
                  : AppColors.lightOnPrimaryContainer,
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.translate, size: 18),
            label: Text(
              state.lang.name.toUpperCase(),
              style: AppTypography.labelSm(
                isDark
                    ? AppColors.darkOnPrimaryContainer
                    : AppColors.lightOnPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
