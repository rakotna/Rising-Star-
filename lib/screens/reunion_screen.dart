import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/screen_top_bar.dart';

class ReunionScreen extends StatefulWidget {
  const ReunionScreen({super.key});

  @override
  State<ReunionScreen> createState() => _ReunionScreenState();
}

class _ReunionScreenState extends State<ReunionScreen> {
  bool _raised = false;
  bool _summarySaved = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: isMg ? 'Fivoriana mivantana' : 'Mode Réunion',
              onBack: () => state.navigate(AppScreen.accueil),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceContainerLow
                          : AppColors.lightSurfaceContainerLowest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            AssetImageFallback(
                              imageKey: ImageAssetKey.meetingSpeaker,
                              alt: isMg
                                  ? 'Mpandahateny mandritra ny fivoriana'
                                  : 'Orateur pendant la réunion',
                              width: double.infinity,
                              height: 150,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.lightPrimary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.mic,
                                        size: 16, color: Colors.white),
                                    const SizedBox(width: 6),
                                    Text(
                                      isMg
                                          ? 'Mpandahateny : Lanto'
                                          : 'Orateur : Lanto',
                                      style:
                                          AppTypography.labelSm(Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkPrimaryContainer
                                : AppColors.lightPrimaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            isMg
                                ? "« Ny tanjona amin'ity volana ity dia ny fanatsarana ny fandraisana ny mpiara-miasa vaovao. »"
                                : "« L'objectif ce mois-ci est d'améliorer l'accueil des nouveaux collègues. »",
                            style: AppTypography.captionMd(
                              isDark
                                  ? AppColors.darkOnPrimaryContainer
                                  : AppColors.lightOnPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceContainerLow
                          : AppColors.lightSurfaceContainerLowest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isMg ? 'Mpandray anjara (4)' : 'Participants (4)',
                              style: AppTypography.titleLg(
                                isDark
                                    ? AppColors.darkOnSurface
                                    : AppColors.lightOnSurface,
                              ),
                            ),
                            Text(
                              isMg ? 'Mandeha tsara' : 'Session active',
                              style: AppTypography.labelSm(
                                isDark
                                    ? AppColors.darkSuccess
                                    : AppColors.lightSuccess,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 3.1,
                          children: [
                            const _ParticipantBadge(label: 'Lanto (Mpitondra)'),
                            _ParticipantBadge(
                              label: 'Hery (Ianao)',
                              highlighted: _raised,
                              icon: _raised ? Icons.front_hand : Icons.person,
                            ),
                            const _ParticipantBadge(label: 'Koloina'),
                            const _ParticipantBadge(label: 'Miaro'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        state.triggerHaptic();
                        setState(() => _raised = !_raised);
                      },
                      icon: const Icon(Icons.front_hand),
                      label: Text(
                        _raised
                            ? (isMg
                                ? 'Tanana mitsangana • Miandry anjara'
                                : 'Main levée envoyée • En attente')
                            : (isMg
                                ? 'Mangataka fitenenana (Hita maso)'
                                : 'Demander la parole (Signal visuel)'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () {
                        state.triggerHaptic();
                        setState(() => _summarySaved = true);
                      },
                      icon: const Icon(Icons.description),
                      label: Text(
                        isMg
                            ? "Famintinana amin'ny farany"
                            : 'Résumé de fin de session',
                      ),
                    ),
                  ),
                  if (_summarySaved) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSuccessContainer
                            : AppColors.lightSuccessContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: isDark
                                ? AppColors.darkOnSuccessContainer
                                : AppColors.lightOnSuccessContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isMg
                                  ? 'Voatahiry ny famintinana (MG/FR).'
                                  : 'Résumé enregistré dans vos documents.',
                              style: AppTypography.labelSm(
                                isDark
                                    ? AppColors.darkOnSuccessContainer
                                    : AppColors.lightOnSuccessContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantBadge extends StatelessWidget {
  final String label;
  final bool highlighted;
  final IconData icon;

  const _ParticipantBadge({
    required this.label,
    this.highlighted = false,
    this.icon = Icons.person,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: highlighted
            ? (isDark
                ? AppColors.darkSecondaryContainer
                : AppColors.lightSecondaryContainer)
            : (isDark
                ? AppColors.darkSurfaceContainer
                : AppColors.lightSurfaceContainerLow),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm(
                isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
