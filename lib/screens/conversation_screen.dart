import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [
    const ChatMessage(
      id: 'm1',
      isMe: false,
      mode: ChatMessageMode.voice,
      textMg: 'Salama Hery, afaka jerena miaraka ve ny antontan-taratasy ?',
      textFr: 'Bonjour Hery, on peut regarder le dossier ensemble ?',
      time: '09:35',
    ),
    const ChatMessage(
      id: 'm2',
      isMe: true,
      mode: ChatMessageMode.sign,
      textMg: 'Eny, vonona aho izao. Andao atao.',
      textFr: 'Oui, je suis prêt maintenant. Allons-y.',
      time: '09:36',
    ),
    const ChatMessage(
      id: 'm3',
      isMe: true,
      mode: ChatMessageMode.text,
      textMg: "Ao amin'ny efitrano B isika no mihaona.",
      textFr: 'On se retrouve en salle B.',
      time: '09:37',
    ),
  ];

  void _send(String mg, String fr, {bool custom = false}) {
    final state = AppStateScope.of(context);
    state.triggerHaptic();
    setState(() {
      _messages.add(
        ChatMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          isMe: true,
          mode: ChatMessageMode.text,
          textMg: mg,
          textFr: fr,
          customText: custom ? mg : null,
          time: 'Izao',
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMg = state.isMg;

    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceContainerLow
                    : AppColors.lightSurfaceContainerLowest,
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? AppColors.darkOutlineVariant
                        : AppColors.lightOutlineVariant,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMg ? 'Resaka mifangaro' : 'Conversation mixte',
                        style: AppTypography.labelSm(
                          isDark
                              ? AppColors.darkSecondary
                              : AppColors.lightSecondary,
                        ),
                      ),
                      Text(
                        isMg ? 'Rindra (Mpiara-miasa)' : 'Rindra (Collègue)',
                        style: AppTypography.titleLg(
                          isDark
                              ? AppColors.darkOnSurface
                              : AppColors.lightOnSurface,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: state.toggleLang,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.translate, size: 18),
                        label: Text(state.lang.name.toUpperCase()),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () => state.navigate(AppScreen.urgence),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          backgroundColor: isDark
                              ? AppColors.darkError
                              : AppColors.lightError,
                          foregroundColor: isDark
                              ? AppColors.darkOnError
                              : AppColors.lightOnError,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.warning, size: 18),
                        label: Text(isMg ? 'VONJY' : 'URGENCE'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Message Feed
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final msg = _messages[idx];
                  final Color bg;
                  final Color fg;
                  if (msg.mode == ChatMessageMode.voice) {
                    bg = isDark
                        ? AppColors.darkSurfaceContainerLow
                        : AppColors.lightSurfaceContainerLowest;
                    fg = isDark
                        ? AppColors.darkOnSurface
                        : AppColors.lightOnSurface;
                  } else if (msg.mode == ChatMessageMode.sign) {
                    bg = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
                    fg = isDark
                        ? AppColors.darkOnPrimary
                        : AppColors.lightOnPrimary;
                  } else {
                    bg = isDark
                        ? AppColors.darkSecondaryContainer
                        : AppColors.lightSecondaryContainer;
                    fg = isDark
                        ? AppColors.darkOnSecondaryContainer
                        : AppColors.lightOnSecondaryContainer;
                  }

                  return Align(
                    alignment: msg.isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.82,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  msg.mode == ChatMessageMode.voice
                                      ? Icons.record_voice_over
                                      : msg.mode == ChatMessageMode.sign
                                          ? Icons.sign_language
                                          : Icons.keyboard,
                                  size: 16,
                                  color: fg,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${msg.mode.name} • ${msg.time}',
                                  style: AppTypography.labelSm(fg),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              msg.customText ??
                                  (isMg ? msg.textMg : msg.textFr),
                              style: AppTypography.bodyLg(fg),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Quick Phrases & Input
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              color: isDark
                  ? AppColors.darkSurfaceContainer
                  : AppColors.lightSurfaceContainerLow,
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _send(
                            'Azonao averina ve ?',
                            'Pouvez-vous répéter ?',
                          ),
                          icon: const Icon(Icons.replay),
                          label: Text(
                            isMg
                                ? 'Azonao averina ve ?'
                                : 'Pouvez-vous répéter ?',
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _send(
                            'Mila fanampiana aho',
                            "J'ai besoin d'aide",
                          ),
                          icon: const Icon(Icons.support_agent),
                          label: Text(
                            isMg ? 'Mila fanampiana aho' : "J'ai besoin d'aide",
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => state.navigate(AppScreen.signesTexte),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(56, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.sign_language),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            hintText: isMg
                                ? 'Hanoratra hafatra...'
                                : 'Écrire un message...',
                            filled: true,
                            fillColor: isDark
                                ? AppColors.darkSurfaceContainerHigh
                                : AppColors.lightSurfaceContainerLowest,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          final txt = _controller.text.trim();
                          if (txt.isNotEmpty) {
                            _send(txt, txt, custom: true);
                            _controller.clear();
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
