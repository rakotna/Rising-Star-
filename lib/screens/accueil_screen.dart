import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/companion_app_launcher.dart';
import '../data/sign_repository.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_canvas.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/glass.dart';
import 'sign_detail_screen.dart';

Route<void> _slide(Widget page) => PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Cubic(0.2, 0, 0, 1),
        ),
        child: child,
      ),
    );

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  final _repository = SignRepository.instance;
  final _searchController = TextEditingController();
  final _companionLauncher = CompanionAppLauncher();
  SignCategory _category = SignCategory.urgence;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(SignEntry sign) {
    Navigator.of(context).push(
      _slide(SignDetailScreen(signId: sign.id)),
    );
  }

  Future<void> _openCompanionApp() async {
    try {
      await _companionLauncher.open();
    } on PlatformException catch (error) {
      if (!mounted) return;
      final message = error.code == 'companion_not_installed'
          ? (AppStateScope.of(context).isMg
              ? 'Tsy hita ny rindranasa fifandraisana.'
              : 'L’application de communication n’est pas installée.')
          : (error.message ?? error.code);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } on UnsupportedError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text(error.message ?? 'Android only')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isMg = appState.isMg;
    final results = _repository.search(
      query: _query,
      category: _query.isEmpty ? _category : null,
    );
    final isDefaultView = _query.isEmpty && _category == SignCategory.urgence;

    return AppCanvas(
      glows: const [
        Glow(0.86, 0.12, Color(0x4DFF3D8B), 0.4),
        Glow(0.18, 0.58, Color(0x2E19D3F5), 0.45),
      ],
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
              children: [
                _Greeting(
                  isMg: isMg,
                  onEmergency: () => appState.navigate(AppScreen.urgence),
                ),
                const SizedBox(height: 16),
                _SearchPill(
                  controller: _searchController,
                  isMg: isMg,
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 16),
                _CategoryChips(
                  selected: _category,
                  isMg: isMg,
                  onSelected: (category) => setState(() {
                    _category = category;
                    _query = '';
                    _searchController.clear();
                  }),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isDefaultView
                            ? (isMg ? 'Famantarana anio' : 'Signe du jour')
                            : (_query.isEmpty
                                ? _categoryLabel(_category, isMg)
                                : (isMg ? 'Valiny' : 'Résultats')),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleLg(AppColors.onSurface),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openDetail(_repository.signOfTheDay),
                      child: Text(
                        isMg ? 'JEREO REHETRA' : 'TOUT VOIR',
                        style: AppTypography.labelSm(
                          AppColors.onSurfaceSecondary,
                        ).copyWith(
                          letterSpacing: 0.6,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.onSurfaceSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isDefaultView)
                  _FeaturedStack(
                    sign: _repository.signOfTheDay,
                    isMg: isMg,
                    onOpen: () => _openDetail(_repository.signOfTheDay),
                  )
                else if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      isMg
                          ? 'Tsy misy famantarana hita.'
                          : 'Aucun signe trouvé.',
                      style: AppTypography.bodyMd(
                        AppColors.onSurfaceSecondary,
                      ),
                    ),
                  )
                else
                  for (final sign in results)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _SignCard(
                        sign: sign,
                        isMg: isMg,
                        onOpen: () => _openDetail(sign),
                      ),
                    ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 398),
                  child: _BottomNav(
                    isMg: isMg,
                    onTranslate: () => appState.navigate(AppScreen.voixSignes),
                    onChat: _openCompanionApp,
                    onSettings: () => appState.navigate(AppScreen.parametres),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  final bool isMg;
  final VoidCallback onEmergency;

  const _Greeting({required this.isMg, required this.onEmergency});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.avatarGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.onSurface.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.waving_hand,
                size: 26,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMg ? 'Salama !' : 'Salama !',
                  style: AppTypography.labelMd(AppColors.onSurfaceSecondary),
                ),
                Text(
                  isMg ? 'Tongasoa' : 'Bienvenue',
                  style: AppTypography.titleLg(AppColors.onSurface),
                ),
              ],
            ),
          ],
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              label: isMg ? 'Vonjy taitra' : 'Alertes d’urgence',
              child: Glass(
                width: 48,
                height: 48,
                blur: 18,
                onTap: onEmergency,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      size: 22,
                      color: AppColors.onSurface,
                    ),
                    Positioned(
                      top: 11,
                      right: 11,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.bgIndigo),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isMg ? 'Vonjy' : 'Urgences',
              style: AppTypography.labelSm(AppColors.onSurfaceSecondary),
            ),
          ],
        ),
      ],
    );
  }
}

class _SearchPill extends StatelessWidget {
  final TextEditingController controller;
  final bool isMg;
  final ValueChanged<String> onChanged;

  const _SearchPill({
    required this.controller,
    required this.isMg,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: AppColors.onSurface,
              style: AppTypography.bodyMd(AppColors.onSurface),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText:
                    isMg ? 'Mitadiava famantarana...' : 'Rechercher un signe…',
                hintStyle: AppTypography.bodyMd(
                  AppColors.onSurfaceSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: isMg ? 'Hitady' : 'Rechercher',
            child: Pressable(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.search,
                  size: 22,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final SignCategory selected;
  final bool isMg;
  final ValueChanged<SignCategory> onSelected;

  const _CategoryChips({
    required this.selected,
    required this.isMg,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const categories = [
      SignCategory.urgence,
      SignCategory.travail,
      SignCategory.sante,
      SignCategory.salutations,
      SignCategory.nature,
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final category = categories[index];
          final active = category == selected;
          final content = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _categoryIcon(category),
                size: 18,
                color:
                    active ? AppColors.brandCyan : AppColors.onSurfaceSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                _categoryLabel(category, isMg),
                style: AppTypography.labelMd(AppColors.onSurface),
              ),
            ],
          );

          return Semantics(
            button: true,
            selected: active,
            label: _categoryLabel(category, isMg),
            child: Pressable(
              onTap: () => onSelected(category),
              scale: 0.97,
              child: active
                  ? Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.chipActiveFill,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: content,
                      ),
                    )
                  : Glass(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: content,
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _FeaturedStack extends StatelessWidget {
  final SignEntry sign;
  final bool isMg;
  final VoidCallback onOpen;

  const _FeaturedStack({
    required this.sign,
    required this.isMg,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 12,
            right: 12,
            bottom: -12,
            height: 40,
            child: Opacity(
              opacity: 0.6,
              child: Transform.scale(
                scale: 0.96,
                child: const Glass(
                  radius: 26,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
          _SignCard(sign: sign, isMg: isMg, onOpen: onOpen),
        ],
      ),
    );
  }
}

class _SignCard extends StatelessWidget {
  final SignEntry sign;
  final bool isMg;
  final VoidCallback onOpen;

  const _SignCard({
    required this.sign,
    required this.isMg,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 26,
      padding: const EdgeInsets.all(12),
      shadows: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 25,
          offset: Offset(0, 20),
          spreadRadius: -5,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AssetImageFallback(
                    imageKey: sign.imageKey,
                    alt: sign.displayTitle,
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentGold,
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D000000),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        _categoryLabel(sign.category, isMg),
                        style: AppTypography.labelSm(AppColors.bgIndigo),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sign.validated)
                  Row(
                    children: [
                      const Icon(
                        Icons.verified,
                        size: 16,
                        color: AppColors.brandCyan,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          isMg
                              ? 'Nohamarinin’ny fiarahamonina marenina'
                              : 'Validé par la communauté sourde',
                          style: AppTypography.labelMd(
                            AppColors.onSurfaceSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 4),
                Text(
                  sign.displayTitle,
                  style: AppTypography.headlineMd(AppColors.onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    isMg ? sign.levelMg : sign.levelFr,
                    style: AppTypography.labelMd(AppColors.accentGold),
                  ),
                ),
                Glass(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onTap: onOpen,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.play_arrow,
                        size: 18,
                        color: AppColors.onSurface,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isMg ? 'Jereo' : 'Voir le signe',
                        style: AppTypography.labelMd(AppColors.onSurface),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final bool isMg;
  final VoidCallback onTranslate;
  final VoidCallback onChat;
  final VoidCallback onSettings;

  const _BottomNav({
    required this.isMg,
    required this.onTranslate,
    required this.onChat,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 40,
      blur: 22,
      fill: AppColors.navFill,
      border: AppColors.navBorder,
      padding: const EdgeInsets.all(8),
      shadows: const [
        BoxShadow(
          color: Color(0x8C0A0628),
          blurRadius: 36,
          offset: Offset(0, 14),
        ),
      ],
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Semantics(
              selected: true,
              label: isMg ? 'Fandraisana' : 'Accueil',
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.home,
                      size: 22,
                      color: AppColors.onPrimary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isMg ? 'Accueil' : 'Accueil',
                          style: AppTypography.labelMd(AppColors.onPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: _NavItem(
              Icons.sign_language,
              isMg ? 'Adika' : 'Traduire',
              onTranslate,
            ),
          ),
          Expanded(
            flex: 4,
            child: _NavItem(
              Icons.chat_bubble_outline,
              isMg ? 'Resaka' : 'Discuter',
              onChat,
            ),
          ),
          Expanded(
            flex: 4,
            child: _NavItem(
              Icons.settings_outlined,
              isMg ? 'Fikirana' : 'Réglages',
              onSettings,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavItem(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Glass(
        width: 64,
        height: 52,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: AppColors.onSurfaceSecondary),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: AppTypography.labelSm(AppColors.onSurfaceSecondary)
                  .copyWith(fontSize: 11, height: 1),
            ),
          ],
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
