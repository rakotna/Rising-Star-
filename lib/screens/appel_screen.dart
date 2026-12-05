import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image_fallback.dart';

class AppelScreen extends StatefulWidget {
  const AppelScreen({super.key});

  @override
  State<AppelScreen> createState() => _AppelScreenState();
}

class _AppelScreenState extends State<AppelScreen> {
  bool _signVoiceActive = true;
  bool _camOff = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isMg = state.isMg;

    return Theme(
      data: buildDarkTheme(),
      child: Scaffold(
        backgroundColor: AppColors.darkSurface,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.lightSuccessContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.signal_cellular_alt,
                                  size: 18,
                                  color: AppColors.lightOnSuccessContainer),
                              const SizedBox(width: 6),
                              Text(
                                isMg
                                    ? 'Tambajotra tsara • 04:12'
                                    : 'Réseau bon • 04:12',
                                style: AppTypography.labelSm(
                                    AppColors.lightOnSuccessContainer),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: state.toggleLang,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            backgroundColor: AppColors.darkSurfaceContainerHigh,
                            foregroundColor: AppColors.darkOnSurface,
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.translate, size: 18),
                          label: Text(state.lang.name.toUpperCase()),
                        ),
                      ],
                    ),
                    Container(
                      width: 96,
                      height: 128,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.darkSecondary, width: 2),
                        color: AppColors.darkSurfaceContainer,
                      ),
                      child: _camOff
                          ? const Center(
                              child: Icon(Icons.videocam_off,
                                  color: AppColors.darkOnSurfaceVariant),
                            )
                          : AssetImageFallback(
                              imageKey: ImageAssetKey.signCameraPerson,
                              alt: isMg ? 'Sary kelinao' : 'Aperçu caméra',
                              borderRadius: BorderRadius.circular(18),
                            ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AssetImageFallback(
                                imageKey: ImageAssetKey.videoCallColleague,
                                alt: isMg
                                    ? "Ny mpiara-miasa aminao eo amin'ny antso"
                                    : 'Votre collègue en appel vidéo',
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.darkSurfaceContainerLowest
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: AppColors.darkOutlineVariant),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isMg
                                            ? 'Koloina (Mivantana)'
                                            : 'Koloina (En direct)',
                                        style: AppTypography.labelSm(
                                            AppColors.darkSecondary),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isMg
                                            ? "« Hitako tsara ny tenin'ny tananao. Afaka manohy isika. »"
                                            : '« Je vois bien vos signes. Nous pouvons continuer. »',
                                        style: AppTypography.captionMd(
                                            AppColors.darkOnSurface),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurfaceContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.text_fields,
                                    color: AppColors.darkSecondary),
                                const SizedBox(width: 8),
                                Text(
                                  isMg
                                      ? 'Raha mihena ny tambajotra :'
                                      : 'Connexion faible ?',
                                  style: AppTypography.labelSm(
                                      AppColors.darkOnSurfaceVariant),
                                ),
                              ],
                            ),
                            FilledButton.tonal(
                              onPressed: () =>
                                  state.navigate(AppScreen.conversation),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                backgroundColor:
                                    AppColors.darkSecondaryContainer,
                                foregroundColor:
                                    AppColors.darkOnSecondaryContainer,
                              ),
                              child: Text(
                                isMg ? 'Soratra ihany' : 'Mode texte seul',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.darkSurfaceContainerLow,
                  border: Border(
                    top: BorderSide(color: AppColors.darkOutlineVariant),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton.icon(
                        onPressed: () {
                          state.triggerHaptic();
                          setState(() => _signVoiceActive = !_signVoiceActive);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _signVoiceActive
                              ? AppColors.darkSecondary
                              : AppColors.darkSurfaceContainerHigh,
                          foregroundColor: _signVoiceActive
                              ? AppColors.darkOnSecondary
                              : AppColors.darkOnSurface,
                        ),
                        icon: const Icon(Icons.sign_language),
                        label: Text(
                          isMg
                              ? 'Fandikana Fihetsika → Feo (${_signVoiceActive ? 'Mandeha' : 'Mijanona'})'
                              : 'Traduction Signes → Voix (${_signVoiceActive ? 'Active' : 'Pause'})',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CallTileButton(
                            icon: _camOff ? Icons.videocam : Icons.videocam_off,
                            label: isMg ? 'Tapaho sary' : 'Couper cam',
                            bg: AppColors.darkSurfaceContainerHigh,
                            fg: AppColors.darkOnSurface,
                            onTap: () => setState(() => _camOff = !_camOff),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CallTileButton(
                            icon: Icons.chat,
                            label: isMg ? 'Soratra' : 'Texte seul',
                            bg: AppColors.darkSurfaceContainerHigh,
                            fg: AppColors.darkOnSurface,
                            onTap: () => state.navigate(AppScreen.conversation),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CallTileButton(
                            icon: Icons.call_end,
                            label: isMg ? 'Tapaho' : 'Raccrocher',
                            bg: AppColors.emergencyRed,
                            fg: Colors.white,
                            onTap: () => state.navigate(AppScreen.accueil),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallTileButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _CallTileButton({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: fg),
            const SizedBox(height: 4),
            Text(label, style: AppTypography.labelSm(fg)),
          ],
        ),
      ),
    );
  }
}
