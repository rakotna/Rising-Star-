import 'package:material_ui/material_ui.dart';
import '../data/dictionary_data.dart';
import '../data/sign_repository.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/asset_image_fallback.dart';
import 'sign_detail_screen.dart';

class DictionnaireScreen extends StatefulWidget {
  const DictionnaireScreen({super.key});

  @override
  State<DictionnaireScreen> createState() => _DictionnaireScreenState();
}

class _DictionnaireScreenState extends State<DictionnaireScreen> {
  String _query = '';
  SignCategory? _selectedCategory = SignCategory.salutations;
  String _featuredId = 'salama';
  bool _slowSpeed = true;
  bool _looping = true;
  final _repository = SignRepository.instance;

  void _openDetail(SignEntry sign) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SignDetailScreen(signId: sign.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    final featured = kSignDictionary.firstWhere(
      (s) => s.id == _featuredId,
      orElse: () => kSignDictionary.first,
    );
    final filtered = _repository.all.where((item) {
      final matchesCat = _selectedCategory == null || _query.trim().isNotEmpty
          ? true
          : item.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.titleMg.toLowerCase().contains(q) ||
          item.titleFr.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Malagasy & Français',
                        style: AppTypography.labelSm(
                          isDark
                              ? AppColors.darkSecondary
                              : AppColors.lightSecondary,
                        ),
                      ),
                      Text(
                        isMg ? "Rakibolan'ny tanana" : 'Dictionnaire de signes',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineMd(
                          isDark
                              ? AppColors.darkOnSurface
                              : AppColors.lightOnSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: state.toggleLang,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.translate, size: 18),
                  label: Text(state.lang.name.toUpperCase()),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: isMg
                    ? 'Hitady teny (ex. Salama, Vonjy)...'
                    : 'Rechercher un signe (ex. Salama, Aide)...',
                filled: true,
                fillColor: isDark
                    ? AppColors.darkSurfaceContainerLow
                    : AppColors.lightSurfaceContainerLowest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _CatChip(
                    label: isMg ? 'Fiarahabana' : 'Salutations',
                    icon: Icons.waving_hand,
                    selected: _selectedCategory == SignCategory.salutations,
                    onTap: () => setState(
                        () => _selectedCategory = SignCategory.salutations),
                  ),
                  _CatChip(
                    label: isMg ? 'Vonjy' : 'Urgence',
                    icon: Icons.warning,
                    selected: _selectedCategory == SignCategory.urgence,
                    onTap: () => setState(
                        () => _selectedCategory = SignCategory.urgence),
                  ),
                  _CatChip(
                    label: isMg ? 'Asa' : 'Travail',
                    selected: _selectedCategory == SignCategory.travail,
                    onTap: () => setState(
                        () => _selectedCategory = SignCategory.travail),
                  ),
                  _CatChip(
                    label: isMg ? 'Fahasalamana' : 'Santé',
                    selected: _selectedCategory == SignCategory.sante,
                    onTap: () =>
                        setState(() => _selectedCategory = SignCategory.sante),
                  ),
                  _CatChip(
                    label: isMg ? 'Isa' : 'Chiffres',
                    selected: _selectedCategory == SignCategory.chiffres,
                    onTap: () => setState(
                        () => _selectedCategory = SignCategory.chiffres),
                  ),
                  _CatChip(
                    label: isMg ? 'Natiora' : 'Nature',
                    icon: Icons.landscape_outlined,
                    selected: _selectedCategory == SignCategory.nature,
                    onTap: () =>
                        setState(() => _selectedCategory = SignCategory.nature),
                  ),
                  _CatChip(
                    label: isMg ? 'Rehetra' : 'Tous',
                    selected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Featured Card
            Container(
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
                  Stack(
                    children: [
                      AssetImageFallback(
                        imageKey: featured.imageKey,
                        alt: isMg ? featured.titleMg : featured.titleFr,
                        width: double.infinity,
                        height: 176,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: FilledButton.icon(
                          onPressed: () => setState(() => _looping = !_looping),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            shape: const StadiumBorder(),
                          ),
                          icon: Icon(_looping ? Icons.repeat : Icons.pause,
                              size: 16),
                          label: Text(
                            _looping
                                ? (isMg ? 'Miverina foana' : 'Boucle')
                                : (isMg ? 'Najanona' : 'Pause'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isMg ? featured.titleMg : featured.titleFr,
                              style: AppTypography.titleLg(
                                isDark
                                    ? AppColors.darkOnSurface
                                    : AppColors.lightOnSurface,
                              ),
                            ),
                            Text(
                              isMg ? featured.descMg : featured.descFr,
                              style: AppTypography.labelSm(
                                isDark
                                    ? AppColors.darkOnSurfaceVariant
                                    : AppColors.lightOnSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListenableBuilder(
                        listenable: _repository,
                        builder: (context, _) => IconButton.filledTonal(
                          onPressed: () {
                            _repository.toggleFavorite(featured.id);
                          },
                          icon: Icon(
                            _repository.isFavorite(featured.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.lightPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isMg ? featured.tipsMg : featured.tipsFr,
                    style: AppTypography.labelSm(
                      isDark
                          ? AppColors.darkOnSurfaceVariant
                          : AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => setState(() => _slowSpeed = true),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            backgroundColor: _slowSpeed
                                ? (isDark
                                    ? AppColors.darkSecondaryContainer
                                    : AppColors.lightSecondaryContainer)
                                : null,
                          ),
                          child: const Text('0,5x (Miadana)'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => setState(() => _slowSpeed = false),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            backgroundColor: !_slowSpeed
                                ? (isDark
                                    ? AppColors.darkSecondaryContainer
                                    : AppColors.lightSecondaryContainer)
                                : null,
                          ),
                          child: const Text('1x (Ara-dalàna)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openDetail(featured),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: Text(isMg
                          ? 'Jereo ny antsipiriany'
                          : 'Voir le détail du signe'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // List Cards
            ...filtered.map((sign) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: isDark
                      ? AppColors.darkSurfaceContainerLow
                      : AppColors.lightSurfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    onTap: () {
                      state.triggerHaptic();
                      setState(() => _featuredId = sign.id);
                    },
                    leading: AssetImageFallback(
                      imageKey: sign.imageKey,
                      alt: isMg ? sign.titleMg : sign.titleFr,
                      width: 64,
                      height: 64,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      isMg ? sign.titleMg : sign.titleFr,
                      style: AppTypography.bodyMd(
                        isDark
                            ? AppColors.darkOnSurface
                            : AppColors.lightOnSurface,
                      ),
                    ),
                    subtitle: Text(
                      '${sign.category.name} • ${sign.duration}',
                      style: AppTypography.labelSm(
                        sign.category == SignCategory.urgence
                            ? (isDark
                                ? AppColors.darkError
                                : AppColors.lightError)
                            : (isDark
                                ? AppColors.darkOnSurfaceVariant
                                : AppColors.lightOnSurfaceVariant),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: isMg ? 'Hijery ny famantarana' : 'Voir le signe',
                      onPressed: () => _openDetail(sign),
                      icon: Icon(
                        Icons.play_circle,
                        size: 28,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.lightPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _CatChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CatChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onTap(),
        avatar: icon != null ? Icon(icon, size: 18) : null,
        label: Text(label),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        shape: const StadiumBorder(),
      ),
    );
  }
}
