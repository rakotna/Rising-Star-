import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class UrgenceScreen extends StatefulWidget {
  const UrgenceScreen({super.key});

  @override
  State<UrgenceScreen> createState() => _UrgenceScreenState();
}

class _UrgenceScreenState extends State<UrgenceScreen> {
  bool _fireMode = true;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isMg = state.isMg;

    return Scaffold(
      backgroundColor: AppColors.emergencyRed,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flashlight_on,
                            size: 20, color: AppColors.lightError),
                        const SizedBox(width: 6),
                        Text(
                          isMg
                              ? 'Jiro & Hovotra mandeha'
                              : 'Flash & Vibration actifs',
                          style: AppTypography.labelSm(AppColors.lightError),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: state.toggleLang,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.lightOnSurface,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.translate, size: 18),
                    label: Text(state.lang.name.toUpperCase()),
                  ),
                ],
              ),
              Column(
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _fireMode
                          ? Icons.local_fire_department
                          : Icons.medical_services,
                      size: 64,
                      color: AppColors.emergencyRed,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _fireMode
                        ? (isMg ? 'AFO — MIVOAKA!' : 'AFO — SORTEZ !')
                        : (isMg
                            ? 'VONJY ARA-PAHASALAMANA!'
                            : 'URGENCE MÉDICALE !'),
                    textAlign: TextAlign.center,
                    style: AppTypography.displayLgMobile(Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _fireMode
                        ? (isMg
                            ? "Fanairana voamarina ao amin'ny rihana. Aza mampiasa ascenseur."
                            : "Alarme incendie détectée à l'étage. N'utilisez pas l'ascenseur.")
                        : (isMg
                            ? 'Mila dokotera eo no ho eo. Asehoy ity efijery ity.'
                            : "Besoin d'une assistance médicale immédiate."),
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyLg(Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        selected: _fireMode,
                        onSelected: (_) => setState(() => _fireMode = true),
                        label: Text(isMg ? 'Afo / Evakio' : 'Incendie'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        selected: !_fireMode,
                        onSelected: (_) => setState(() => _fireMode = false),
                        label: Text(isMg ? 'Fahasalamana' : 'Médical'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _fireMode
                                  ? Icons.directions_run
                                  : Icons.local_hospital,
                              color: AppColors.emergencyRed,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _fireMode
                                  ? (isMg
                                      ? 'Lalana fivoahana'
                                      : 'Itinéraire de sortie')
                                  : (isMg
                                      ? 'Fampahafantarana'
                                      : 'Message aux secours'),
                              style:
                                  AppTypography.titleLg(AppColors.emergencyRed),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.lightSurfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _fireMode
                                      ? (isMg
                                          ? '1. Tohatra ankavia → 2. Vavahady A'
                                          : '1. Escalier gauche → 2. Sortie A')
                                      : (isMg
                                          ? 'Marenina aho • Miresaha amin’ny soratra azafady'
                                          : 'Je suis sourd(e) • Écrivez svp'),
                                  style: AppTypography.bodyMd(
                                      AppColors.lightOnSurface),
                                ),
                              ),
                              Icon(
                                _fireMode ? Icons.turn_left : Icons.edit_note,
                                size: 30,
                                color: AppColors.lightPrimary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: FilledButton.icon(
                  onPressed: () => state.navigate(AppScreen.accueil),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.emergencyRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.check_circle, size: 28),
                  label: Text(
                    isMg ? "Azoko tsara (J'ai compris)" : "J'ai compris",
                    style: AppTypography.titleLg(AppColors.emergencyRed),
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
