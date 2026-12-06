import 'package:material_ui/material_ui.dart';
import '../data/sign_repository.dart';
import '../data/voice_to_sign_backend.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_canvas.dart';
import '../widgets/asset_image_fallback.dart';
import '../widgets/glass.dart';
import '../widgets/gradient_button.dart';
import 'sign_detail_screen.dart';
import 'sign_avatar_screen.dart';

class VoiceToSignScreen extends StatefulWidget {
  final String? initialTranscript;
  final String? inputError;
  final VoiceToSignBackend? backend;

  const VoiceToSignScreen({
    super.key,
    this.initialTranscript,
    this.inputError,
    this.backend,
  });

  @override
  State<VoiceToSignScreen> createState() => _VoiceToSignScreenState();
}

class _VoiceToSignScreenState extends State<VoiceToSignScreen> {
  late final TextEditingController _controller;
  late final VoiceToSignBackend _backend;
  List<SignEntry> _results = const [];
  String? _message;
  bool _isLoading = false;
  bool _hasTranslated = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTranscript ?? '');
    _backend =
        widget.backend ?? DictionaryVoiceToSignBackend(SignRepository.instance);
    _message = widget.inputError;

    if (_controller.text.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _translate());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    final transcript = _controller.text.trim();
    if (_isLoading) return;

    if (transcript.isEmpty) {
      final isMg = AppStateScope.of(context).isMg;
      setState(() {
        _results = const [];
        _hasTranslated = false;
        _message = isMg
            ? 'Ampidiro aloha ny lahatsoratra azo.'
            : 'Saisissez une transcription avant de lancer la traduction.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _results = const [];
      _message = null;
      _hasTranslated = true;
    });

    try {
      final result = await _backend.translate(
        transcript,
        AppStateScope.of(context).lang,
      );
      if (!mounted) return;
      setState(() => _results = result);
    } on VoiceToSignFailure catch (error) {
      if (!mounted) return;
      setState(() => _message = error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isMg = state.isMg;
    final avatarSigns = _results
        .where((sign) => SignAvatarScreen.supportsSign(sign.id))
        .toList();

    return AppCanvas(
      glows: const [
        Glow(0.86, 0.12, Color(0x4DFF3D8B), 0.4),
        Glow(0.18, 0.58, Color(0x2E19D3F5), 0.45),
      ],
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: isMg ? 'Hiverina' : 'Retour',
                  child: Glass(
                    width: 48,
                    height: 48,
                    onTap: () => state.navigate(AppScreen.accueil),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMg ? 'Antso feo' : 'Appel vocal',
                        style: AppTypography.labelMd(
                          AppColors.onSurfaceSecondary,
                        ),
                      ),
                      Text(
                        isMg ? 'Feo → Famantarana' : 'Voix → Signes',
                        style: AppTypography.titleLg(AppColors.onSurface),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.sign_language,
                  size: 26,
                  color: AppColors.brandCyan,
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              isMg
                  ? 'Lahatsoratra na transcription feo'
                  : 'Texte ou transcription vocale',
              style: AppTypography.titleLg(AppColors.onSurface),
            ),
            const SizedBox(height: 10),
            Glass(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                minLines: 4,
                maxLines: 7,
                textCapitalization: TextCapitalization.sentences,
                style: AppTypography.bodyMd(AppColors.onSurface),
                cursorColor: AppColors.brandCyan,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: isMg
                      ? 'Hiseho eto ny lahatsoratra avy amin’ny antso...'
                      : 'La transcription de l’appel apparaîtra ici…',
                  hintStyle: AppTypography.bodyMd(
                    AppColors.onSurfaceSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            GradientButton(
              onTap: _translate,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    else
                      const Icon(
                        Icons.sign_language,
                        color: AppColors.onPrimary,
                      ),
                    const SizedBox(width: 10),
                    Text(
                      isMg ? 'Adika ho famantarana' : 'Traduire en signes',
                      style: AppTypography.titleMd(AppColors.onPrimary),
                    ),
                  ],
                ),
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 16),
              _MessageCard(message: _message!, isError: true),
            ],
            if (_hasTranslated && _results.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                isMg ? 'Famantarana mifanaraka' : 'Signes correspondants',
                style: AppTypography.titleLg(AppColors.onSurface),
              ),
              const SizedBox(height: 12),
              for (final sign in _results)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SignResultCard(
                    sign: sign,
                    isMg: isMg,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SignDetailScreen(signId: sign.id),
                      ),
                    ),
                  ),
                ),
            ],
            if (_hasTranslated && avatarSigns.isNotEmpty) ...[
              const SizedBox(height: 8),
              GradientButton(
                key: const ValueKey('play-sign-avatar'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SignAvatarScreen(
                      signIds: avatarSigns.map((sign) => sign.id).toList(),
                    ),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.view_in_ar,
                        color: AppColors.onPrimary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isMg ? 'Alefaso amin’ny avatar' : 'Jouer sur l’avatar',
                        style: AppTypography.titleMd(AppColors.onPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_hasTranslated && _results.isEmpty && _message == null) ...[
              const SizedBox(height: 16),
              _MessageCard(
                isError: false,
                message: isMg
                    ? 'Tsy misy famantarana mifanaraka amin’io fehezanteny io ao amin’ny rakibolana. Hampidirina eto ny maodely IA rehefa vonona.'
                    : 'Aucun signe exact trouvé dans le dictionnaire. Le modèle IA pourra traduire les phrases non couvertes lorsqu’il sera intégré.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SignResultCard extends StatelessWidget {
  final SignEntry sign;
  final bool isMg;
  final VoidCallback onTap;

  const _SignResultCard({
    required this.sign,
    required this.isMg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 24,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 76,
              height: 76,
              child: AssetImageFallback(
                imageKey: sign.imageKey,
                alt: sign.displayTitle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sign.displayTitle,
                  style: AppTypography.titleMd(AppColors.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  isMg ? sign.descMg : sign.descFr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd(
                    AppColors.onSurfaceSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.onSurfaceSecondary,
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final String message;
  final bool isError;

  const _MessageCard({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 20,
      padding: const EdgeInsets.all(16),
      fill: isError
          ? AppColors.brandPink.withValues(alpha: 0.16)
          : AppColors.glassFill,
      border: isError
          ? AppColors.brandPink.withValues(alpha: 0.3)
          : AppColors.glassBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: isError ? AppColors.brandPink : AppColors.brandCyan,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodyMd(AppColors.onSurfaceSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
