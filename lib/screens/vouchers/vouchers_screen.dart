import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../features/advanced_features.dart';
import 'voucher_style.dart';

class VouchersScreen extends StatefulWidget {
  const VouchersScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<VouchersScreen> createState() => _VouchersScreenState();
}

class _VouchersScreenState extends State<VouchersScreen> {
  final search = TextEditingController();
  String query = '';
  String type = 'All types';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) {
      final filtered = widget.store.vouchers.where((voucher) {
        final typeMatch = type == 'All types' || voucher.type == type;
        final queryMatch = '${voucher.party} ${voucher.number} ${voucher.type}'
            .toLowerCase()
            .contains(query.toLowerCase());
        return typeMatch && queryMatch;
      }).toList();
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Vouchers',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Transactions for the selected company',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _CountCard(
                  label: 'This month',
                  value: '${widget.store.vouchers.length + 128}',
                  icon: Icons.receipt_long_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CountCard(
                  label: 'Pending review',
                  value: '4',
                  icon: Icons.pending_actions_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent entries',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => type = 'All types'),
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Reset'),
              ),
            ],
          ),
          AppSearchField(
            controller: search,
            hintText: 'Search vouchers',
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 10),
          AppDropdownField<String>(
            initialValue: type,
            decoration: const InputDecoration(labelText: 'Voucher type'),
            items: ['All types', ...demoVoucherTypes]
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) => setState(() => type = value ?? type),
          ),
          const SizedBox(height: 12),
          Text(
            '${filtered.length} entries',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 7),
          VoucherList(store: widget.store, vouchers: filtered),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(22),
              child: Center(
                child: Text(
                  'No matching vouchers',
                  style: TextStyle(color: muted),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const DemoNotice(),
          const SizedBox(height: 82),
        ],
      );
    },
  );
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          AppIconBadge(icon: icon, iconColor: brandGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                Text(label, style: const TextStyle(fontSize: 11, color: muted)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class VoucherList extends StatelessWidget {
  const VoucherList({
    required this.store,
    this.limit,
    this.vouchers,
    super.key,
  });
  final DemoStore store;
  final int? limit;
  final List<VoucherRecord>? vouchers;

  @override
  Widget build(BuildContext context) {
    final entries =
        vouchers ??
        (limit == null ? store.vouchers : store.vouchers.take(limit!).toList());
    return Column(
      children: [
        for (final voucher in entries)
          AppCard(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
              leading: AppIconBadge(
                backgroundColor: voucherTint(voucher.type)
                    .withValues(alpha: .12),
                icon: voucherIcon(voucher.type),
                iconColor: voucherTint(voucher.type),
                iconSize: 19,
              ),
              title: Text(
                voucher.party,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${voucher.type} · ${voucher.number}\n${voucher.item} · ${voucher.time}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 10,
                  height: 1.55,
                ),
              ),
              isThreeLine: true,
              trailing: Text(
                formatRupees(voucher.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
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
      ],
    );
  }
}

class VoucherDetailScreen extends StatelessWidget {
  const VoucherDetailScreen({
    required this.store,
    required this.voucher,
    super.key,
  });
  final DemoStore store;
  final VoucherRecord voucher;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(voucher.type)),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        voucher.number,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _VoucherStatus(voucher.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(voucher.party, style: const TextStyle(color: muted)),
                const Divider(height: 22),
                _DetailLine(label: 'Item', value: voucher.item),
                _DetailLine(
                  label: 'Quantity',
                  value: '${voucher.quantity} ${voucher.unit}',
                ),
                _DetailLine(label: 'Batch / lot', value: voucher.batch),
                _DetailLine(label: 'Godown', value: voucher.godown),
                _DetailLine(
                  label: 'GST',
                  value: '${voucher.gstRate.toStringAsFixed(0)}%',
                ),
                if (voucher.paymentMode.isNotEmpty)
                  _DetailLine(
                    label: 'Payment mode',
                    value: voucher.paymentMode,
                  ),
                if (voucher.narration.isNotEmpty)
                  _DetailLine(label: 'Narration', value: voucher.narration),
                if (voucher.shippingAddress.isNotEmpty)
                  _DetailLine(label: 'Ship to', value: voucher.shippingAddress),
                const Divider(height: 22),
                _DetailLine(
                  label: 'Total',
                  value: formatRupees(voucher.amount),
                  strong: true,
                ),
                const SizedBox(height: 4),
                Text(
                  voucher.time,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit demo voucher'),
        ),
        OutlinedButton.icon(
          onPressed: () =>
              showDemoMessage(context, 'A demo voucher copy is ready.'),
          icon: const Icon(Icons.copy_outlined),
          label: const Text('Duplicate voucher'),
        ),
        if (voucher.type == 'Quotation' ||
            voucher.type == 'Sales Order' ||
            voucher.type == 'Delivery Note')
          FilledButton.tonalIcon(
            onPressed: () => _carryForward(context),
            icon: const Icon(Icons.arrow_forward),
            label: Text(switch (voucher.type) {
              'Quotation' => 'Convert to sales order',
              'Sales Order' => 'Convert to delivery note',
              _ => 'Create sales invoice',
            }),
          ),
        if (voucher.type == 'Sales') ...[
          OutlinedButton.icon(
            onPressed: () => _openFeature(context, 'E-Invoice'),
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Create e-invoice'),
          ),
          OutlinedButton.icon(
            onPressed: () => _openFeature(context, 'E-Way Bill'),
            icon: const Icon(Icons.local_shipping_outlined),
            label: const Text('Create e-way bill'),
          ),
        ],
        if (voucher.status != 'Cancelled')
          TextButton.icon(
            onPressed: () => _cancel(context),
            icon: const Icon(Icons.cancel_outlined, color: LedgerColors.error),
            label: const Text(
              'Cancel voucher',
              style: TextStyle(color: LedgerColors.error),
            ),
          ),
        const DemoNotice(),
      ],
    ),
  );

  Future<void> _edit(BuildContext context) async {
    final party = TextEditingController(text: voucher.party);
    final amount = TextEditingController(
      text: voucher.amount.toStringAsFixed(2),
    );
    final result = await showDialog<(String, double)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit demo voucher'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: party,
              decoration: const InputDecoration(labelText: 'Party'),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(amount.text);
              if (parsed != null && parsed > 0) {
                Navigator.pop(dialogContext, (party.text.trim(), parsed));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    party.dispose();
    amount.dispose();
    if (result != null && result.$1.isNotEmpty) {
      store.updateVoucher(
        voucher,
        voucher.copyWith(party: result.$1, amount: result.$2),
      );
      if (context.mounted) Navigator.pop(context);
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this voucher?'),
        content: const Text('This only changes the status in the local demo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel voucher'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.updateVoucher(voucher, voucher.copyWith(status: 'Cancelled'));
      if (context.mounted) Navigator.pop(context);
    }
  }

  void _carryForward(BuildContext context) {
    final nextType = switch (voucher.type) {
      'Quotation' => 'Sales Order',
      'Sales Order' => 'Delivery Note',
      _ => 'Sales',
    };
    store.addVoucher(
      VoucherRecord(
        nextType,
        '$nextType-${DateTime.now().millisecondsSinceEpoch % 10000}',
        voucher.party,
        voucher.amount,
        'Just now',
        item: voucher.item,
        quantity: voucher.quantity,
        unit: voucher.unit,
        godown: voucher.godown,
        batch: voucher.batch,
        shippingAddress: voucher.shippingAddress,
        gstRate: voucher.gstRate,
        unitFactor: voucher.unitFactor,
        paymentMode: voucher.paymentMode,
        narration: voucher.narration,
      ),
    );
    showDemoMessage(context, 'Converted to $nextType in the demo.');
    Navigator.pop(context);
  }

  void _openFeature(BuildContext context, String title) => Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => AdvancedFeatureScreen(title: title, store: store),
    ),
  );
}

class _VoucherStatus extends StatelessWidget {
  const _VoucherStatus(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = status == 'Cancelled'
        ? LedgerColors.error
        : status == 'Approved'
        ? brandGreen
        : LedgerColors.warningGold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.strong = false,
  });
  final String label, value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              fontSize: strong ? 16 : 11,
            ),
          ),
        ),
      ],
    ),
  );
}
