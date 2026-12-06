import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../data/sign_repository.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_canvas.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/glass.dart';
import '../widgets/gradient_button.dart';
import 'sign_avatar_screen.dart';

class SignDetailScreen extends StatelessWidget {
  final String signId;

  const SignDetailScreen({super.key, required this.signId});

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature : bientôt disponible')));
  }

  @override
  Widget build(BuildContext context) {
    final repository = SignRepository.instance;
    final state = AppStateScope.of(context);
    final sign = repository.byId(signId);
    final isMg = state.isMg;
    final frenchTitle = sign.titleFr;
    final malagasyTitle = sign.titleMg;

    return AppCanvas(
      glows: const [Glow(0.86, 0.68, Color(0x40FF3D8B), 0.45)],
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _Hero(
            sign: sign,
            isMg: isMg,
            onPlay: () {
              if (!SignAvatarScreen.supportsSign(sign.id)) {
                _showComingSoon(
                  context,
                  isMg ? 'Horonan-tsary' : 'Lecture vidéo',
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SignAvatarScreen(signIds: [sign.id]),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 8,
                  children: [
                    Text(
                      isMg ? sign.levelMg : sign.levelFr,
                      style: AppTypography.titleMd(AppColors.accentGold),
                    ),
                    if (sign.validated)
                      Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 18,
                            color: AppColors.brandCyan,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isMg ? 'Nohamarinina' : 'Validé',
                            style: AppTypography.labelMd(
                              AppColors.onSurfaceSecondary,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  isMg ? 'Ahoana no hanaovana azy' : 'Comment le signer',
                  style: AppTypography.titleLg(AppColors.onSurface),
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  icon: _categoryIcon(sign.category),
                  tint: AppColors.brandPink,
                  label: isMg ? 'SOKAJY' : 'CATÉGORIE',
                  value: _categoryLabel(sign.category, isMg),
                  valueStyle: AppTypography.titleMd(AppColors.onSurface),
                ),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.speed,
                          tint: AppColors.brandCyan,
                          label: isMg ? 'HAINGANA' : 'VITESSE',
                          value: '0,5x / 1x',
                          valueStyle: AppTypography.labelLg(AppColors.onSurface)
                              .copyWith(
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.translate,
                          tint: AppColors.brandPink,
                          label: isMg ? 'TENY' : 'LANGUE',
                          value: isMg ? 'Malagasy' : sign.language,
                          valueStyle:
                              AppTypography.labelLg(AppColors.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GradientButton(
                  onTap: () {
                    Navigator.of(context).pop();
                    state.navigate(AppScreen.signesTexte);
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          isMg
                              ? 'Hampihatra amin’ny fakantsary'
                              : 'Pratiquer avec la caméra',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTypography.titleMd(AppColors.onPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward,
                        size: 22,
                        color: AppColors.onPrimary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ListenableBuilder(
                        listenable: repository,
                        builder: (context, _) {
                          final favorite = repository.isFavorite(sign.id);
                          return _SecondaryButton(
                            icon: favorite
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            label: isMg ? 'Ankafizina' : 'Favori',
                            selected: favorite,
                            onTap: () => repository.toggleFavorite(sign.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SecondaryButton(
                        icon: Icons.share_outlined,
                        label: isMg ? 'Zarao' : 'Partager',
                        onTap: () => SharePlus.instance.share(
                          ShareParams(
                            text:
                                'Signe « $frenchTitle / $malagasyTitle » sur SignMada.',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final SignEntry sign;
  final bool isMg;
  final VoidCallback onPlay;

  const _Hero({
    required this.sign,
    required this.isMg,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: 320 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AssetImageFallback(
            imageKey: sign.imageKey,
            alt: sign.displayTitle,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.7, -0.7),
                end: Alignment(0.7, 0.7),
                colors: [
                  Color(0x52FF843C),
                  Color(0x47FF3D8B),
                  Color(0x592B1A7E),
                ],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x1A1B1464),
                  Color(0x591B1464),
                  Color(0xFF1D1567),
                ],
                stops: [0, 0.58, 1],
              ),
            ),
          ),
          Positioned(
            top: top + 16,
            left: 16,
            child: Column(
              children: [
                Semantics(
                  button: true,
                  label: isMg ? 'Hiverina' : 'Retour à l’accueil',
                  child: Glass(
                    width: 48,
                    height: 48,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Center(
                      child: Text(
                        '«',
                        style: AppTypography.titleLg(AppColors.onSurface)
                            .copyWith(height: 1),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isMg ? 'Hiverina' : 'Retour',
                  style: AppTypography.labelSm(AppColors.onSurface).copyWith(
                    shadows: const [
                      Shadow(
                        color: Color(0x40000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: EdgeInsets.only(bottom: 20, top: top),
              child: Semantics(
                button: true,
                label:
                    isMg ? 'Hijery ny famantarana' : 'Lire la vidéo du signe',
                child: Glass(
                  width: 64,
                  height: 64,
                  onTap: onPlay,
                  shadows: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 15,
                      offset: Offset(0, 10),
                      spreadRadius: -3,
                    ),
                  ],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.play_arrow,
                        size: 30,
                        color: AppColors.onSurface,
                      ),
                      Text(
                        isMg ? 'Hijery' : 'Lire',
                        style: AppTypography.labelSm(AppColors.onSurface)
                            .copyWith(height: 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sign.titleFr,
                  style: AppTypography.displayLgMobile(AppColors.onSurface)
                      .copyWith(height: 1.25),
                ),
                const SizedBox(height: 4),
                Text(
                  sign.titleMg,
                  style: AppTypography.titleMd(AppColors.onSurfaceSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String label;
  final String value;
  final TextStyle valueStyle;

  const _InfoCard({
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
    required this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tint.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, size: 20, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSm(AppColors.onSurfaceSecondary),
                ),
                Text(
                  value,
                  style: valueStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.98,
        child: Glass(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? AppColors.accentGold : AppColors.onSurface,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: AppTypography.labelLg(AppColors.onSurface),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _categoryLabel(SignCategory category, bool isMg) {
  if (!isMg) {
    return switch (category) {
      SignCategory.urgence => 'Urgence',
      SignCategory.travail => 'Travail',
      SignCategory.sante => 'Santé',
      SignCategory.salutations => 'Salutations',
      SignCategory.chiffres => 'Chiffres',
      SignCategory.nature => 'Nature',
    };
  }
  return switch (category) {
    SignCategory.urgence => 'Vonjy',
    SignCategory.travail => 'Asa',
    SignCategory.sante => 'Fahasalamana',
    SignCategory.salutations => 'Fiarahabana',
    SignCategory.chiffres => 'Isa',
    SignCategory.nature => 'Natiora',
  };
}

IconData _categoryIcon(SignCategory category) {
  return switch (category) {
    SignCategory.urgence => Icons.emergency,
    SignCategory.travail => Icons.work_outline,
    SignCategory.sante => Icons.medical_services_outlined,
    SignCategory.salutations => Icons.waving_hand,
    SignCategory.chiffres => Icons.pin_outlined,
    SignCategory.nature => Icons.landscape_outlined,
  };
}
