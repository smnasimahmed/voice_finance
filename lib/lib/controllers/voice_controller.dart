import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:uuid/uuid.dart';
import '../models/entry_model.dart';
import 'expense_controller.dart';
import 'borrow_controller.dart';

class VoiceController extends GetxController {
  final _speech = SpeechToText();
  final _uuid = const Uuid();

  bool isListening = false;
  bool speechAvailable = false;
  String liveText = '';
  String detectedLang = '';
  String statusMsg = 'Tap mic to speak';
  String? lastCategory;

  final _borrowKeywords  = ['borrowed', 'borrow', 'loan', 'lend', 'ধার', 'ঋণ'];
  final _expenseKeywords = ['spent', 'spend', 'expense', 'bought', 'paid', 'খরচ', 'কিনলাম', 'দিলাম'];

  @override
  void onInit() {
    super.onInit();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          isListening = false;
          update();
        }
      },
      onError: (error) {
        isListening = false;
        statusMsg = 'Error: ${error.errorMsg}';
        update();
      },
    );
    statusMsg = speechAvailable ? 'Tap mic to speak' : 'Mic not available';
    update();
  }

  void startListening() async {
    if (!speechAvailable || isListening) return;
    liveText = '';
    detectedLang = '';
    lastCategory = null;
    isListening = true;
    statusMsg = 'Listening...';
    update();

    await _speech.listen(
      localeId: 'bn_BD',
      onResult: (result) {
        liveText = result.recognizedWords;
        detectedLang = _detectLanguage(liveText);
        if (result.finalResult && liveText.isNotEmpty) {
          _processAndSave(liveText, detectedLang);
        }
        update();
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
    );
  }

  void stopListening() {
    _speech.stop();
    isListening = false;
    statusMsg = 'Tap mic to speak';
    update();
  }

  String _detectLanguage(String text) {
    return RegExp(r'[\u0980-\u09FF]').hasMatch(text) ? 'Bengali 🇧🇩' : 'English 🇬🇧';
  }

  bool _hasBorrowKeyword(String text)  => _borrowKeywords.any((kw) => text.toLowerCase().contains(kw));
  bool _hasExpenseKeyword(String text) => _expenseKeywords.any((kw) => text.toLowerCase().contains(kw));

  void _processAndSave(String text, String lang) {
    final isBorrow  = _hasBorrowKeyword(text);
    final isExpense = _hasExpenseKeyword(text);

    if (isBorrow && isExpense) {
      final borrowSegment  = _extractSegment(text, _borrowKeywords);
      final expenseSegment = _extractSegment(text, _expenseKeywords);
      Get.find<BorrowController>().addEntry(_buildEntry(borrowSegment, lang, _extractAmountNear(text, _borrowKeywords)));
      Get.find<ExpenseController>().addEntry(_buildEntry(expenseSegment, lang, _extractAmountNear(text, _expenseKeywords)));
      lastCategory = 'both';
      statusMsg = 'Saved in Borrow & Expense ✅';
    } else if (isBorrow) {
      Get.find<BorrowController>().addEntry(_buildEntry(text, lang, _extractAmountNear(text, _borrowKeywords)));
      lastCategory = 'borrow';
      statusMsg = 'Saved as Borrow ✅';
    } else {
      Get.find<ExpenseController>().addEntry(_buildEntry(text, lang, _extractAmountNear(text, _expenseKeywords)));
      lastCategory = 'expense';
      statusMsg = 'Saved as Expense ✅';
    }

    update();
  }

  // Extracts the sentence segment that belongs to a keyword group
  // e.g. "borrowed 60 dollar" from "borrowed 60 dollar and spend 20 dollar"
  String _extractSegment(String text, List<String> keywords) {
    final lower = text.toLowerCase();

    for (final kw in keywords) {
      final idx = lower.indexOf(kw);
      if (idx == -1) continue;

      // Start from the keyword, cut at conjunctions like "and", "and also", ","
      final fromKeyword = text.substring(idx);
      final cutMatch = RegExp(r'\band\b|,').firstMatch(fromKeyword);
      return cutMatch != null
          ? fromKeyword.substring(0, cutMatch.start).trim()
          : fromKeyword.trim();
    }

    return text;
  }

  // Finds the first number that appears AFTER the keyword in the sentence
  double _extractAmountNear(String text, List<String> keywords) {
    final lower = text.toLowerCase();

    for (final kw in keywords) {
      final idx = lower.indexOf(kw);
      if (idx == -1) continue;

      final afterKeyword = text.substring(idx + kw.length);
      final match = RegExp(r'\d+(\.\d+)?').firstMatch(afterKeyword);
      if (match != null) return double.tryParse(match.group(0)!) ?? 0.0;
    }

    // Fallback: just grab the first number in the whole text
    final match = RegExp(r'\d+(\.\d+)?').firstMatch(text);
    return match != null ? double.tryParse(match.group(0)!) ?? 0.0 : 0.0;
  }

  EntryModel _buildEntry(String text, String lang, double amount) {
    return EntryModel(
      id: _uuid.v4(),
      rawText: text,
      language: lang,
      amount: amount,
      note: text,
      createdAt: DateTime.now(),
    );
  }
}