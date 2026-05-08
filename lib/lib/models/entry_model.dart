import 'dart:convert';

class EntryModel {
  final String id;
  final String rawText;       // what user said
  final String language;      // 'bn' or 'en'
  final double amount;
  final String note;
  final DateTime createdAt;

  EntryModel({
    required this.id,
    required this.rawText,
    required this.language,
    required this.amount,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'rawText': rawText,
    'language': language,
    'amount': amount,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
  };

  factory EntryModel.fromMap(Map<String, dynamic> map) => EntryModel(
    id: map['id'],
    rawText: map['rawText'],
    language: map['language'],
    amount: (map['amount'] as num).toDouble(),
    note: map['note'],
    createdAt: DateTime.parse(map['createdAt']),
  );

  static List<EntryModel> listFromJson(String json) {
    final List list = jsonDecode(json);
    return list.map((e) => EntryModel.fromMap(e)).toList();
  }

  static String listToJson(List<EntryModel> items) =>
      jsonEncode(items.map((e) => e.toMap()).toList());
}