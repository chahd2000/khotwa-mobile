import 'package:supabase_flutter/supabase_flutter.dart';

/// Un lien officiel proposé par le chatbot.
class ChatLink {
  const ChatLink({required this.title, required this.url});

  final String title;
  final String url;

  static List<ChatLink> listFrom(dynamic raw) => [
        for (final l in (raw as List? ?? const []))
          ChatLink(title: '${l['title']}', url: '${l['url']}'),
      ];
}

/// Un message de la conversation (table chat_messages).
class ChatMessage {
  const ChatMessage({
    required this.fromUser,
    required this.text,
    this.links = const [],
    this.chips = const [],
  });

  /// Vrai : écrit par l'étudiant ; faux : réponse du chatbot.
  final bool fromUser;
  final String text;
  final List<ChatLink> links;

  /// Questions proposées sous la réponse.
  final List<String> chips;

  factory ChatMessage.fromRow(Map<String, dynamic> r) => ChatMessage(
        fromUser: r['role'] == 'user',
        text: r['text'] as String,
        links: ChatLink.listFrom(r['links']),
        chips: List<String>.from(r['chips'] as List? ?? const []),
      );
}

/// Chatbot de Khotwa : la réponse est fabriquée par notre fonction serveur
/// khotwa-chat (supabase/functions/khotwa-chat), à partir de nos tables.
class ChatService {
  ChatService(this.client);

  final SupabaseClient client;

  /// Historique de l'étudiant connecté, du plus ancien au plus récent.
  Future<List<ChatMessage>> history() async {
    final rows = await client.from('chat_messages').select().order('created_at').order('id').limit(200);
    return [for (final r in rows) ChatMessage.fromRow(r)];
  }

  /// Envoie une question ; renvoie la réponse du chatbot.
  Future<ChatMessage> send(String message, String lang) async {
    final res = await client.functions.invoke('khotwa-chat', body: {'message': message, 'lang': lang});
    final data = Map<String, dynamic>.from(res.data as Map);
    return ChatMessage(
      fromUser: false,
      text: data['reply_text'] as String,
      links: ChatLink.listFrom(data['links']),
      chips: List<String>.from(data['suggested_chips'] as List? ?? const []),
    );
  }

  /// Efface la conversation de l'étudiant.
  Future<void> clear() async {
    final id = client.auth.currentUser?.id;
    if (id != null) await client.from('chat_messages').delete().eq('user_id', id);
  }
}
