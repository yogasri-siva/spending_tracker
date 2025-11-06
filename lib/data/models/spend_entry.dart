import 'dart:convert';

/// A single spending entry.
class SpendEntry {
  final String id;
  final double amount;
  final String merchant;
  final String category;
  final DateTime date;

  SpendEntry({
    required this.id,
    required this.amount,
    required this.merchant,
    required this.category,
    required this.date,
  });

  /// Create a new entry with a unique identifier.
  factory SpendEntry.create({
    required double amount,
    required String merchant,
    required String category,
    required DateTime date,
  }) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    return SpendEntry(
      id: id,
      amount: amount,
      merchant: merchant,
      category: category,
      date: date,
    );
  }

  /// Convert the entry to a JSON‑compatible map.
  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'merchant': merchant,
        'category': category,
        'date': date.toIso8601String(),
      };

  /// Create an entry from a JSON map.
  factory SpendEntry.fromMap(Map<String, dynamic> map) => SpendEntry(
        id: map['id'] as String,
        amount: (map['amount'] as num).toDouble(),
        merchant: map['merchant'] as String,
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
      );

  /// Serialise a list of entries to JSON.
  static String encodeList(List<SpendEntry> entries) =>
      jsonEncode(entries.map((e) => e.toMap()).toList());

  /// Deserialize a list of entries from JSON.
  static List<SpendEntry> decodeList(String json) {
    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded.map((e) => SpendEntry.fromMap(e as Map<String, dynamic>)).toList();
  }
}