import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:uuid/uuid.dart';
import '../models/entry_model.dart';

class BorrowController extends GetxController {
  final _box = GetStorage();
  final _speech = SpeechToText();
  final _uuid = const Uuid();

  static const _storageKey = 'borrows';

  List<EntryModel> entries = [];
  bool isListening = false;
  bool speechAvailable = false;
  String liveText = '';
  String detectedLang = '';
  String statusMsg = 'Tap mic to speak';

  @override
  void onInit() {
    super.onInit();
    _loadEntries();
    _initSpeech();
  }

  void _loadEntries() {
    final raw = _box.read<String>(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      entries = EntryModel.listFromJson(raw);
    }
    update();
  }

  void _saveEntries() {
    _box.write(_storageKey, EntryModel.listToJson(entries));
  }

  Future<void> _initSpeech() async {
    speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          isListening = false;
          statusMsg = 'Processing...';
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
    isListening = true;
    statusMsg = 'Listening...';
    update();

    await _speech.listen(
      onResult: (result) {
        liveText = result.recognizedWords;
        detectedLang = _detectLanguage(liveText);
        if (result.finalResult && liveText.isNotEmpty) {
          _parseAndSave(liveText, detectedLang);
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
    final bengaliChars = RegExp(r'[\u0980-\u09FF]');
    return bengaliChars.hasMatch(text) ? 'Bengali 🇧🇩' : 'English 🇬🇧';
  }

  void _parseAndSave(String text, String lang) {
    final amount = _extractAmount(text);
    final entry = EntryModel(
      id: _uuid.v4(),
      rawText: text,
      language: lang,
      amount: amount,
      note: text,
      createdAt: DateTime.now(),
    );
    entries.insert(0, entry);
    _saveEntries();
    statusMsg = 'Saved ✅';
    update();
  }

  double _extractAmount(String text) {
    final match = RegExp(r'\d+(\.\d+)?').firstMatch(text);
    if (match != null) return double.tryParse(match.group(0)!) ?? 0.0;

    final bengaliNums = {
      'এক': 1,
      'দুই': 2,
      'তিন': 3,
      'চার': 4,
      'পাঁচ': 5,
      'ছয়': 6,
      'সাত': 7,
      'আট': 8,
      'নয়': 9,
      'দশ': 10,
      'বিশ': 20,
      'ত্রিশ': 30,
      'একশো': 100,
      'হাজার': 1000,
    };
    for (final entry in bengaliNums.entries) {
      if (text.contains(entry.key)) return entry.value.toDouble();
    }
    return 0.0;
  }

  void deleteEntry(String id) {
    entries.removeWhere((e) => e.id == id);
    _saveEntries();
    update();
  }

  double get totalAmount => entries.fold(0.0, (sum, e) => sum + e.amount);

  // Call this from VoiceController
  void addEntryFromVoice(String text, String lang) {
    final amount = _extractAmount(text);
    final entry = EntryModel(
      id: _uuid.v4(),
      rawText: text,
      language: lang,
      amount: amount,
      note: text,
      createdAt: DateTime.now(),
    );
    entries.insert(0, entry);
    _saveEntries();
    update();
  }

  void addEntry(EntryModel entry) {
    entries.insert(0, entry);
    _saveEntries();
    update();
  }
}
