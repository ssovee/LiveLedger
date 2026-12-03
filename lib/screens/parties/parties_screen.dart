import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../vouchers/voucher_style.dart';
import '../vouchers/vouchers_screen.dart';

class PartiesScreen extends StatefulWidget {
  const PartiesScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  final search = TextEditingController();
  int selected = 0;
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) {
      final debtors = selected == 0;
      final parties = widget.store.parties.where((party) {
        final matchesType =
            party.group == (debtors ? 'Sundry Debtors' : 'Sundry Creditors');
        return matchesType &&
            party.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
      final total = parties.fold<double>(0, (sum, party) => sum + party.amount);
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Outstanding',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Know what to collect and what to pay',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _OutstandingTotal(
                  title: 'Receivable',
                  amount: widget.store.receivableTotal,
                  color: brandGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _OutstandingTotal(
                  title: 'Payable',
                  amount: widget.store.payableTotal,
                  color: LedgerColors.warningAlt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('To receive')),
              ButtonSegment(value: 1, label: Text('To pay')),
            ],
            selected: {selected},
            onSelectionChanged: (value) =>
                setState(() => selected = value.first),
          ),
          const SizedBox(height: 14),
          AppSearchField(
            controller: search,
            hintText: 'Search party',
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${parties.length} parties',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                'Total ${formatRupees(total)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final party in parties)
            GestureDetector(
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      PartyLedgerScreen(store: widget.store, party: party),
                ),
              ),
              child: PartyTile(
                party: party,
                canCollect: debtors,
                onCollect: () => _collect(context, widget.store, party),
              ),
            ),
          if (parties.isEmpty)
            const AppCard(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    Icon(Icons.person_search_outlined, color: muted, size: 28),
                    SizedBox(height: 8),
                    Text(
                      'No parties found',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Try another search or switch the outstanding type.',
                      style: TextStyle(color: muted, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          const DemoNotice(),
        ],
      );
    },
  );

  Future<void> _collect(
    BuildContext context,
    DemoStore store,
    PartyRecord party,
  ) async {
    final amount = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          party.group == 'Sundry Debtors'
              ? 'Record collection'
              : 'Record payment',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(party.name, style: const TextStyle(color: muted)),
            const SizedBox(height: 10),
            AppTextField(
              controller: amount,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
                hintText: 'Balance ${party.amount.toStringAsFixed(0)}',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saved locally in this demo only.',
              style: TextStyle(fontSize: 11, color: muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, double.tryParse(amount.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    amount.dispose();
    if (result != null && context.mounted) {
      if (party.group == 'Sundry Debtors') {
        store.collect(party, result);
        showDemoMessage(context, 'Collection saved to the local demo.');
      } else {
        store.pay(party, result);
        showDemoMessage(context, 'Payment saved to the local demo.');
      }
    }
  }
}

class _OutstandingTotal extends StatelessWidget {
  const _OutstandingTotal({
    required this.title,
    required this.amount,
    required this.color,
  });
  final String title;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            formatRupees(amount),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Across all parties',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ],
      ),
    ),
  );
}

class PartyTile extends StatelessWidget {
  const PartyTile({
    required this.party,
    required this.canCollect,
    required this.onCollect,
    super.key,
  });
  final PartyRecord party;
  final bool canCollect;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context) => AppCard(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: LedgerColors.positiveSurface,
            child: Text(
              party.name.characters.first.toUpperCase(),
              style: const TextStyle(
                color: brandGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  party.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${party.group} · ${party.age} overdue',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupees(party.amount),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: onCollect,
                style: TextButton.styleFrom(
                  visualDensity: const VisualDensity(
                    horizontal: -2,
                    vertical: -3,
                  ),
                  minimumSize: const Size(56, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                ),
                child: Text(canCollect ? 'Collect' : 'Pay'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class PartyLedgerScreen extends StatelessWidget {
  const PartyLedgerScreen({
    required this.store,
    required this.party,
    super.key,
  });
  final DemoStore store;
  final PartyRecord party;

  @override
  Widget build(BuildContext context) {
    final entries = store.vouchers
        .where((voucher) => voucher.party == party.name)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Ledger')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    party.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    party.group,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                  const Divider(height: 22),
                  const Text(
                    'Current outstanding',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                  Text(
                    formatRupees(party.amount),
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${party.age} overdue · Sample balance',
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ledger entries',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: () => showDemoMessage(
                  context,
                  'Demo ledger statement is ready to share.',
                ),
                icon: const Icon(Icons.ios_share),
                label: const Text('Share'),
              ),
            ],
          ),
          if (entries.isEmpty)
            const AppCard(
              child: ListTile(
                title: Text('Opening balance'),
                subtitle: Text('1 Jun 2026 · Sample entry'),
                trailing: Text('Balance b/f'),
              ),
            ),
          for (final voucher in entries)
            AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  voucherIcon(voucher.type),
                  color: voucherTint(voucher.type),
                ),
                title: Text(
                  voucher.type,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  '${voucher.number} · ${voucher.time}',
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
                trailing: Text(
                  formatRupees(voucher.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        VoucherDetailScreen(store: store, voucher: voucher),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const DemoNotice(),
        ],
      ),
    );
  }
}
