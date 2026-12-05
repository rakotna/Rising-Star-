import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final onSurface = isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onSurfaceVariant =
        isDark ? AppColors.darkOnSurfaceVariant : AppColors.lightOnSurfaceVariant;
    final cardColor = isDark
        ? AppColors.darkSurfaceContainerLow
        : AppColors.lightSurfaceContainerLowest;

    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMg
                          ? 'Rising Star • Madagasikara'
                          : 'Rising Star • Madagascar',
                      style: AppTypography.labelSm(
                        isDark
                            ? AppColors.darkSecondary
                            : AppColors.lightSecondary,
                      ),
                    ),
                    Text(
                      isMg ? 'Salama, Hery!' : 'Bonjour, Hery !',
                      style: AppTypography.headlineMd(onSurface),
                    ),
                  ],
                ),
                Row(
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: state.toggleLang,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.translate, size: 18),
                      label: Text(
                        state.lang.name.toUpperCase(),
                        style: AppTypography.labelSm(onSurface),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => state.navigate(AppScreen.urgence),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor:
                            isDark ? AppColors.darkError : AppColors.lightError,
                        foregroundColor: isDark
                            ? AppColors.darkOnError
                            : AppColors.lightOnError,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.warning, size: 20),
                      label: Text(
                        isMg ? 'VONJY' : 'URGENCE',
                        style: AppTypography.labelSm(
                          isDark ? AppColors.darkOnError : AppColors.lightOnError,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Primary Card 1: Signes -> Texte / Voix
            InkWell(
              onTap: () => state.navigate(AppScreen.signesTexte),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                constraints: const BoxConstraints(minHeight: 88),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 10,
                      color: Color(0x18000000),
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.lightPrimaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.sign_language,
                        size: 30,
                        color: AppColors.lightOnPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMg
                                ? 'Fihetsika → Soratra / Feo'
                                : 'Signes → Texte / Voix',
                            style: AppTypography.titleLg(
                              isDark
                                  ? AppColors.darkOnPrimary
                                  : AppColors.lightOnPrimary,
                            ),
                          ),
                          Text(
                            isMg
                                ? 'Fakan-tsary mandika teny'
                                : 'Caméra de traduction directe',
                            style: AppTypography.labelSm(
                              (isDark
                                      ? AppColors.darkOnPrimary
                                      : AppColors.lightOnPrimary)
                                  .withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: isDark
                          ? AppColors.darkOnPrimary
                          : AppColors.lightOnPrimary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Primary Card 2: Voix -> Texte
            InkWell(
              onTap: () => state.navigate(AppScreen.voixTexte),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                constraints: const BoxConstraints(minHeight: 88),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 8,
                      color: Color(0x12000000),
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSecondaryContainer
                            : AppColors.lightSecondaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.record_voice_over,
                        size: 30,
                        color: isDark
                            ? AppColors.darkOnSecondaryContainer
                            : AppColors.lightOnSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMg ? 'Feo → Soratra lehibe' : 'Voix → Texte',
                            style: AppTypography.titleLg(onSurface),
                          ),
                          Text(
                            isMg
                                ? 'Dikanteny mivantana 28 px'
                                : 'Sous-titres géants en direct',
                            style: AppTypography.labelSm(onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.lightPrimary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Secondary 2-Col Actions: Appel & Dictionnaire
            Row(
              children: [
                Expanded(
                  child: _MiniGridCard(
                    icon: Icons.video_call,
                    title: isMg ? 'Antso' : 'Appel',
                    subtitle: isMg ? 'Horonan-tsary + soratra' : 'Vidéo sous-titrée',
                    iconBg: isDark
                        ? AppColors.darkPrimaryContainer
                        : AppColors.lightPrimaryContainer,
                    iconFg: isDark
                        ? AppColors.darkOnPrimaryContainer
                        : AppColors.lightOnPrimaryContainer,
                    onTap: () => state.navigate(AppScreen.appel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _MiniGridCard(
                    icon: Icons.menu_book,
                    title: isMg ? 'Rakibolana' : 'Dictionnaire',
                    subtitle: isMg ? "Tenin'ny tanana" : 'Signes MG / FR',
                    iconBg: isDark
                        ? AppColors.darkSecondaryContainer
                        : AppColors.lightSecondaryContainer,
                    iconFg: isDark
                        ? AppColors.darkOnSecondaryContainer
                        : AppColors.lightOnSecondaryContainer,
                    onTap: () => state.navigate(AppScreen.dictionnaire),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Modes spécialisés
            Text(
              isMg ? 'Fomba manokana' : 'Modes spécialisés',
              style: AppTypography.labelLg(onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            _ModeListTile(
              icon: Icons.groups,
              iconColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
              iconBg: isDark
                  ? AppColors.darkSurfaceContainer
                  : AppColors.lightSurfaceContainer,
              title: isMg ? 'Fivoriana & Hetsika' : 'Mode Réunion / Événement',
              onTap: () => state.navigate(AppScreen.reunion),
            ),
            const SizedBox(height: 12),
            _ModeListTile(
              icon: Icons.work,
              iconColor:
                  isDark ? AppColors.darkSecondary : AppColors.lightSecondary,
              iconBg: isDark
                  ? AppColors.darkSurfaceContainer
                  : AppColors.lightSurfaceContainer,
              title: isMg ? 'Resadresaka asa / Entretien' : 'Mode Entretien',
              onTap: () => state.navigate(AppScreen.entretien),
            ),
            const SizedBox(height: 12),
            _ModeListTile(
              icon: Icons.volunteer_activism,
              iconColor: isDark
                  ? AppColors.darkOnSuccessContainer
                  : AppColors.lightOnSuccessContainer,
              iconBg: isDark
                  ? AppColors.darkSuccessContainer
                  : AppColors.lightSuccessContainer,
              title: isMg
                  ? 'Mandray anjara (${state.contributionsCount}/200)'
                  : 'Contribuer un signe (${state.contributionsCount}/200)',
              onTap: () => state.navigate(AppScreen.contribuer),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniGridCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconBg;
  final Color iconFg;
  final VoidCallback onTap;

  const _MiniGridCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconBg,
    required this.iconFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceContainerLow
              : AppColors.lightSurfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconFg),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTypography.titleLg(
                isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.labelSm(
                isDark
                    ? AppColors.darkOnSurfaceVariant
                    : AppColors.lightOnSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeListTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final VoidCallback onTap;

  const _ModeListTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceContainerLow
              : AppColors.lightSurfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMd(
                  isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark
                  ? AppColors.darkOnSurfaceVariant
                  : AppColors.lightOnSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
