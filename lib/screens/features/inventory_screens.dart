import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import 'feature_components.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    required this.store,
    this.pageTitle = 'Inventory',
    super.key,
  });

  final DemoStore store;
  final String pageTitle;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final search = TextEditingController();
  String godown = 'All godowns';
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
      final items = widget.store.items.where((item) {
        final inGodown = godown == 'All godowns' || item.godown == godown;
        return inGodown &&
            '${item.name} ${item.code} ${item.category}'.toLowerCase().contains(
              query.toLowerCase(),
            );
      }).toList();
      final stockValue = items.fold<double>(
        0,
        (sum, item) => sum + item.quantity * item.rate,
      );
      return FeaturePage(
        title: widget.pageTitle,
        children: [
          SummaryCard(
            title: 'Stock value',
            value: formatRupees(stockValue),
            footnote:
                '${items.length} items · ${godown == 'All godowns' ? 'all godowns' : godown}',
            icon: Icons.inventory_2_outlined,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _addItem(context),
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('Add demo item'),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(context, 'Physical Stock'),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Physical count'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(context, 'Stock Journal'),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Move stock'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppDropdownField<String>(
            initialValue: godown,
            decoration: const InputDecoration(labelText: 'Godown'),
            items:
                [
                      'All godowns',
                      'Main Godown',
                      'Sector 18 Store',
                      'Noida Warehouse',
                    ]
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
            onChanged: (value) => setState(() => godown = value ?? godown),
          ),
          const SizedBox(height: 10),
          AppSearchField(
            controller: search,
            hintText: 'Search item or code',
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 12),
          for (final item in items)
            AppCard(
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                leading: const AppIconBadge(
                  icon: Icons.category_outlined,
                  iconColor: brandGreen,
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  '${item.code} · ${item.godown}\n${item.batch} · ${formatRupees(item.rate)}/${item.unit}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),
                isThreeLine: true,
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      item.quantity < 25 ? 'Low stock' : 'In stock',
                      style: TextStyle(
                        fontSize: 10,
                        color: item.quantity < 25
                            ? LedgerColors.deepOrange
                            : brandGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          const DemoNotice(
            message: 'Demo mode: actions update only the sample data on this device.',
          ),
        ],
      );
    },
  );

  void _open(BuildContext context, String title) {
    final screen = switch (title) {
      'Physical Stock' => PhysicalStockScreen(store: widget.store),
      'Stock Journal' => StockJournalScreen(store: widget.store),
      _ => InventoryScreen(store: widget.store),
    };
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<void> _addItem(BuildContext context) async {
    final name = TextEditingController();
    final quantity = TextEditingController(text: '0');
    final rate = TextEditingController(text: '0');
    final result = await showDialog<(String, double, double)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add demo inventory item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Item name'),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: quantity,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Opening quantity'),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: rate,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Rate'),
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
              final qty = double.tryParse(quantity.text);
              final price = double.tryParse(rate.text);
              if (name.text.trim().isNotEmpty &&
                  qty != null &&
                  price != null &&
                  qty >= 0 &&
                  price >= 0) {
                Navigator.pop(dialogContext, (name.text.trim(), qty, price));
              }
            },
            child: const Text('Add item'),
          ),
        ],
      ),
    );
    name.dispose();
    quantity.dispose();
    rate.dispose();
    if (result != null) {
      widget.store.addItem(
        ItemRecord(
          result.$1,
          'ITM-${DateTime.now().millisecondsSinceEpoch % 10000}',
          'General',
          result.$2,
          'pcs',
          result.$3,
          godown == 'All godowns' ? 'Main Godown' : godown,
          'LOT-NEW',
        ),
      );
      if (context.mounted) {
        showDemoMessage(context, 'Inventory item added to demo data.');
      }
    }
  }
}

class PhysicalStockScreen extends StatelessWidget {
  const PhysicalStockScreen({required this.store, super.key});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: store,
    builder: (context) => FeaturePage(
      title: 'Physical Stock',
      children: [
        const Text(
          'Compare counted stock with the book quantity. Saving updates the local demo item and creates no real voucher.',
          style: TextStyle(color: muted, height: 1.5),
        ),
        const SizedBox(height: 12),
        for (final item in store.items)
          AppCard(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
              title: Text(
                item.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                'Book: ${item.quantity.toStringAsFixed(0)} ${item.unit} · ${item.godown}',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
              trailing: IconButton.filledTonal(
                tooltip: 'Enter physical count',
                onPressed: () => _count(context, store, item),
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
          ),
        const SizedBox(height: 10),
        const DemoNotice(
          message:
              'Demo mode: actions update only the sample data on this device.',
        ),
      ],
    ),
  );

  Future<void> _count(
    BuildContext context,
    DemoStore store,
    ItemRecord item,
  ) async {
    final controller = TextEditingController(
      text: item.quantity.toStringAsFixed(0),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Physical count'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: const TextStyle(color: muted)),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Count (${item.unit})'),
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
                Navigator.pop(dialogContext, double.tryParse(controller.text)),
            child: const Text('Save count'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value >= 0) {
      store.adjustStock(item, value);
      if (context.mounted) {
        showDemoMessage(context, 'Physical count saved in demo data.');
      }
    }
  }
}

class StockJournalScreen extends StatefulWidget {
  const StockJournalScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<StockJournalScreen> createState() => _StockJournalScreenState();
}

class _StockJournalScreenState extends State<StockJournalScreen> {
  ItemRecord? selectedItem;
  String destination = 'Sector 18 Store';
  final quantity = TextEditingController();

  @override
  void dispose() {
    quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'Stock Journal',
    children: [
      const Text(
        'Transfer items between godowns without a sale or purchase entry.',
        style: TextStyle(color: muted, height: 1.5),
      ),
      const SizedBox(height: 16),
      AppDropdownField<ItemRecord>(
        initialValue: selectedItem,
        decoration: const InputDecoration(labelText: 'Item'),
        items: widget.store.items
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(item.name, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() {
          selectedItem = value;
          quantity.text = '';
          if (value != null) {
            destination = value.godown == 'Main Godown'
                ? 'Sector 18 Store'
                : 'Main Godown';
          }
        }),
      ),
      if (selectedItem != null) ...[
        const SizedBox(height: 12),
        InfoRow(label: 'From', value: selectedItem!.godown),
        const SizedBox(height: 8),
        AppDropdownField<String>(
          initialValue: destination,
          decoration: const InputDecoration(labelText: 'Destination godown'),
          items: ['Main Godown', 'Sector 18 Store', 'Noida Warehouse']
              .where((value) => value != selectedItem!.godown)
              .map(
                (value) => DropdownMenuItem(value: value, child: Text(value)),
              )
              .toList(),
          onChanged: (value) =>
              setState(() => destination = value ?? destination),
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: quantity,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Quantity (${selectedItem!.unit})',
            helperText:
                'Available: ${selectedItem!.quantity.toStringAsFixed(0)} ${selectedItem!.unit}',
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _transfer,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Save stock journal'),
          ),
        ),
      ],
      const SizedBox(height: 14),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );

  void _transfer() {
    final item = selectedItem;
    final amount = double.tryParse(quantity.text);
    if (item == null ||
        amount == null ||
        amount <= 0 ||
        amount > item.quantity ||
        destination == item.godown) {
      showDemoMessage(
        context,
        'Choose an item, destination and valid available quantity.',
      );
      return;
    }
    widget.store.transferStock(item, amount, destination);
    quantity.clear();
    setState(() => selectedItem = null);
    showDemoMessage(context, 'Stock transfer saved to demo data.');
  }
}
