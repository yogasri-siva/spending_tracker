import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../../data/local/spend_store.dart';
import '../../data/models/spend_entry.dart';
import 'widgets/balance_ring.dart';
import 'widgets/quick_actions.dart';
import '../add_entry/add_entry_screen.dart';
import '../insights/insights_screen.dart';

/// The home screen displays current spending, the monthly limit, quick actions
/// and a list of recent entries.  Pull down to refresh data from storage.
class HomeScreen extends StatefulWidget {
  final SpendStore store;

  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialise the store and listen for changes.
    widget.store.init();
    widget.store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    // Trigger a rebuild when the store updates.
    setState(() {});
  }

  Future<void> _refresh() async {
    // Re‑initialise to reload from SharedPreferences.
    await widget.store.init();
  }

  /// Present a dialog to edit the monthly limit.
  void _showLimitDialog() {
    final controller = TextEditingController(
      text: widget.store.monthlyLimit.toStringAsFixed(0),
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Monthly Limit'),
          content: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: false),
            decoration: const InputDecoration(
              labelText: 'Limit (₹)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final value = double.tryParse(controller.text);
                if (value == null || value <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid limit'),
                    ),
                  );
                  return;
                }
                await widget.store.setMonthlyLimit(value);
                if (widget.store.progress >= 0.8) {
                  HapticFeedback.mediumImpact();
                }
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final currentEntries = store.currentMonthEntries;
    final progress = store.progress;
    final limit = store.monthlyLimit;
    final spent = store.totalSpent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending Tracker'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Balance and progress card.
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: AppColors.surface,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatCurrency(spent),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'spent of ${formatCurrency(limit)}',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 80,
                          width: 80,
                          child: BalanceRing(
                            progress: progress,
                          ),
                        ),
                      ],
                    ),
                    if (progress >= 0.8)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Icon(Icons.warning,
                                color: AppColors.error, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'You have spent over 80% of your limit.',
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Quick actions row.
            QuickActions(
              onAdd: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEntryScreen(store: store),
                  ),
                );
              },
              onInsights: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InsightsScreen(store: store),
                  ),
                );
              },
              onSetLimit: _showLimitDialog,
            ),
            const SizedBox(height: 16),
            // Recent entries header.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Entries',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${currentEntries.length} total',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (currentEntries.isEmpty)
              Column(
                children: [
                  const SizedBox(height: 40),
                  // Placeholder for Lottie/illustration.
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 72,
                    color: AppColors.textSecondary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No entries yet',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              )
            else
              ..._buildEntryTiles(store),
          ],
        ),
      ),
    );
  }

  /// Build list tiles for the five most recent entries of the current month.
  List<Widget> _buildEntryTiles(SpendStore store) {
    final entries = List<SpendEntry>.from(store.currentMonthEntries);
    entries.sort((a, b) => b.date.compareTo(a.date));
    final limited = entries.take(5);
    return limited
        .map((entry) => _EntryTile(
              entry: entry,
              onDelete: () async {
                await store.removeEntry(entry.id);
              },
            ))
        .toList();
  }
}

/// A single list tile representing a spend entry.
class _EntryTile extends StatelessWidget {
  final SpendEntry entry;
  final VoidCallback onDelete;

  const _EntryTile({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        // Confirm deletion.
        final result = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete entry?'),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        return result ?? false;
      },
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Category color dot.
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.categoryColors[entry.category] ??
                    AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.merchant,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${entry.category} • ${formatDate(entry.date)}',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Text(
              formatCurrency(entry.amount),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}