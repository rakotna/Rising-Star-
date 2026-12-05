import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_top_bar.dart';

class VoixTexteScreen extends StatefulWidget {
  const VoixTexteScreen({super.key});

  @override
  State<VoixTexteScreen> createState() => _VoixTexteScreenState();
}

class _VoixTexteScreenState extends State<VoixTexteScreen> {
  bool _listening = true;
  bool _savedToast = false;

  final List<TranscriptEntry> _history = const [
    TranscriptEntry(
      id: 't1',
      speaker: 'Miaro',
      roleMg: 'Mpandray',
      roleFr: 'Accueil',
      time: '09:38',
      textMg: 'Efa vonona ve ny fitaovana rehetra ?',
      textFr: 'Est-ce que tout le matériel est prêt ?',
    ),
    TranscriptEntry(
      id: 't2',
      speaker: 'Fanja',
      roleMg: 'Mpikarakara',
      roleFr: 'Organisatrice',
      time: '09:39',
      textMg: 'Eny, efa voapetraka ny efijery sy ny dikanteny.',
      textFr: "Oui, l'écran et le sous-titrage sont prêts.",
    ),
  ];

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
              title: isMg ? 'Feo → Soratra' : 'Voix → Texte',
              onBack: () => state.navigate(AppScreen.accueil),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.lightSecondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.person,
                                      size: 18,
                                      color:
                                          AppColors.lightOnSecondaryContainer),
                                  const SizedBox(width: 6),
                                  Text(
                                    isMg
                                        ? 'Mpandahateny 1 • Miaro'
                                        : 'Locuteur 1 • Miaro',
                                    style: AppTypography.labelSm(
                                        AppColors.lightOnSecondaryContainer),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.graphic_eq,
                                  size: 18,
                                  color: isDark
                                      ? AppColors.darkOnPrimary
                                      : AppColors.lightOnPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isMg ? 'Mivantana' : 'En direct',
                                  style: AppTypography.labelSm(
                                    isDark
                                        ? AppColors.darkOnPrimary
                                        : AppColors.lightOnPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isMg
                              ? "« Tongasoa amin'ny fivoriana maraina. Afaka manomboka amin'ny fandaharam-potoana isika izao. »"
                              : "« Bienvenue à la réunion de ce matin. Nous pouvons commencer l'ordre du jour. »",
                          style: AppTypography.captionLg(
                            isDark
                                ? AppColors.darkOnPrimary
                                : AppColors.lightOnPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isMg ? 'Tantara mifanarakaraka' : 'Historique défilant',
                    style: AppTypography.labelLg(
                      isDark
                          ? AppColors.darkOnSurfaceVariant
                          : AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._history.map((entry) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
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
                                '${entry.speaker} (${isMg ? entry.roleMg : entry.roleFr})',
                                style: AppTypography.labelSm(
                                  isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.lightPrimary,
                                ),
                              ),
                              Text(
                                entry.time,
                                style: AppTypography.labelSm(
                                  isDark
                                      ? AppColors.darkOnSurfaceVariant
                                      : AppColors.lightOnSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isMg ? entry.textMg : entry.textFr,
                            style: AppTypography.bodyLg(
                              isDark
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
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
                    height: 60,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        state.triggerHaptic();
                        setState(() => _listening = !_listening);
                      },
                      icon: Icon(_listening ? Icons.mic : Icons.mic_off, size: 28),
                      label: Text(
                        _listening
                            ? (isMg
                                ? 'Mihaino (Tsindrio raha hajanona)'
                                : 'Écoute active (Appuyer pour pause)')
                            : (isMg
                                ? 'Mikrô mijanona • Avereno'
                                : 'Micro en pause • Reprendre'),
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
                        setState(() => _savedToast = true);
                      },
                      icon: const Icon(Icons.save),
                      label: Text(
                        isMg
                            ? 'Tehirizo ny soratra'
                            : 'Enregistrer la transcription',
                      ),
                    ),
                  ),
                  if (_savedToast) ...[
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
                          Text(
                            isMg
                                ? 'Voatahiry soa aman-tsara!'
                                : 'Transcription enregistrée !',
                            style: AppTypography.labelSm(
                              isDark
                                  ? AppColors.darkOnSuccessContainer
                                  : AppColors.lightOnSuccessContainer,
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
