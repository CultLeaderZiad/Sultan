import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cloud/env.dart';
import '../../core/money.dart';
import '../../data/database.dart';
import '../../data/ledger.dart';

/// One conversation. Sends a message and streams the answer in pieces.
abstract interface class AdvisorChat {
  Stream<String> ask(String message);
}

typedef StartChat = AdvisorChat Function({required bool arabic});

/// Replaced in tests.
final startChatProvider = Provider<StartChat>((_) => GeminiChat.new);

/// Talks to Gemini through Firebase AI Logic, which keeps the API key on
/// Google's side and accepts only this app when App Check is enforced.
class GeminiChat implements AdvisorChat {
  GeminiChat({required bool arabic})
    : _chat = FirebaseAI.googleAI()
          .generativeModel(
            model: Env.geminiModel,
            systemInstruction: Content.system(_instructions(arabic)),
          )
          .startChat();

  final ChatSession _chat;

  @override
  Stream<String> ask(String message) => _chat
      .sendMessageStream(Content.text(message))
      .map((r) => r.text ?? '')
      .where((t) => t.isNotEmpty);

  static String _instructions(bool arabic) =>
      '''
You are the advisor inside Sultan, a money app for young Arab Muslims.
Answer in ${arabic ? 'simple Egyptian Arabic' : 'plain English'}, in under 150 words, as plain text without markdown.
Give practical steps. Use the user's own totals when they are supplied, and never invent figures, prices or returns.
Do not suggest anything built on interest, gambling or haram trade. When scholars differ, say so briefly.
You are not a mufti or a licensed adviser: for a personal ruling, zakat dispute or large investment, tell the user to ask one.
Politely decline questions that are not about money, work or halal earning.''';
}

/// The month in numbers, without notes, dates, names or single entries.
String monthSummary(Ledger ledger, DateTime month, Currency currency) {
  String n(Money m) => m.toDouble().toStringAsFixed(0);
  final categories = ledger
      .spendingByCategory(month)
      .entries
      .map((e) => '${e.key.name} ${n(e.value)}')
      .join(', ');
  return '[This month so far, in ${currency.code}: '
      'income ${n(ledger.totalFor(EntryKind.income, month))}, '
      'set aside ${n(ledger.totalFor(EntryKind.setAside, month))}, '
      'spending ${n(ledger.totalFor(EntryKind.expense, month))}'
      '${categories.isEmpty ? '' : ' ($categories)'}]';
}
