import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../onboarding/data/onboarding_repository.dart';
import '../data/ai_coach_repository.dart';
import '../data/ai_context.dart';
import '../data/chat_models.dart';
import '../data/chat_store.dart';
import '../data/prompt_builder.dart';

const studyPlanSuggestion = 'Haftalık çalışma planı yap';
const continueLabel = 'Devamını iste';

const coachSuggestions = [
  'Sıradaki konumu basitçe anlat',
  'Bana bir pratik görev ver',
  'Beni 3 soruyla test et',
  'Seviyeme uygun proje öner',
  studyPlanSuggestion,
  'Mülakata hazırlan',
];

/// Hatanın ekranda nasıl gösterileceği.
(CoachErrorKind, String) describeFailure(Object error) {
  if (error is ApiException) {
    return (
      isNotConfigured(error)
          ? CoachErrorKind.notConfigured
          : CoachErrorKind.failed,
      error.message,
    );
  }
  return (CoachErrorKind.failed, 'Yanıt alınamadı.');
}

enum CoachErrorKind {
  /// Sunucuda AI anahtarı/modeli tanımlı değil.
  notConfigured,

  /// Çalışma planı için tercihler eksik.
  missingPreferences,

  /// Zaman aşımı, sağlayıcı hatası vb.
  failed,
}

class CoachError {
  const CoachError(this.conversationId, this.kind, this.message);

  final String conversationId;
  final CoachErrorKind kind;
  final String message;
}

class ChatState {
  const ChatState({
    this.conversations = const [],
    this.currentId,
    this.pendingId,
    this.error,
  });

  /// En son konuşulan başta.
  final List<Conversation> conversations;

  /// `null` ise henüz mesaj yazılmamış yeni sohbet.
  final String? currentId;

  /// Yanıt beklenen sohbet. Aynı anda yalnızca bir istek vardır.
  final String? pendingId;
  final CoachError? error;

  Conversation? get current =>
      conversations.where((c) => c.id == currentId).firstOrNull;

  bool get busy => pendingId != null;
}

class ChatController extends Notifier<ChatState> {
  String? _userId;
  var _sequence = 0;

  @override
  ChatState build() {
    // Kullanıcı değişince onun geçmişi yüklenir.
    _userId = ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
    );
    final userId = _userId;
    if (userId == null) return const ChatState();
    final conversations = _store.load(userId);
    return ChatState(
      conversations: conversations,
      currentId: conversations.firstOrNull?.id,
    );
  }

  ChatStore get _store => ChatStore(ref.read(sharedPreferencesProvider));

  void _set({
    List<Conversation>? conversations,
    required String? currentId,
    required String? pendingId,
    required CoachError? error,
  }) => state = ChatState(
    conversations: conversations ?? state.conversations,
    currentId: currentId,
    pendingId: pendingId,
    error: error,
  );

  void newChat() =>
      _set(currentId: null, pendingId: state.pendingId, error: state.error);

  void open(String id) =>
      _set(currentId: id, pendingId: state.pendingId, error: state.error);

  Future<void> delete(String id) async {
    final userId = _userId;
    if (userId == null) return;
    final rest = [...state.conversations.where((c) => c.id != id)];
    _set(
      conversations: rest,
      currentId: state.currentId == id ? null : state.currentId,
      pendingId: state.pendingId,
      error: state.error?.conversationId == id ? null : state.error,
    );
    await _store.save(userId, rest);
  }

  /// Kullanıcının cihazdaki bütün sohbetlerini siler. Beklenen yanıt da atılır.
  Future<void> clearAll() async {
    final userId = _userId;
    if (userId == null) return;
    _set(
      conversations: const [],
      currentId: null,
      pendingId: null,
      error: null,
    );
    await _store.clear(userId);
  }

  /// Boş mesaj ve yanıt beklerken ikinci istek kabul edilmez.
  bool send(String input) {
    final text = input.trim();
    final userId = _userId;
    if (text.isEmpty || state.busy || userId == null) return false;
    final now = DateTime.now();
    final message = ChatMessage(
      text: clip(text, maxInputLength),
      fromUser: true,
      studyPlan: text == studyPlanSuggestion,
    );
    final existing = state.current;
    final conversation =
        existing?.add(message, now) ??
        Conversation(
          id: '${now.microsecondsSinceEpoch}-${_sequence++}',
          title: clip(text.replaceAll('\n', ' '), 48),
          updatedAt: now,
          messages: [message],
        );
    _store.save(userId, _putFirst(conversation));
    _request(userId, conversation);
    return true;
  }

  /// Yarım görünen son yanıtın devamını ister.
  void continueAnswer() {
    final conversation = state.current;
    final userId = _userId;
    if (state.busy || userId == null || conversation == null) return;
    if (conversation.messages.lastOrNull?.fromUser != false) return;
    final next = conversation.add(
      const ChatMessage(
        text: continueLabel,
        fromUser: true,
        continuation: true,
      ),
      DateTime.now(),
    );
    _store.save(userId, _putFirst(next));
    _request(userId, next);
  }

  /// Başka ekranda alınan yanıtı yeni sohbet olarak açar.
  Future<void> startFrom(String question, List<String> answers) async {
    final userId = _userId;
    if (userId == null) return;
    final now = DateTime.now();
    final list = _putFirst(
      Conversation(
        id: '${now.microsecondsSinceEpoch}-${_sequence++}',
        title: clip(question.replaceAll('\n', ' '), 48),
        updatedAt: now,
        messages: [
          ChatMessage(text: question, fromUser: true),
          for (final answer in answers)
            ChatMessage(text: answer, fromUser: false),
        ],
      ),
    );
    await _store.save(userId, list);
  }

  /// Yanıtsız kalan son soruyu yeniden gönderir.
  void retry() {
    final conversation = state.current;
    final userId = _userId;
    if (state.busy || userId == null || conversation == null) return;
    if (conversation.messages.lastOrNull?.fromUser != true) return;
    _request(userId, conversation);
  }

  List<Conversation> _putFirst(Conversation conversation) {
    final list = [
      conversation,
      ...state.conversations.where((c) => c.id != conversation.id),
    ].take(ChatStore.maxConversations).toList();
    _set(
      conversations: list,
      currentId: conversation.id,
      pendingId: state.pendingId,
      error: state.error,
    );
    return list;
  }

  Future<void> _request(String userId, Conversation conversation) async {
    final id = conversation.id;
    final question = conversation.messages.last;
    final history = conversation.messages.sublist(
      0,
      conversation.messages.length - 1,
    );
    _set(currentId: state.currentId, pendingId: id, error: null);

    // Devam isteğinde yarım kalan yanıt, sorudan hemen önceki mesajdır.
    final unfinished = question.continuation && history.isNotEmpty
        ? history.last.text
        : null;

    String? answer;
    CoachError? error;
    try {
      final context = await ref.read(coachContextLoaderProvider)();
      final repository = ref.read(aiCoachRepositoryProvider);
      if (question.studyPlan) {
        final request = buildStudyPlanRequest(context);
        if (request == null) {
          // Eksik bilgi saklanmasın; tekrar denemede yeniden okunur.
          ref.invalidate(coachContextLoaderProvider);
          error = CoachError(
            id,
            CoachErrorKind.missingPreferences,
            'Çalışma planı için hedefini ve haftalık süreni belirlemelisin.',
          );
        } else {
          answer = await repository.studyPlan(request);
        }
      } else {
        answer = await repository.ask(
          buildCoachRequest(
            question: unfinished == null ? question.text : continueInstruction,
            context: context,
            history: history,
            unfinished: unfinished,
          ),
        );
      }
    } catch (caught) {
      error = _failure(id, caught);
    }

    // İstek sürerken oturum değiştiyse yanıt yazılmaz.
    if (!ref.mounted || _userId != userId) return;
    final target = state.conversations.where((c) => c.id == id).firstOrNull;
    // Sohbet silindiyse yanıt atılır.
    if (target == null) {
      _set(currentId: state.currentId, pendingId: null, error: null);
      return;
    }
    if (answer == null) {
      _set(currentId: state.currentId, pendingId: null, error: error);
      return;
    }
    final updated = target.add(
      ChatMessage(text: answer, fromUser: false),
      DateTime.now(),
    );
    final list = [updated, ...state.conversations.where((c) => c.id != id)];
    _set(
      conversations: list,
      currentId: state.currentId,
      pendingId: null,
      error: null,
    );
    await _store.save(userId, list);
  }

  CoachError _failure(String id, Object error) {
    final (kind, message) = describeFailure(error);
    return CoachError(id, kind, message);
  }
}

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);
