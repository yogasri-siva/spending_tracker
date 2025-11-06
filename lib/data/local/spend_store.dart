import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/spend_entry.dart';

/// Key names in shared preferences.
const _entriesKey = 'entries';
const _limitKey = 'monthlyLimit';

/// Default monthly spending limit in rupees.
const double _defaultLimit = 50000;

/// A simple store that persists spending entries and the monthly limit to
/// SharedPreferences.  It exposes computed values for the current month.
class SpendStore extends ChangeNotifier {
  final List<SpendEntry> _entries = [];
  double _monthlyLimit = _defaultLimit;
  SharedPreferences? _prefs;
  bool _initialised = false;

  /// Initialise the store.  Must be called once before using any getters.
  Future<void> init() async {
    if (_initialised) return;
    _prefs = await SharedPreferences.getInstance();

    final entriesJson = _prefs!.getString(_entriesKey);
    if (entriesJson != null) {
      _entries
        ..clear()
        ..addAll(SpendEntry.decodeList(entriesJson));
    } else {
      // Seed with a few sample entries on first run.
      _entries.addAll([
        SpendEntry.create(
          amount: 1200,
          merchant: 'Grocery Store',
          category: 'Food',
          date: DateTime.now().subtract(const Duration(days: 2)),
        ),
        SpendEntry.create(
          amount: 2500,
          merchant: 'Cab Ride',
          category: 'Travel',
          date: DateTime.now().subtract(const Duration(days: 1)),
        ),
        SpendEntry.create(
          amount: 4999,
          merchant: 'Online Shopping',
          category: 'Shopping',
          date: DateTime.now(),
        ),
      ]);
      await _saveEntries();
    }

    _monthlyLimit = _prefs!.getDouble(_limitKey) ?? _defaultLimit;
    _initialised = true;
    notifyListeners();
  }

  /// Persist the list of entries to SharedPreferences.
  Future<void> _saveEntries() async {
    final json = SpendEntry.encodeList(_entries);
    await _prefs!.setString(_entriesKey, json);
  }

  /// Persist the monthly limit to SharedPreferences.
  Future<void> _saveLimit() async {
    await _prefs!.setDouble(_limitKey, _monthlyLimit);
  }

  /// All entries.
  List<SpendEntry> get entries => List.unmodifiable(_entries);

  /// Entries that fall within the current calendar month.
  List<SpendEntry> get currentMonthEntries {
    final now = DateTime.now();
    return _entries.where((e) =>
        e.date.year == now.year && e.date.month == now.month).toList();
  }

  /// Total amount spent in the current month.
  double get totalSpent {
    return currentMonthEntries.fold(0.0, (sum, e) => sum + e.amount);
  }

  /// The user’s monthly spending limit.
  double get monthlyLimit => _monthlyLimit;

  /// Fraction of the limit spent this month, between 0.0 and 1.0.
  double get progress {
    if (_monthlyLimit <= 0) return 0.0;
    final ratio = totalSpent / _monthlyLimit;
    return ratio.clamp(0.0, 1.0);
  }

  /// Compute totals per category for the current month.
  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (final entry in currentMonthEntries) {
      totals.update(entry.category, (value) => value + entry.amount,
          ifAbsent: () => entry.amount);
    }
    return totals;
  }

  /// Add a new spending entry.  Persists and notifies listeners.
  Future<void> addEntry(SpendEntry entry) async {
    _entries.add(entry);
    await _saveEntries();
    notifyListeners();
  }

  /// Remove an entry by its id.
  Future<void> removeEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _saveEntries();
    notifyListeners();
  }

  /// Set a new monthly limit.  Persists and notifies listeners.
  Future<void> setMonthlyLimit(double limit) async {
    _monthlyLimit = limit;
    await _saveLimit();
    notifyListeners();
  }

  /// Clear all entries (mainly for development/testing).
  Future<void> clear() async {
    _entries.clear();
    await _saveEntries();
    notifyListeners();
  }
}