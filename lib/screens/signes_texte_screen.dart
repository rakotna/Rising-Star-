import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sign_repository.dart';
import '../data/sign_video_features.dart';
import '../data/sign_video_recognizer.dart';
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
  final SignVideoRecognizer _recognizer = SignVideoRecognizer();
  bool _isStarting = false;
  bool _reading = false;
  String? _customOutput;

  @override
  void initState() {
    super.initState();
    _recognizer.addListener(_recognizerChanged);
  }

  @override
  void dispose() {
    _recognizer.removeListener(_recognizerChanged);
    unawaited(_closeRecognizer());
    super.dispose();
  }

  Future<void> _closeRecognizer() async {
    try {
      await _recognizer.close();
    } catch (error) {
      debugPrint('Could not close the sign recognizer: $error');
    } finally {
      _recognizer.dispose();
    }
  }

  void _recognizerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _startCamera() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _recognizer.errorMessage = AppStateScope.of(context).isMg
          ? 'Azo ampiasaina amin’ny Android ihany ny fandikana video.'
          : 'La reconnaissance vidéo est disponible sur Android uniquement.';
      setState(() {});
      return;
    }
    setState(() {
      _isStarting = true;
      _customOutput = null;
    });
    try {
      await _recognizer.initialize();
    } catch (error) {
      _recognizer.errorMessage = error.toString();
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  String _localizedLabel(String label, bool isMg) {
    final normalized = _normalize(label);
    for (final sign in SignRepository.instance.all) {
      if (_normalize(sign.titleMg) == normalized ||
          _normalize(sign.titleFr) == normalized ||
          _normalize(sign.id) == normalized) {
        return isMg ? sign.titleMg : sign.titleFr;
      }
    }
    return label.replaceAll('_', ' ');
  }

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll('_', ' ')
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;
    final recognizedText = _recognizer.recognizedWords
        .map((word) => _localizedLabel(word, isMg))
        .join(' ');
    final outputText = _customOutput ??
        (recognizedText.isEmpty
            ? (isMg ? 'Miandry fihetsika...' : 'En attente de signes...')
            : '« $recognizedText »');
    final camera = _recognizer.cameraController;
    final cameraReady = _recognizer.isCameraReady;
    final isRecording = _recognizer.isRecording;
    final isProcessing = _recognizer.isProcessing;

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
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (cameraReady && camera != null)
                              CameraPreview(camera)
                            else
                              AssetImageFallback(
                                imageKey: ImageAssetKey.signCameraPerson,
                                alt: isMg
                                    ? "Olona manao tenin'ny tanana"
                                    : 'Personne en langue des signes',
                              ),
                            Positioned(
                              top: 12,
                              left: 12,
                              right: 12,
                              child: _StatusChip(
                                icon: isRecording
                                    ? Icons.fiber_manual_record
                                    : isProcessing
                                        ? Icons.auto_awesome
                                        : cameraReady
                                            ? Icons.videocam
                                            : Icons.videocam_off,
                                label: isRecording
                                    ? '${isMg ? 'Rakitra' : 'Capture'} ${_recognizer.capturedFrameCount}/${SignVideoFeatures.keypointFrameCount}'
                                    : isProcessing
                                        ? (isMg
                                            ? 'Famakafakana...'
                                            : 'Analyse en cours...')
                                        : cameraReady
                                            ? (isMg
                                                ? 'Vonona ny fakantsary'
                                                : 'Caméra prête')
                                            : (isMg
                                                ? 'Tsy mandeha ny fakantsary'
                                                : 'Caméra inactive'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _isStarting || isProcessing
                            ? null
                            : isRecording
                                ? _recognizer.cancelRecording
                                : cameraReady
                                    ? () {
                                        _customOutput = null;
                                        _recognizer.startRecording();
                                      }
                                    : _startCamera,
                        icon: _isStarting || isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                isRecording
                                    ? Icons.stop_circle_outlined
                                    : cameraReady
                                        ? Icons.fiber_manual_record
                                        : Icons.camera_alt,
                              ),
                        label: Text(
                          _isStarting
                              ? (isMg ? 'Miandry...' : 'Démarrage...')
                              : isProcessing
                                  ? (isMg ? 'Famakafakana...' : 'Analyse...')
                                  : isRecording
                                      ? (isMg
                                          ? 'Foano ny fakana'
                                          : 'Annuler la capture')
                                      : cameraReady
                                          ? (isMg
                                              ? 'Raketo ny famantarana'
                                              : 'Enregistrer un signe')
                                          : (isMg
                                              ? 'Alefaso ny fakantsary'
                                              : 'Démarrer la caméra'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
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
                          Text(
                            isMg
                                ? 'Fandikana andrana'
                                : 'Traduction expérimentale',
                            style: AppTypography.labelSm(
                              isDark
                                  ? AppColors.darkOnSurfaceVariant
                                  : AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            outputText,
                            key: const ValueKey('sign-recognition-output'),
                            style: AppTypography.captionMd(
                              isDark
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                            ),
                          ),
                          if (_recognizer.lastMatch case final match?) ...[
                            const SizedBox(height: 8),
                            Text(
                              '${isMg ? 'Fitoviana' : 'Similarité'} : ${match.similarity.toStringAsFixed(3)}',
                              style: AppTypography.labelSm(
                                isDark
                                    ? AppColors.darkOnSurfaceVariant
                                    : AppColors.lightOnSurfaceVariant,
                              ),
                            ),
                          ],
                          if (_recognizer.errorMessage case final message?) ...[
                            const SizedBox(height: 10),
                            Text(
                              message,
                              style: AppTypography.labelSm(
                                isDark
                                    ? AppColors.darkError
                                    : AppColors.lightError,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton.icon(
                              onPressed: () {
                                state.triggerHaptic();
                                setState(() => _reading = true);
                              },
                              icon: const Icon(Icons.volume_up),
                              label: Text(
                                isMg
                                    ? 'Vakiana mafy (Voix)'
                                    : 'Lire à voix haute',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 50,
                                  child: FilledButton.tonalIcon(
                                    onPressed: () async {
                                      final controller = TextEditingController(
                                        text: outputText.replaceAll(
                                          RegExp(r'^[«]\s*|\s*[»]$'),
                                          '',
                                        ),
                                      );
                                      final result = await showDialog<String>(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: Text(
                                            isMg
                                                ? 'Ahitsy ny soratra'
                                                : 'Corriger le texte',
                                          ),
                                          content: TextField(
                                            controller: controller,
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(dialogContext),
                                              child: Text(
                                                isMg ? 'Aoka ihany' : 'Annuler',
                                              ),
                                            ),
                                            FilledButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                controller.text,
                                              ),
                                              child: Text(
                                                isMg ? 'Tehirizo' : 'Valider',
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                      controller.dispose();
                                      if (result != null &&
                                          result.trim().isNotEmpty &&
                                          mounted) {
                                        setState(() {
                                          _customOutput =
                                              '« ${result.trim()} »';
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
                                  height: 50,
                                  child: FilledButton.tonalIcon(
                                    onPressed: isProcessing
                                        ? null
                                        : () {
                                            if (isRecording) {
                                              _recognizer.cancelRecording();
                                            }
                                            state.triggerHaptic();
                                            setState(() {
                                              _customOutput = null;
                                              _reading = false;
                                            });
                                            _recognizer.clearResults();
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
                            Text(
                              isMg
                                  ? 'Famantarana voavaky mafy.'
                                  : 'Lecture vocale demandée.',
                              style: AppTypography.labelSm(
                                isDark
                                    ? AppColors.darkSuccess
                                    : AppColors.lightSuccess,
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

  const _StatusChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.lightSurfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.brandTeal),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelSm(AppColors.lightOnSurface),
            ),
          ],
        ),
      ),
    );
  }
}
