import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class SignAvatarScreen extends StatefulWidget {
  final List<SignEntry> signs;

  const SignAvatarScreen({super.key, required this.signs});

  static bool supportsSign(SignEntry sign) => sign.avatarFile != null;

  @override
  State<SignAvatarScreen> createState() => _SignAvatarScreenState();
}

class _SignAvatarScreenState extends State<SignAvatarScreen> {
  WebViewController? _controller;
  String? _error;
  bool _isLoading = true;
  bool _hasLoadedSigns = false;

  @override
  void initState() {
    super.initState();
    _createWebView();
  }

  Future<void> _createWebView() async {
    try {
      final controller = WebViewController();
      final signs = widget.signs.where(SignAvatarScreen.supportsSign).toList();
      if (signs.isEmpty) {
        _setError('Aucun fichier .sgn disponible pour ce signe.');
        return;
      }
      if (kIsWeb) {
        final uri = Uri.base
            .resolve('assets/signmada_avatar_kit/avatar.html')
            .replace(
          queryParameters: {
            'signs': jsonEncode(
              signs
                  .map((sign) => {
                        'word': sign.titleMg,
                        'file': sign.avatarFile,
                      })
                  .toList(),
            ),
          },
        );
        await controller.loadRequest(uri);
        if (!mounted) return;
        setState(() {
          _controller = controller;
          _isLoading = false;
        });
        return;
      }

      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.addJavaScriptChannel(
        'SignMadaBridge',
        onMessageReceived: _handleAvatarMessage,
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _loadSigns(controller),
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) {
              _setError(error.description);
            }
          },
        ),
      );
      if (!mounted) return;
      setState(() => _controller = controller);
      await controller.loadFlutterAsset('signmada_avatar_kit/avatar.html');
    } catch (error) {
      _setError(error.toString());
    }
  }

  Future<void> _loadSigns(WebViewController controller) async {
    if (_hasLoadedSigns) return;
    _hasLoadedSigns = true;
    try {
      final encodedSigns = <String>[];
      for (final sign in widget.signs.where(SignAvatarScreen.supportsSign)) {
        final bytes = await rootBundle.load(
          'signmada_avatar_kit/signs/${sign.avatarFile}',
        );
        encodedSigns.add(
          jsonEncode(base64Encode(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          )),
        );
      }

      final loadCalls = encodedSigns
          .map((encoded) => 'await SignMada.addB64($encoded);')
          .join();
      final words = widget.signs
          .where(SignAvatarScreen.supportsSign)
          .map((sign) => sign.titleMg)
          .toList();
      await controller.runJavaScript('''
        (async () => {
          try {
            $loadCalls
            SignMada.play(${jsonEncode(words)});
            SignMadaBridge.postMessage('ready');
          } catch (error) {
            SignMadaBridge.postMessage('error:' + String(error));
          }
        })();
      ''');
    } catch (error) {
      _setError(error.toString());
    }
  }

  void _handleAvatarMessage(JavaScriptMessage message) {
    if (!mounted) return;
    if (message.message == 'ready') {
      setState(() => _isLoading = false);
    } else if (message.message.startsWith('error:')) {
      _setError(message.message.substring('error:'.length));
    }
  }

  void _setError(String error) {
    if (!mounted) return;
    setState(() {
      _error = error;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMg = AppStateScope.of(context).isMg;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avatar 3D'),
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  isMg
                      ? 'Tsy afaka nampiditra ny avatar: $_error'
                      : 'Impossible de charger l’avatar : $_error',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Stack(
              children: [
                if (_controller case final controller?)
                  WebViewWidget(controller: controller),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
    );
  }
}
