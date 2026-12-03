import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/demo_store.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/demo_store_builder.dart';
import '../parties/parties_screen.dart';

class LedgersScreen extends StatefulWidget {
  const LedgersScreen({required this.store, super.key});

  final DemoStore store;

  @override
  State<LedgersScreen> createState() => _LedgersScreenState();
}

class _LedgersScreenState extends State<LedgersScreen> {
  final search = TextEditingController();
  String query = '';
  String group = 'All';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) {
      final ledgers = widget.store.parties.where((party) {
        final matchesGroup =
            group == 'All' ||
            (group == 'Customers'
                ? party.group == 'Sundry Debtors'
                : party.group == 'Sundry Creditors');
        return matchesGroup &&
            '${party.name} ${party.group}'.toLowerCase().contains(
              query.toLowerCase(),
            );
      }).toList();
      final total = ledgers.fold<double>(
        0,
        (sum, ledger) => sum + ledger.amount,
      );

      return ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
        children: [
          const Text(
            'Ledgers',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            widget.store.company,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_outlined, color: brandGreen),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Outstanding balance',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ),
                  Text(
                    formatRupees(total),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 13),
          AppSearchField(
            controller: search,
            hintText: 'Search ledgers',
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'All', label: Text('All')),
              ButtonSegment(value: 'Customers', label: Text('Customers')),
              ButtonSegment(value: 'Suppliers', label: Text('Suppliers')),
            ],
            selected: {group},
            onSelectionChanged: (selection) =>
                setState(() => group = selection.first),
          ),
          const SizedBox(height: 8),
          Text(
            '${ledgers.length} ledgers',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 6),
          for (final ledger in ledgers)
            AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: LedgerColors.positiveSurface,
                  child: Text(
                    ledger.name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: brandGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(
                  ledger.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${ledger.group} · ${ledger.age} overdue',
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupees(ledger.amount),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'View ledger',
                      style: TextStyle(color: brandGreen, fontSize: 10),
                    ),
                  ],
                ),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        PartyLedgerScreen(store: widget.store, party: ledger),
                  ),
                ),
              ),
            ),
          if (ledgers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No ledgers found', style: TextStyle(color: muted)),
              ),
            ),
        ],
      );
    },
  );
}
