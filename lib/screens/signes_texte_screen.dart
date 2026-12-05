import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/screen_top_bar.dart';

class SignesTexteScreen extends StatefulWidget {
  const SignesTexteScreen({super.key});

  @override
  State<SignesTexteScreen> createState() => _SignesTexteScreenState();
}

class _SignesTexteScreenState extends State<SignesTexteScreen> {
  bool _cleared = false;
  bool _reading = false;
  String? _customOutput;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final outputText = _cleared
        ? (isMg ? 'Miandry fihetsika...' : 'En attente de signes...')
        : (_customOutput ??
            (isMg
                ? "« Salama, mila fanampiana amin'ny taratasy aho. »"
                : "« Bonjour, j'ai besoin d'aide pour ce document. »"));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: isMg ? 'Fihetsika → Soratra' : 'Signes → Texte',
              onBack: () => state.navigate(AppScreen.accueil),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Camera preview + Hand & Torso Landmarks
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AssetImageFallback(
                              imageKey: ImageAssetKey.signCameraPerson,
                              alt: isMg
                                  ? "Olona manao tenin'ny tanana"
                                  : 'Personne en langue des signes',
                            ),
                            CustomPaint(painter: _LandmarksPainter()),
                            Positioned(
                              top: 12,
                              left: 12,
                              right: 12,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _StatusChip(
                                    icon: Icons.back_hand,
                                    label: isMg
                                        ? 'Tanana hita tsara'
                                        : 'Mains détectées',
                                    bg: AppColors.lightSuccessContainer,
                                    fg: AppColors.lightOnSuccessContainer,
                                  ),
                                  const _StatusChip(
                                    icon: Icons.vibration,
                                    label: 'Haptique OK',
                                    bg: AppColors.lightSurfaceContainerLowest,
                                    fg: AppColors.lightOnSurface,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Translated Text Card + Confidence Bar
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceContainerLow
                            : AppColors.lightSurfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 10,
                            color: Color(0x14000000),
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isMg
                                    ? 'Fandikana mivantana'
                                    : 'Traduction en direct',
                                style: AppTypography.labelSm(
                                  isDark
                                      ? AppColors.darkOnSurfaceVariant
                                      : AppColors.lightOnSurfaceVariant,
                                ),
                              ),
                              Text(
                                isMg
                                    ? (_cleared
                                        ? 'Fahatokisana 0%'
                                        : 'Fahatokisana 92%')
                                    : (_cleared
                                        ? 'Confiance 0%'
                                        : 'Confiance 92%'),
                                style: AppTypography.labelSm(
                                  isDark
                                      ? AppColors.darkSuccess
                                      : AppColors.lightSuccess,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: _cleared ? 0 : 0.92,
                              minHeight: 10,
                              backgroundColor: isDark
                                  ? AppColors.darkSurfaceContainerHigh
                                  : AppColors.lightSurfaceContainerHigh,
                              valueColor: AlwaysStoppedAnimation(
                                isDark
                                    ? AppColors.darkSuccess
                                    : AppColors.lightSuccess,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            outputText,
                            style: AppTypography.captionMd(
                              isDark
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: FilledButton.icon(
                              onPressed: () {
                                state.triggerHaptic();
                                setState(() => _reading = true);
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.lightPrimary,
                                foregroundColor: isDark
                                    ? AppColors.darkOnPrimary
                                    : AppColors.lightOnPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.volume_up),
                              label: Text(
                                isMg
                                    ? 'Vakiana mafy (Voix)'
                                    : 'Lire à voix haute',
                                style: AppTypography.labelLg(
                                  isDark
                                      ? AppColors.darkOnPrimary
                                      : AppColors.lightOnPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 54,
                                  child: FilledButton.tonalIcon(
                                    onPressed: () async {
                                      final ctrl = TextEditingController(
                                        text: outputText.replaceAll(
                                            RegExp(r'^[«]\s*|\s*[»]$'), ''),
                                      );
                                      final res = await showDialog<String>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: Text(isMg
                                              ? 'Ahitsy ny soratra'
                                              : 'Corriger le texte'),
                                          content: TextField(controller: ctrl),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx),
                                              child: Text(isMg
                                                  ? 'Aoka ihany'
                                                  : 'Annuler'),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, ctrl.text),
                                              child: Text(isMg
                                                  ? 'Tehirizo'
                                                  : 'Valider'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (res != null && res.trim().isNotEmpty) {
                                        setState(() {
                                          _customOutput = '« ${res.trim()} »';
                                          _cleared = false;
                                        });
                                      }
                                    },
                                    icon: const Icon(Icons.edit),
                                    label: Text(isMg ? 'Ahitsy' : 'Corriger'),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 54,
                                  child: FilledButton.tonalIcon(
                                    onPressed: () {
                                      state.triggerHaptic();
                                      setState(() {
                                        _cleared = true;
                                        _reading = false;
                                      });
                                    },
                                    icon: const Icon(Icons.backspace),
                                    label: Text(isMg ? 'Fafana' : 'Effacer'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_reading) ...[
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
                                    Icons.graphic_eq,
                                    color: isDark
                                        ? AppColors.darkOnSuccessContainer
                                        : AppColors.lightOnSuccessContainer,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isMg
                                          ? 'Eo am-pamakiana mafy + hovotra...'
                                          : 'Lecture vocale en cours + retour haptique...',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.labelSm(fg)),
        ],
      ),
    );
  }
}

class _LandmarksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final framePaint = Paint()
      ..color = AppColors.brandTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final rect = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.06,
      size.width * 0.84,
      size.height * 0.85,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(20)),
      framePaint,
    );

    final linePaint = Paint()
      ..color = AppColors.brandTeal
      ..strokeWidth = 2.5;
    final fillPaint = Paint()..color = AppColors.brandTeal;
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final lShoulder = Offset(size.width * 0.36, size.height * 0.60);
    final rShoulder = Offset(size.width * 0.64, size.height * 0.60);
    final lWrist = Offset(size.width * 0.31, size.height * 0.48);
    final rWrist = Offset(size.width * 0.69, size.height * 0.47);

    canvas.drawLine(lShoulder, rShoulder, linePaint);
    canvas.drawLine(lShoulder, lWrist, linePaint);
    canvas.drawLine(rShoulder, rWrist, linePaint);

    for (final pt in [lShoulder, rShoulder, lWrist, rWrist]) {
      canvas.drawCircle(pt, 6, fillPaint);
      canvas.drawCircle(pt, 6, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
