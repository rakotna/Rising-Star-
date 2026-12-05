import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final onSurface = isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final cardColor = isDark
        ? AppColors.darkSurfaceContainerLow
        : AppColors.lightSurfaceContainerLowest;

    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMg ? 'Fampifanarahana' : 'Accessibilité & Profil',
                      style: AppTypography.labelSm(
                        isDark
                            ? AppColors.darkSecondary
                            : AppColors.lightSecondary,
                      ),
                    ),
                    Text(
                      isMg ? 'Fandrindrana' : 'Paramètres',
                      style: AppTypography.headlineMd(onSurface),
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: state.toggleLang,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.translate, size: 18),
                  label: Text(state.lang.name.toUpperCase()),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Accessibility Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMg
                        ? 'Fijerena sy fahatsapana'
                        : 'Accessibilité visuelle & haptique',
                    style: AppTypography.titleLg(onSurface),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: state.largeText,
                    onChanged: state.setLargeText,
                    title: Text(
                      isMg
                          ? 'Soratra lehibe (18-32 px)'
                          : 'Grande taille du texte',
                      style: AppTypography.bodyMd(onSurface),
                    ),
                  ),
                  SwitchListTile(
                    value: state.highContrast,
                    onChanged: state.setHighContrast,
                    title: Text(
                      isMg
                          ? 'Fampitomboana ny hazavana (Contraste)'
                          : 'Contraste élevé (WCAG AA+)',
                      style: AppTypography.bodyMd(onSurface),
                    ),
                  ),
                  SwitchListTile(
                    value: state.haptics,
                    onChanged: state.setHaptics,
                    title: Text(
                      isMg ? 'Hovotra isaky ny hetsika' : 'Vibrations haptiques',
                      style: AppTypography.bodyMd(onSurface),
                    ),
                  ),
                  SwitchListTile(
                    value: state.flashAlert,
                    onChanged: state.setFlashAlert,
                    title: Text(
                      isMg
                          ? "Jiro fanairana (Flash d'alerte)"
                          : "Flash lumineux d'alerte",
                      style: AppTypography.bodyMd(onSurface),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.tonal(
                      onPressed: state.toggleTheme,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isMg
                                ? 'Fomba maizina / mazava'
                                : 'Mode clair / sombre',
                            style: AppTypography.bodyMd(onSurface),
                          ),
                          Icon(
                              state.darkMode ? Icons.light_mode : Icons.dark_mode),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Privacy Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_user,
                        color: isDark
                            ? AppColors.darkSuccess
                            : AppColors.lightSuccess,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isMg ? 'Tsiambaratelo' : 'Confidentialité',
                        style: AppTypography.titleLg(
                          isDark
                              ? AppColors.darkSuccess
                              : AppColors.lightSuccess,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMg
                        ? "Eo amin'ny findainao ihany no karakaraina ny sary sy feo. Tsy misy alefa any ivelany."
                        : "Traitement local sur l'appareil : aucune vidéo ou voix n'est envoyée sans votre accord.",
                    style: AppTypography.bodyMd(
                      isDark
                          ? AppColors.darkOnSurfaceVariant
                          : AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.tonal(
                      onPressed: () => state.navigate(AppScreen.contribuer),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isMg
                                ? 'Fitantanana ny fanekena'
                                : 'Gérer mes consentements',
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => state.navigate(AppScreen.onboarding),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isMg
                                ? 'Hijery ny fampidirana indray'
                                : "Revoir l'introduction (3 étapes)",
                          ),
                          const Icon(Icons.slideshow),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
