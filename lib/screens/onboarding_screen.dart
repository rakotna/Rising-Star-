import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image_fallback.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 1;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.lightOnPrimary;
    final onSurface = isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onSurfaceVariant =
        isDark ? AppColors.darkOnSurfaceVariant : AppColors.lightOnSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            children: [
              // Stepper + Language + Skip
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    children: [1, 2, 3].map((idx) {
                      final active = _step == idx;
                      return GestureDetector(
                        onTap: () {
                          state.triggerHaptic();
                          setState(() => _step = idx);
                        },
                        child: Container(
                          constraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                          alignment: Alignment.center,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: active ? 32 : 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: active
                                  ? primaryColor
                                  : (isDark
                                      ? AppColors.darkOutlineVariant
                                      : AppColors.lightOutlineVariant),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  Row(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: state.toggleLang,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.translate, size: 18),
                        label: Text(
                          isMg ? 'MG / fr' : 'FR / mg',
                          style: AppTypography.labelSm(onSurface),
                        ),
                      ),
                      TextButton(
                        onPressed: state.completeOnboarding,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(
                          isMg ? 'Handingana' : 'Passer',
                          style: AppTypography.labelLg(onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Expanded(
                child: _step == 1
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceContainerLow
                                  : AppColors.lightSurfaceContainerLowest,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 12,
                                  color: Color(0x14000000),
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: AssetImageFallback(
                              imageKey: ImageAssetKey.onboardingHands,
                              alt: isMg
                                  ? "Tanana roa mifandray amin'ny tenin'ny tanana"
                                  : 'Deux personnes communiquant en langue des signes',
                              width: double.infinity,
                              height: 192,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSecondaryContainer
                                  : AppColors.lightSecondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Icon(
                                  Icons.vibration,
                                  size: 18,
                                  color: isDark
                                      ? AppColors.darkOnSecondaryContainer
                                      : AppColors.lightOnSecondaryContainer,
                                ),
                                Text(
                                  isMg
                                      ? '100% Hita maso & Mihovotra'
                                      : '100% Visuel & Haptique',
                                  style: AppTypography.labelSm(
                                    isDark
                                        ? AppColors.darkOnSecondaryContainer
                                        : AppColors.lightOnSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isMg
                                ? "Tongasoa eto amin'ny Rising Star"
                                : 'Bienvenue sur Rising Star',
                            style: AppTypography.headlineLg(onSurface),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isMg
                                ? "Mifandraisa mora foana eo amin'ny olona marenina sy ny olona mandre eto Madagasikara. Tsy mila feo na oviana na oviana."
                                : 'Communiquez librement entre personnes sourdes et entendantes à Madagascar. Tout est visuel, écrit et tactile.',
                            style: AppTypography.bodyLg(onSurfaceVariant),
                          ),
                        ],
                      )
                    : _step == 2
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMg ? "Dingana 2 amin'ny 3" : 'Étape 2 sur 3',
                                style: AppTypography.labelSm(
                                  isDark
                                      ? AppColors.darkSecondary
                                      : AppColors.lightSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isMg
                                    ? 'Fidio ny fiteninao'
                                    : 'Choisissez votre langue',
                                style: AppTypography.headlineLg(onSurface),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isMg
                                    ? "Azonao ovaina amin'ny tsindry iray foana ny fiteny."
                                    : 'Vous pouvez basculer entre le malagasy et le français en un tap.',
                                style: AppTypography.bodyLg(onSurfaceVariant),
                              ),
                              const SizedBox(height: 20),
                              _LangOptionCard(
                                title: 'Malagasy',
                                subtitle: 'Fiteny fototra (Par défaut)',
                                icon: Icons.language,
                                selected: state.lang == AppLang.mg,
                                onTap: () => state.setLang(AppLang.mg),
                              ),
                              const SizedBox(height: 16),
                              _LangOptionCard(
                                title: 'Français',
                                subtitle: 'Interface et sous-titres',
                                icon: Icons.translate,
                                selected: state.lang == AppLang.fr,
                                onTap: () => state.setLang(AppLang.fr),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMg ? "Dingana 3 amin'ny 3" : 'Étape 3 sur 3',
                                style: AppTypography.labelSm(
                                  isDark
                                      ? AppColors.darkSecondary
                                      : AppColors.lightSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isMg
                                    ? 'Alalana ilaina'
                                    : 'Autorisations simples',
                                style: AppTypography.headlineLg(onSurface),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isMg
                                    ? "Ampiasaina eo amin'ny findainao ihany ny sary sy ny feo."
                                    : "Traitement sur l'appareil : vos vidéos restent privées.",
                                style: AppTypography.bodyLg(onSurfaceVariant),
                              ),
                              const SizedBox(height: 20),
                              _PermissionCard(
                                icon: Icons.videocam,
                                title: isMg ? 'Fakan-tsary (Caméra)' : 'Caméra',
                                body: isMg
                                    ? 'Mamaky ny fihetsiky ny tanana sy mandika izany ho soratra.'
                                    : 'Détecte vos signes et les traduit en texte lisible.',
                                containerBg: isDark
                                    ? AppColors.darkPrimaryContainer
                                    : AppColors.lightPrimaryContainer,
                                containerFg: isDark
                                    ? AppColors.darkOnPrimaryContainer
                                    : AppColors.lightOnPrimaryContainer,
                              ),
                              const SizedBox(height: 14),
                              _PermissionCard(
                                icon: Icons.mic,
                                title: isMg
                                    ? 'Mikrô (Microphone)'
                                    : 'Microphone',
                                body: isMg
                                    ? "Mandika ny feon'ny mpiteny ho soratra lehibe eo no ho eo."
                                    : 'Transcrit la voix des interlocuteurs en grands sous-titres.',
                                containerBg: isDark
                                    ? AppColors.darkSecondaryContainer
                                    : AppColors.lightSecondaryContainer,
                                containerFg: isDark
                                    ? AppColors.darkOnSecondaryContainer
                                    : AppColors.lightOnSecondaryContainer,
                              ),
                            ],
                          ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () {
                    if (_step < 3) {
                      state.triggerHaptic();
                      setState(() => _step++);
                    } else {
                      state.completeOnboarding();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: Icon(_step < 3 ? Icons.arrow_forward : Icons.check_circle),
                  label: Text(
                    _step == 1
                        ? (isMg ? 'Manomboka' : 'Commencer')
                        : _step == 2
                            ? (isMg ? 'Manaraka' : 'Suivant')
                            : (isMg ? 'Avela & Hiditra' : 'Autoriser et entrer'),
                    style: AppTypography.labelLg(onPrimary),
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

class _LangOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _LangOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? (isDark
            ? AppColors.darkPrimaryContainer
            : AppColors.lightPrimaryContainer)
        : (isDark
            ? AppColors.darkSurfaceContainerLow
            : AppColors.lightSurfaceContainerLowest);
    final fg = selected
        ? (isDark
            ? AppColors.darkOnPrimaryContainer
            : AppColors.lightOnPrimaryContainer)
        : (isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            width: selected ? 2 : 1,
            color: selected
                ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : (isDark
                    ? AppColors.darkOutlineVariant
                    : AppColors.lightOutlineVariant),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                    : (isDark
                        ? AppColors.darkSurfaceContainer
                        : AppColors.lightSurfaceContainer),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected
                    ? (isDark
                        ? AppColors.darkOnPrimary
                        : AppColors.lightOnPrimary)
                    : fg,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleLg(fg)),
                  Text(subtitle, style: AppTypography.labelSm(fg)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: fg,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color containerBg;
  final Color containerFg;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.containerBg,
    required this.containerFg,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceContainerLow
            : AppColors.lightSurfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: containerBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: containerFg),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleLg(
                    isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppTypography.bodyMd(
                    isDark
                        ? AppColors.darkOnSurfaceVariant
                        : AppColors.lightOnSurfaceVariant,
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
