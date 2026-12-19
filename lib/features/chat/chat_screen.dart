import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/link_launcher.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../services/chat_service.dart';
import '../../state/app_state.dart';
import '../profile/points_screen.dart';

/// Discussion avec l'assistant de Khotwa.
///
/// L'historique vient de la table chat_messages ; chaque réponse est
/// fabriquée par la fonction serveur khotwa-chat à partir de nos données.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatService? _service = context.read<AppState>().chat;
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final service = _service;
    if (service == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final old = await service.history();
      if (mounted) setState(() => _messages.addAll(old));
    } catch (_) {
      // Pas d'historique : on commence une nouvelle conversation.
    } finally {
      if (mounted) setState(() => _loading = false);
      _scrollToEnd();
    }
  }

  Future<void> _send(String text) async {
    final message = text.trim();
    if (message.isEmpty || _sending || _service == null) return;
    _input.clear();
    setState(() {
      _messages.add(ChatMessage(fromUser: true, text: message));
      _sending = true;
    });
    _scrollToEnd();
    try {
      final answer = await _service.send(message, context.lang);
      if (mounted) setState(() => _messages.add(answer));
      if (mounted) celebrateRewards(context); // +10 points à la première question
    } catch (_) {
      if (mounted) setState(() => _messages.add(ChatMessage(fromUser: false, text: context.tr('chat.error'))));
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollToEnd();
    }
  }

  Future<void> _clear() async {
    final ok = await showConfirmSheet(
      context,
      title: context.tr('chat.clearTitle'),
      message: context.tr('chat.clearText'),
      confirmLabel: context.tr('chat.clear'),
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || _service == null) return;
    await _service.clear();
    if (mounted) setState(_messages.clear);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final starters = [
      context.tr('chat.starter.docs'),
      context.tr('chat.starter.news'),
      context.tr('chat.starter.score'),
      context.tr('chat.starter.sites'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('chat.title')),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: context.tr('chat.clear'),
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: _service == null
            ? EmptyState(icon: Icons.cloud_off_rounded, text: context.tr('chat.onlineOnly'))
            : Column(
                children: [
                  Expanded(
                    child: _loading
                        ? const Loading()
                        : ListView(
                            controller: _scroll,
                            padding: const EdgeInsets.all(16),
                            children: [
                              _Bubble(message: ChatMessage(fromUser: false, text: context.tr('chat.welcome'))),
                              for (final m in _messages) _Bubble(message: m),
                              if (_sending)
                                const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: SizedBox(
                                        width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
                                  ),
                                ),
                            ],
                          ),
                  ),
                  // Questions rapides : celles du dernier message, sinon les questions de départ.
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final c in (_messages.isNotEmpty && _messages.last.chips.isNotEmpty
                            ? _messages.last.chips
                            : starters))
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ActionChip(label: Text(c), onPressed: _sending ? null : () => _send(c)),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _send,
                            decoration: InputDecoration(hintText: context.tr('chat.hint')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: context.tr('chat.send'),
                          onPressed: _sending ? null : () => _send(_input.text),
                          icon: const Icon(Icons.send_rounded),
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

/// Une bulle de message : à droite pour l'étudiant, à gauche pour l'assistant,
/// avec les liens officiels en boutons.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromUser;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: mine ? AppColors.navy : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: mine ? null : Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message.text, style: TextStyle(color: mine ? Colors.white : AppColors.navy, height: 1.4)),
              for (final l in message.links)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: OutlinedButton.icon(
                    onPressed: () => openExternalLink(context, l.url),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(l.title, overflow: TextOverflow.ellipsis),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
