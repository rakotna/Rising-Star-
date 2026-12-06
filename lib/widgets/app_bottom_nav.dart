import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/companion_app_launcher.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key});

  Future<void> _openCompanionApp(BuildContext context, bool isMg) async {
    try {
      await CompanionAppLauncher().open();
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      final message = error.code == 'companion_not_installed'
          ? (isMg
              ? 'Tsy hita ny rindranasa fifandraisana.'
              : 'L’application de communication n’est pas installée.')
          : (error.message ?? error.code);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } on UnsupportedError catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text(error.message ?? 'Android only')));
    }
  }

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
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xE61A124F)
            : AppColors.lightSurfaceContainerLowest,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color:
              isDark ? const Color(0x4DFFFFFF) : AppColors.lightOutlineVariant,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D0A0628),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: tabs.map((tab) {
              final active = state.screen == tab.$1;
              final fg = active
                  ? Colors.white
                  : (isDark
                      ? AppColors.darkOnSurfaceVariant
                      : AppColors.lightOnSurfaceVariant);

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (tab.$1 == AppScreen.conversation ||
                        tab.$1 == AppScreen.appel) {
                      _openCompanionApp(context, isMg);
                    } else {
                      state.navigate(tab.$1);
                    }
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: active ? AppColors.buttonGradient : null,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tab.$2, color: fg, size: 23),
                        const SizedBox(height: 3),
                        Text(
                          isMg ? tab.$3 : tab.$4,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppTypography.labelSm(fg).copyWith(fontSize: 10),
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
