import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_canvas.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/glass.dart';
import '../widgets/gradient_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isMg = state.isMg;

    return AppCanvas(
      glows: const [
        Glow(0.88, 0.08, Color(0x59FF3D8B), 0.42),
        Glow(0.5, 0.56, Color(0x3819D3F5), 0.46),
      ],
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Column(
                      children: [
                        _Header(
                          isMg: isMg,
                          onSkip: state.completeOnboarding,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 20, bottom: 16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _Headline(isMg: isMg),
                                _Hero(
                                  isMg: isMg,
                                  height:
                                      constraints.maxHeight < 900 ? 205 : 290,
                                ),
                                _BottomActions(
                                  isMg: isMg,
                                  onStart: state.completeOnboarding,
                                  onExplore: () async {
                                    await state.completeOnboarding();
                                    if (context.mounted) {
                                      state.navigate(AppScreen.accueil);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool isMg;
  final VoidCallback onSkip;

  const _Header({required this.isMg, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.onSurface,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.sign_language,
                  size: 22,
                  color: AppColors.bgIndigo,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'SignMada',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLg(
                    AppColors.onSurface,
                  ).copyWith(letterSpacing: -0.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: isMg ? 'Handingana' : 'Passer',
          child: Glass(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            blur: 16,
            onTap: onSkip,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isMg ? 'Handingana' : 'Passer',
                  style: AppTypography.labelMd(AppColors.onSurface),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.skip_next,
                  size: 18,
                  color: AppColors.onSurface,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  final bool isMg;

  const _Headline({required this.isMg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            isMg ? 'Mifampiresaha tsy misy' : 'Parlez sans',
            textAlign: TextAlign.center,
            style: AppTypography.displayLgMobile(AppColors.onSurface),
          ),
          BrandGradientText(
            isMg ? 'sakana' : 'barrière',
            style: AppTypography.displayLgMobile(AppColors.onSurface),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 310),
            child: Text(
              isMg
                  ? 'Fihetsika, feo ary soratra mifandray eo noho eo ho an’ny rehetra.'
                  : 'Signes, voix et texte traduits en direct entre personnes sourdes et entendantes.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd(AppColors.onSurfaceSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final bool isMg;
  final double height;

  const _Hero({required this.isMg, required this.height});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.brandCyan.withValues(alpha: 0.28),
                    AppColors.brandCyan.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandCyan.withValues(alpha: 0.1),
                border: Border.all(
                  color: AppColors.brandCyan.withValues(alpha: 0.2),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 220,
                height: height - 20,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black, Colors.black, Colors.transparent],
                    stops: [0, 0.68, 1],
                  ).createShader(rect),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(110),
                    ),
                    child: AssetImageFallback(
                      imageKey: ImageAssetKey.onboardingHands,
                      alt: isMg
                          ? 'Olona mifampiresaka amin’ny tenin’ny tanana'
                          : 'Personne communiquant en langue des signes',
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 24,
              left: 8,
              child: _Bubble(
                Icons.mic,
                isMg ? 'Feo' : 'Voix',
                _Tone.violet,
                -6,
              ),
            ),
            Positioned(
              bottom: 40,
              left: 16,
              child: _Bubble(
                Icons.subtitles,
                isMg ? 'Soratra' : 'Sous-titres',
                _Tone.blue,
                6,
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: _Bubble(
                Icons.photo_camera,
                isMg ? 'Fakan-tsary' : 'Caméra',
                _Tone.cyan,
                6,
              ),
            ),
            Positioned(
              bottom: 56,
              right: 8,
              child: _Bubble(
                Icons.sign_language,
                isMg ? 'Famantarana' : 'Signes',
                _Tone.pink,
                -6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Tone {
  cyan(Color(0xFF3BE3FF), AppColors.btnBlue, Color(0x6119D3F5)),
  violet(Color(0xFF9C7AFF), AppColors.primary, Color(0x667B4DFF)),
  pink(Color(0xFFFF6BA6), AppColors.btnPink, Color(0x61FF3D8B)),
  blue(Color(0xFF4791FF), AppColors.btnBlue, Color(0x661E6CF0));

  final Color from;
  final Color to;
  final Color glow;

  const _Tone(this.from, this.to, this.glow);
}

class _Bubble extends StatelessWidget {
  final IconData icon;
  final String label;
  final _Tone tone;
  final double degrees;

  const _Bubble(this.icon, this.label, this.tone, this.degrees);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: degrees * math.pi / 180,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tone.from, tone.to],
              ),
              boxShadow: [
                BoxShadow(
                  color: tone.glow,
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            foregroundDecoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  Colors.white.withValues(alpha: 0.28),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
            child: Icon(icon, size: 24, color: AppColors.onSurface),
          ),
        ),
        const SizedBox(height: 4),
        Glass(
          blur: 16,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Text(label, style: AppTypography.labelSm(AppColors.onSurface)),
        ),
      ],
    );
  }
}

class _BottomActions extends StatelessWidget {
  final bool isMg;
  final VoidCallback onStart;
  final VoidCallback onExplore;

  const _BottomActions({
    required this.isMg,
    required this.onStart,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GradientButton(
          onTap: onStart,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.waving_hand_outlined,
                size: 22,
                color: AppColors.onPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                isMg ? 'Hanomboka' : 'Commencer',
                style: AppTypography.titleMd(AppColors.onPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onExplore,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    isMg ? 'Hijery ny rakibolana' : 'Explorer le dictionnaire',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLg(AppColors.onSurface),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: AppColors.onSurface,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 68,
                height: 28,
                child: Stack(
                  children: [
                    _CommunityAvatar(
                      left: 0,
                      imageKey: ImageAssetKey.onboardingHands,
                    ),
                    _CommunityAvatar(
                      left: 20,
                      imageKey: ImageAssetKey.signCameraPerson,
                    ),
                    _CommunityAvatar(
                      left: 40,
                      imageKey: ImageAssetKey.meetingSpeaker,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  isMg
                      ? 'Namboarina niaraka tamin’ny fiarahamonina marenina'
                      : 'Conçu avec la communauté sourde',
                  style: AppTypography.labelMd(AppColors.onSurfaceSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommunityAvatar extends StatelessWidget {
  final double left;
  final ImageAssetKey imageKey;

  const _CommunityAvatar({required this.left, required this.imageKey});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.onSurface, width: 2),
        ),
        child: ClipOval(
          child: AssetImageFallback(
            imageKey: imageKey,
            alt: 'SignMada',
            width: 28,
            height: 28,
          ),
        ),
      ),
    );
  }
}
