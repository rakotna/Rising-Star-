import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/screen_top_bar.dart';

class ContribuerScreen extends StatefulWidget {
  const ContribuerScreen({super.key});

  @override
  State<ContribuerScreen> createState() => _ContribuerScreenState();
}

class _ContribuerScreenState extends State<ContribuerScreen> {
  String _badge = '3';
  bool _consent = true;
  bool _validated = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    final state = AppStateScope.of(context);
    state.triggerHaptic();
    _timer?.cancel();
    setState(() {
      _badge = '3';
      _validated = false;
    });
    _timer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _badge = '2');
      _timer = Timer(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        setState(() => _badge = '1');
        _timer = Timer(const Duration(milliseconds: 350), () {
          if (!mounted) return;
          setState(() => _badge = 'REC');
        });
      });
    });
  }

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
              title: isMg ? 'Mandray anjara' : 'Contribuer',
              onBack: () => state.navigate(AppScreen.accueil),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Progress Card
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isMg
                                  ? 'Fandrosoana iombonana'
                                  : 'Progression communautaire',
                              style: AppTypography.labelLg(
                                isDark
                                    ? AppColors.darkOnSurface
                                    : AppColors.lightOnSurface,
                              ),
                            ),
                            Text(
                              isMg
                                  ? '${state.contributionsCount}/200 fihetsika'
                                  : '${state.contributionsCount}/200 signes',
                              style: AppTypography.labelLg(
                                isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.lightPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: state.contributionsCount / 200,
                            minHeight: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Target Sign Card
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isMg ? 'Teny : « Misaotra »' : 'Signe : « Merci »',
                              style: AppTypography.titleLg(
                                isDark
                                    ? AppColors.darkOnSurface
                                    : AppColors.lightOnSurface,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSecondaryContainer
                                    : AppColors.lightSecondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text('3-2-1'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 240,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AssetImageFallback(
                                imageKey: ImageAssetKey.signCameraPerson,
                                alt: isMg
                                    ? 'Fandraisana fihetsika'
                                    : "Aperçu d'enregistrement",
                                borderRadius: BorderRadius.circular(20),
                              ),
                              Center(
                                child: Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: _badge == 'REC'
                                        ? AppColors.emergencyRed
                                        : _badge == 'OK'
                                            ? AppColors.confirmGreen
                                            : AppColors.lightPrimary
                                                .withValues(alpha: 0.9),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _badge,
                                    style: AppTypography.headlineMd(Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        CheckboxListTile(
                          value: _consent,
                          onChanged: (v) =>
                              setState(() => _consent = v ?? false),
                          title: Text(
                            isMg
                                ? 'Manaiky aho fa ampiasaina hanatsarana ny rakibolana malagasy ity horonan-tsary ity.'
                                : "J'accepte que cette vidéo contribue au dictionnaire public malagasy.",
                            style: AppTypography.labelSm(
                              isDark
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                            ),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        if (_validated)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSuccessContainer
                                  : AppColors.lightSuccessContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isMg
                                  ? 'Misaotra! Voaray ny fandraisanao anjara.'
                                  : 'Merci ! Votre contribution a été ajoutée.',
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
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton.tonalIcon(
                        onPressed: _startCountdown,
                        icon: const Icon(Icons.fiber_manual_record),
                        label: Text(isMg ? 'Horonana' : 'Enregistrer'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton.icon(
                        onPressed: _consent
                            ? () {
                                state.incrementContributions();
                                setState(() {
                                  _badge = 'OK';
                                  _validated = true;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.check_circle),
                        label: Text(isMg ? 'Hamarino' : 'Valider'),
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
