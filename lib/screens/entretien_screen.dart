import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_top_bar.dart';

class EntretienScreen extends StatefulWidget {
  const EntretienScreen({super.key});

  @override
  State<EntretienScreen> createState() => _EntretienScreenState();
}

class _EntretienScreenState extends State<EntretienScreen> {
  String _category = 'presentation';
  String? _customDisplay;
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final displayed = _customDisplay ??
        (isMg
            ? "« Manana traikefa 3 taona amin'ny informatika aho. »"
            : "« J'ai 3 ans d'expérience en informatique. »");

    final phrases = _category == 'presentation'
        ? [
            (
              'Vonona hanomboka avy hatrany aho.',
              'Je suis disponible immédiatement.'
            ),
            (
              "Afaka miresaka amin'ny soratra ve isika ?",
              'Pouvons-nous échanger par écrit ?'
            ),
          ]
        : _category == 'experience'
            ? [
                (
                  "Manana traikefa 3 taona amin'ny informatika aho.",
                  "J'ai 3 ans d'expérience en informatique."
                ),
                (
                  'Efa niasa tamina ekipa maromaro aho.',
                  "J'ai travaillé au sein de plusieurs équipes."
                ),
              ]
            : [
                (
                  'Inona ny ora fiasana isan’andro azafady ?',
                  'Quels sont les horaires quotidiens ?'
                ),
                (
                  'Misaotra betsaka tamin’ny fotoana natokana.',
                  'Merci beaucoup pour votre temps.'
                ),
              ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: isMg ? 'Resadresaka asa' : 'Mode Entretien',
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
                          ? AppColors.darkPrimaryContainer
                          : AppColors.lightPrimaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.visibility,
                          color: isDark
                              ? AppColors.darkOnPrimaryContainer
                              : AppColors.lightOnPrimaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isMg
                                ? 'Mahita mivantana ny soratrao ny mpampiasa.'
                                : "L'interlocuteur voit ce texte en grand format.",
                            style: AppTypography.labelLg(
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

                  // Large Display Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceContainerLow
                          : AppColors.lightSurfaceContainerLowest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMg ? 'Hafatra aseho' : 'Message affiché',
                          style: AppTypography.labelSm(
                            isDark
                                ? AppColors.darkSecondary
                                : AppColors.lightSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          displayed,
                          style: AppTypography.captionLg(
                            isDark
                                ? AppColors.darkOnSurface
                                : AppColors.lightOnSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ENY / TSIA
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: FilledButton.icon(
                            onPressed: () {
                              state.triggerHaptic();
                              setState(() => _customDisplay = '« Eny / Oui »');
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppColors.darkSuccessContainer
                                  : AppColors.lightSuccessContainer,
                              foregroundColor: isDark
                                  ? AppColors.darkOnSuccessContainer
                                  : AppColors.lightOnSuccessContainer,
                            ),
                            icon: const Icon(Icons.check_circle),
                            label: Text(isMg ? 'ENY' : 'OUI'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: FilledButton.icon(
                            onPressed: () {
                              state.triggerHaptic();
                              setState(() => _customDisplay = '« Tsia / Non »');
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppColors.darkErrorContainer
                                  : AppColors.lightErrorContainer,
                              foregroundColor: isDark
                                  ? AppColors.darkOnErrorContainer
                                  : AppColors.lightOnErrorContainer,
                            ),
                            icon: const Icon(Icons.cancel),
                            label: Text(isMg ? 'TSIA' : 'NON'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          selected: _category == 'presentation',
                          onSelected: (_) =>
                              setState(() => _category = 'presentation'),
                          label: Text(
                              isMg ? 'Fampahafantarana' : 'Présentation'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          selected: _category == 'experience',
                          onSelected: (_) =>
                              setState(() => _category = 'experience'),
                          label: Text(isMg ? 'Traikefa' : 'Expérience'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          selected: _category == 'conditions',
                          onSelected: (_) =>
                              setState(() => _category = 'conditions'),
                          label: Text(isMg ? 'Fepetra' : 'Conditions'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...phrases.map((p) {
                    final text = isMg ? p.$1 : p.$2;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          state.triggerHaptic();
                          setState(() => _customDisplay = '« $text »');
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceContainerLow
                                : AppColors.lightSurfaceContainerLowest,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            text,
                            style: AppTypography.bodyMd(
                              isDark
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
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
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: isMg
                            ? 'Hanoratra valiny haingana...'
                            : 'Écrire une réponse rapide...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () {
                      final t = _ctrl.text.trim();
                      if (t.isNotEmpty) {
                        state.triggerHaptic();
                        setState(() => _customDisplay = '« $t »');
                        _ctrl.clear();
                      }
                    },
                    style: IconButton.styleFrom(
                      minimumSize: const Size(56, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.send),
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
