import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final tabs = [
      (AppScreen.accueil, Icons.home, 'Fandraisana', 'Accueil'),
      (AppScreen.conversation, Icons.chat_bubble, 'Resaka', 'Discussion'),
      (AppScreen.appel, Icons.call, 'Antso', 'Appel'),
      (AppScreen.dictionnaire, Icons.menu_book, 'Rakibolana', 'Dico'),
      (AppScreen.parametres, Icons.person, 'Kaonty', 'Profil'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceContainerLow
            : AppColors.lightSurfaceContainerLowest,
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.darkOutlineVariant
                : AppColors.lightOutlineVariant,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: tabs.map((tab) {
              final active = state.screen == tab.$1;
              final bg = active
                  ? (isDark
                      ? AppColors.darkPrimaryContainer
                      : AppColors.lightPrimaryContainer)
                  : Colors.transparent;
              final fg = active
                  ? (isDark
                      ? AppColors.darkOnPrimaryContainer
                      : AppColors.lightOnPrimaryContainer)
                  : (isDark
                      ? AppColors.darkOnSurfaceVariant
                      : AppColors.lightOnSurfaceVariant);

              return Expanded(
                child: InkWell(
                  onTap: () => state.navigate(tab.$1),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tab.$2, color: fg, size: 24),
                        const SizedBox(height: 2),
                        Text(
                          isMg ? tab.$3 : tab.$4,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm(fg),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
