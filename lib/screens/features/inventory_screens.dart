import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/demo_store_builder.dart';
import '../../widgets/screen_components.dart';
import '../home/home_search_screen.dart';
import 'feature_components.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    required this.store,
    this.pageTitle = 'Inventory',
    this.onNavigate,
    this.onOpenSummarySearch,
    super.key,
  });

  final DemoStore store;
  final String pageTitle;
  final ValueChanged<int>? onNavigate;
  final VoidCallback? onOpenSummarySearch;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  static const _tabs = ['Summary', 'List', 'Groups', 'Categories', 'Godown'];
  static const _stockFilters = [
    'All',
    'In Stock',
    'Low Stock',
    'No Stock',
    'Dead Stock',
    'Negative Stock',
    'Slow Moving',
    'Fast Moving',
  ];

  late final TabController _tabController = TabController(
    length: _tabs.length,
    vsync: this,
  );
  final search = TextEditingController();
  String godown = 'All godowns';
  String query = '';
  String stockFilter = 'All';
  String _stockMovementPeriod = 'Week';
  String _topItemsMetric = 'Profit %';
  bool searchOpen = false;
  bool sortDescending = true;

  @override
  void dispose() {
    _tabController.dispose();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) => Scaffold(
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Material(
            color: LedgerColors.surface,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const tabWidthFactors = [0.23, 0.13, 0.18, 0.24, 0.22];
                  return TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelPadding: EdgeInsets.zero,
                    labelStyle: const TextStyle(fontSize: 14),
                    unselectedLabelStyle: const TextStyle(fontSize: 14),
                    labelColor: ink,
                    unselectedLabelColor: muted,
                    indicatorColor: brandGreen,
                    indicatorWeight: 3,
                    tabs: [
                      for (var index = 0; index < _tabs.length; index++)
                        Tab(
                          child: SizedBox(
                            width:
                                constraints.maxWidth * tabWidthFactors[index],
                            child: Center(child: Text(_tabs[index])),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _summaryTab(),
                _listTab(),
                _groupTab(showPrimary: true),
                _groupTab(),
                _godownTab(),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    if (searchOpen) {
      return AppBar(
        leading: IconButton(
          tooltip: 'Close search',
          onPressed: () => setState(() {
            searchOpen = false;
            query = '';
            search.clear();
          }),
          icon: const Icon(Icons.arrow_back),
        ),
        title: TextField(
          controller: search,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search item...',
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: (value) => setState(() => query = value.trim()),
        ),
        actions: [
          if (query.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              onPressed: () => setState(() {
                search.clear();
                query = '';
              }),
              icon: const Icon(Icons.close),
            ),
        ],
      );
    }

    return AppBar(
      title: Text(
        widget.pageTitle == 'Inventory' ? 'Items' : widget.pageTitle,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      actions: [
        IconButton(
          tooltip: 'Search',
          onPressed: _openSearch,
          icon: const Icon(Icons.search, size: 22),
        ),
        IconButton(
          tooltip: 'Scan QR code',
          onPressed: () => _openScanner(context),
          icon: const Icon(Icons.qr_code_scanner_outlined, size: 22),
        ),
        IconButton(
          tooltip: 'Preview PDF',
          onPressed: () => _openPdf(context),
          icon: const Icon(
            Icons.picture_as_pdf_outlined,
            size: 21,
            color: LedgerColors.errorAccent,
          ),
        ),
        IconButton(
          tooltip: 'Alerts',
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const InventoryAlertsScreen(),
            ),
          ),
          icon: const Icon(Icons.notifications_none, size: 22),
        ),
      ],
    );
  }

  void _openSearch() {
    if (_tabController.index != 0) {
      setState(() => searchOpen = true);
      return;
    }
    final openSummarySearch = widget.onOpenSummarySearch;
    if (openSummarySearch != null) {
      openSummarySearch();
      return;
    }
    final navigator = Navigator.of(context);
    navigator.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: HomeSearchScreen(
            store: widget.store,
            onBack: navigator.pop,
            onNavigate: (destination) {
              navigator.pop();
              if (destination == 4) {
                _tabController.animateTo(1);
              } else {
                widget.onNavigate?.call(destination);
              }
            },
          ),
        ),
      ),
    );
  }

  void _openScanner(BuildContext context) {
    Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const InventoryQrScanner()),
    );
  }

  void _openPdf(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InventoryPdfPreviewScreen(
          company: widget.store.company,
          items: List<ItemRecord>.unmodifiable(widget.store.items),
        ),
      ),
    );
  }

  List<ItemRecord> _matchingItems() {
    final term = query.toLowerCase();
    return widget.store.items.where((item) {
      if (term.isEmpty) return true;
      return '${item.name} ${item.code} ${item.category} ${item.godown} ${item.batch}'
          .toLowerCase()
          .contains(term);
    }).toList();
  }

  double _soldQuantity(ItemRecord item) => widget.store.vouchers
      .where(
        (voucher) =>
            voucher.item == item.name &&
            {'Sales', 'Delivery Note'}.contains(voucher.type),
      )
      .fold(0, (total, voucher) => total + voucher.quantity);

  DateTime? _voucherDate(VoucherRecord voucher) {
    final time = voucher.time.toLowerCase();
    final now = DateTime.now();
    if (time.startsWith('today')) return now;
    if (time.startsWith('yesterday')) {
      return now.subtract(const Duration(days: 1));
    }

    final match = RegExp(r'^(\d{1,2})\s+([a-z]{3})\s+(\d{4})').firstMatch(time);
    if (match == null) return null;
    const monthNumbers = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final month = monthNumbers[match.group(2)];
    if (month == null) return null;
    return DateTime.tryParse(
      '${match.group(3)}-${month.toString().padLeft(2, '0')}-${match.group(1)!.padLeft(2, '0')}',
    );
  }

  bool _isInSelectedPeriod(VoucherRecord voucher) {
    final date = _voucherDate(voucher);
    if (date == null) return true;
    final now = DateTime.now();
    return switch (_stockMovementPeriod) {
      'Week' => !date.isBefore(now.subtract(const Duration(days: 7))),
      'Month' => date.year == now.year && date.month == now.month,
      'Qtr' =>
        date.year == now.year && (date.month - 1) ~/ 3 == (now.month - 1) ~/ 3,
      'Year' => date.year == now.year,
      _ => true,
    };
  }

  List<MapEntry<String, double>> _topItemsForSelectedMetric() {
    if (_topItemsMetric == 'Profit %') return const [];
    final isPurchase = _topItemsMetric == 'Purchased by qty';
    final isValue = _topItemsMetric == 'Sold by value';
    final matchingVouchers = widget.store.vouchers.where((voucher) {
      final typeMatches = isPurchase
          ? {'Purchase', 'Receipt Note'}.contains(voucher.type)
          : {'Sales', 'Delivery Note'}.contains(voucher.type);
      return typeMatches &&
          voucher.item != 'General entry' &&
          _isInSelectedPeriod(voucher);
    });
    final totals = <String, double>{};
    for (final voucher in matchingVouchers) {
      totals.update(
        voucher.item,
        (value) => value + (isValue ? voucher.amount : voucher.quantity),
        ifAbsent: () => isValue ? voucher.amount : voucher.quantity,
      );
    }
    return totals.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));
  }

  List<({ItemRecord item, double bought, double sold})>
  _stockMovementsForSelectedPeriod() {
    if (_stockMovementPeriod != 'Year') return const [];
    return widget.store.items
        .map((item) {
          var bought = 0.0;
          var sold = 0.0;
          for (final voucher in widget.store.vouchers.where(
            (voucher) =>
                voucher.item == item.name && _isInSelectedPeriod(voucher),
          )) {
            if ({'Purchase', 'Receipt Note'}.contains(voucher.type)) {
              bought += voucher.quantity;
            } else if ({'Sales', 'Delivery Note'}.contains(voucher.type)) {
              sold += voucher.quantity;
            }
          }
          return (item: item, bought: bought, sold: sold);
        })
        .where((movement) => movement.bought > 0 || movement.sold > 0)
        .toList();
  }

  String _compactValue(double value) {
    final absolute = value.abs();
    final compact = absolute >= 10000000
        ? '${(value / 10000000).toStringAsFixed(1)} Cr'
        : absolute >= 100000
        ? '${(value / 100000).toStringAsFixed(1)} L'
        : absolute >= 1000
        ? '${(value / 1000).toStringAsFixed(0)} K'
        : value.toStringAsFixed(0);
    return compact.replaceAll('.0 ', ' ');
  }

  bool _matchesStockFilter(ItemRecord item, [String? filter]) {
    final sold = _soldQuantity(item);
    return switch (filter ?? stockFilter) {
      'In Stock' => item.quantity > 0,
      'Low Stock' => item.quantity > 0 && item.quantity <= 25,
      'No Stock' => item.quantity == 0,
      'Dead Stock' => item.quantity > 0 && sold == 0,
      'Negative Stock' => item.quantity < 0,
      'Slow Moving' => item.quantity > 0 && sold > 0 && sold < 10,
      'Fast Moving' => sold >= 10,
      _ => true,
    };
  }

  Widget _summaryTab() {
    final items = _matchingItems();
    final stockValue = items.fold<double>(
      0,
      (total, item) => total + item.quantity * item.rate,
    );
    final deadStockValue = items
        .where((item) => item.quantity > 0 && _soldQuantity(item) == 0)
        .fold<double>(0, (total, item) => total + item.quantity * item.rate);
    final fastMoving = items.where((item) => _soldQuantity(item) >= 10).length;
    final slowMoving = items
        .where((item) => _soldQuantity(item) > 0 && _soldQuantity(item) < 10)
        .length;
    final notMoving = items
        .where((item) => item.quantity > 0 && _soldQuantity(item) == 0)
        .length;
    final stockMovements = _stockMovementsForSelectedPeriod();

    return Container(
      color: LedgerColors.surfacePanel,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            color: LedgerColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: _metricGrid([
              ('Inventory value', _compactValue(stockValue)),
              ('Profit (Dec)', '0'),
              ('Dead stock', _compactValue(deadStockValue)),
              ('Fast moving', '$fastMoving items'),
              ('Slow moving', '$slowMoving items'),
              ('Not moving', '$notMoving items'),
            ]),
          ),
          const SizedBox(height: 8),
          Container(
            color: LedgerColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Stock movement',
                        style: TextStyle(color: muted, fontSize: 14),
                      ),
                    ),
                    for (final period in ['Week', 'Month', 'Qtr', 'Year'])
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: _PeriodPill(
                          label: period,
                          selected: period == _stockMovementPeriod,
                          onTap: () =>
                              setState(() => _stockMovementPeriod = period),
                        ),
                      ),
                  ],
                ),
                if (stockMovements.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No stock movement this $_stockMovementPeriod',
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  )
                else
                  for (var index = 0; index < stockMovements.length; index++)
                    Column(
                      children: [
                        _StockMovementRow(
                          item: stockMovements[index].item,
                          start:
                              stockMovements[index].item.quantity -
                              stockMovements[index].bought +
                              stockMovements[index].sold,
                          bought: stockMovements[index].bought,
                          sold: stockMovements[index].sold,
                        ),
                        if (index < stockMovements.length - 1)
                          const Divider(height: 1),
                      ],
                    ),
                const Divider(height: 1),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => _open(context, 'Stock Journal'),
                  style: TextButton.styleFrom(
                    foregroundColor: LedgerColors.positiveAccent,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View more'),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: LedgerColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              children: [
                _sectionTitle(
                  'Top items',
                  onViewAll: () => _tabController.animateTo(1),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryPill(
                        label: 'Profit %',
                        selected: _topItemsMetric == 'Profit %',
                        onTap: () =>
                            setState(() => _topItemsMetric = 'Profit %'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _SummaryPill(
                        label: 'Sold by qty',
                        selected: _topItemsMetric == 'Sold by qty',
                        onTap: () =>
                            setState(() => _topItemsMetric = 'Sold by qty'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _SummaryPill(
                        label: 'Sold by value',
                        selected: _topItemsMetric == 'Sold by value',
                        onTap: () =>
                            setState(() => _topItemsMetric = 'Sold by value'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _SummaryPill(
                        label: 'Purchased by qty',
                        selected: _topItemsMetric == 'Purchased by qty',
                        onTap: () => setState(
                          () => _topItemsMetric = 'Purchased by qty',
                        ),
                      ),
                    ),
                  ],
                ),
                Builder(
                  builder: (context) {
                    final topItems = _topItemsForSelectedMetric();
                    if (topItems.isEmpty) {
                      final emptyMessage = _topItemsMetric == 'Profit %'
                          ? 'Profit data is unavailable'
                          : 'No ${_topItemsMetric.startsWith('Purchased') ? 'purchases' : 'sales'} in this period';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          emptyMessage,
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final item in topItems.take(5))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.key,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Text(
                                  _topItemsMetric == 'Sold by value'
                                      ? '₹ ${_compactValue(item.value)}'
                                      : '${item.value.toStringAsFixed(0)} ${widget.store.items.where((stockItem) => stockItem.name == item.key).firstOrNull?.unit ?? 'pcs'}',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: LedgerColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              children: [
                _sectionTitle(
                  'Top categories · by profit %',
                  onViewAll: () => _tabController.animateTo(3),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No categories in this period',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: LedgerColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                _sectionTitle('Quick actions'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _quickAction('Add item', Icons.add_box_outlined, _addItem),
                    _quickAction(
                      'Quotation',
                      Icons.description_outlined,
                      () => showDemoMessage(
                        context,
                        'Quotation action selected.',
                      ),
                    ),
                    _quickAction(
                      'Sales order',
                      Icons.outbox_outlined,
                      () => showDemoMessage(context, 'Sales order selected.'),
                    ),
                    _quickAction(
                      'Purchase order',
                      Icons.move_to_inbox_outlined,
                      () =>
                          showDemoMessage(context, 'Purchase order selected.'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _listTab() {
    final items = _matchingItems().where(_matchesStockFilter).toList()
      ..sort(
        (first, second) =>
            first.quantity.compareTo(second.quantity) *
            (sortDescending ? -1 : 1),
      );
    return Container(
      color: LedgerColors.surface,
      child: Column(
        children: [
          Container(
            color: LedgerColors.surfaceInfo,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: const Row(
              children: [
                Icon(Icons.storefront_outlined, color: LedgerColors.blueAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Get items from IndiaMART',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
                Icon(Icons.chevron_right, color: ink),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _stockFilters.length + 1,
              separatorBuilder: (context, index) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return IconButton(
                    tooltip: 'Sort by quantity',
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        setState(() => sortDescending = !sortDescending),
                    icon: Icon(
                      sortDescending
                          ? Icons.swap_vert
                          : Icons.swap_vert_circle_outlined,
                      color: LedgerColors.positiveAccent,
                    ),
                  );
                }
                final filter = _stockFilters[index - 1];
                final count = _matchingItems()
                    .where((item) => _matchesStockFilter(item, filter))
                    .length;
                final label = filter == 'All' ? filter : '$filter $count';
                return ChoiceChip(
                  label: Text(label),
                  selected: stockFilter == filter,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => stockFilter = filter),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'No items found',
                      style: TextStyle(color: muted),
                    ),
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, indent: 16),
                    itemBuilder: (context, index) => _itemRow(items[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(ItemRecord item) {
    final quantityColor = item.quantity < 0
        ? LedgerColors.errorAccent
        : item.quantity <= 25
        ? LedgerColors.warning
        : muted;
    return InkWell(
      onTap: () => showDemoMessage(context, '${item.name} · ${item.code}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 11),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatRupees(item.quantity * item.rate),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(child: _itemDetail('HSN', item.code)),
                Expanded(
                  child: _itemDetail('Avg purchase', formatRupees(item.rate)),
                ),
                Expanded(child: _itemDetail('Sold value', '0')),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: LedgerColors.borderStrong),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                    style: TextStyle(fontSize: 10, color: quantityColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemDetail(String label, String value) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    ),
  );

  Widget _groupTab({bool showPrimary = false}) {
    final totals = <String, double>{};
    for (final item in _matchingItems()) {
      totals.update(
        item.category,
        (value) => value + item.quantity * item.rate,
        ifAbsent: () => item.quantity * item.rate,
      );
    }
    final entries = totals.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));
    final total = entries.fold<double>(0, (sum, entry) => sum + entry.value);
    return Container(
      color: LedgerColors.surface,
      child: Column(
        children: [
          Expanded(
            child: entries.isEmpty
                ? const Center(child: Text('No matching records'))
                : ListView.separated(
                    itemCount: entries.length + (showPrimary ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, indent: 12, endIndent: 12),
                    itemBuilder: (context, index) {
                      if (showPrimary && index == 0) {
                        return ListTile(
                          title: const Text('Primary'),
                          trailing: Text(
                            formatRupees(total),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        );
                      }
                      final entry = entries[index - (showPrimary ? 1 : 0)];
                      return ListTile(
                        title: Text(entry.key),
                        trailing: Text(
                          formatRupees(entry.value),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        onTap: () => setState(() => query = entry.key),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _godownTab() => const ColoredBox(color: LedgerColors.surfacePanel);

  Widget _metricGrid(List<(String, String)> metrics) => Column(
    children: [
      for (var start = 0; start < metrics.length; start += 3)
        Row(
          children: [
            for (var offset = 0; offset < 3; offset++)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      right: offset < 2
                          ? const BorderSide(color: LedgerColors.divider)
                          : BorderSide.none,
                      bottom: start == 0
                          ? const BorderSide(color: LedgerColors.divider)
                          : BorderSide.none,
                    ),
                  ),
                  child: start + offset < metrics.length
                      ? _metric(
                          metrics[start + offset].$1,
                          metrics[start + offset].$2,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
          ],
        ),
    ],
  );

  Widget _metric(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14)),
      ],
    ),
  );

  Widget _sectionTitle(String title, {VoidCallback? onViewAll}) => Row(
    children: [
      Expanded(
        child: Text(title, style: const TextStyle(color: muted, fontSize: 14)),
      ),
      if (onViewAll != null)
        TextButton(
          onPressed: onViewAll,
          style: TextButton.styleFrom(
            foregroundColor: LedgerColors.positiveAccent,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('View all'),
        ),
    ],
  );

  Widget _quickAction(String title, IconData icon, VoidCallback onTap) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Icon(icon, size: 22, color: LedgerColors.iconMuted),
                const SizedBox(height: 5),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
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

  Future<void> _addItem() async {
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
              final amount = double.tryParse(quantity.text);
              final price = double.tryParse(rate.text);
              if (name.text.trim().isNotEmpty &&
                  amount != null &&
                  price != null &&
                  amount >= 0 &&
                  price >= 0) {
                Navigator.pop(dialogContext, (name.text.trim(), amount, price));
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
    if (result == null) return;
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
    if (mounted) showDemoMessage(context, 'Inventory item added to demo data.');
  }
}

class _StockMovementRow extends StatelessWidget {
  const _StockMovementRow({
    required this.item,
    required this.start,
    required this.bought,
    required this.sold,
  });

  final ItemRecord item;
  final double start;
  final double bought;
  final double sold;

  String _formatQuantity(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  Widget _movementValue(String label, String value, {bool alignEnd = false}) =>
      Expanded(
        child: Column(
          crossAxisAlignment: alignEnd
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontSize: 13)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _movementValue('Start', _formatQuantity(start)),
            _movementValue('Bought', _formatQuantity(bought)),
            _movementValue('Sold', _formatQuantity(sold)),
            _movementValue(
              'Now',
              '${_formatQuantity(item.quantity)} ${item.unit == 'pcs' ? 'Nos' : item.unit}',
              alignEnd: true,
            ),
          ],
        ),
      ],
    ),
  );
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? LedgerColors.positiveSurfaceStrong : Colors.white,
          border: Border.all(
            color: selected
                ? LedgerColors.positiveSurfaceStrong
                : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? brandGreen : muted,
              fontSize: 10,
            ),
          ),
        ),
      ),
    ),
  );
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: switch (label) {
          'Week' => 50,
          'Month' => 53,
          'Qtr' => 40,
          _ => 47,
        },
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? LedgerColors.positiveSurfaceStrong : Colors.white,
          border: Border.all(
            color: selected
                ? LedgerColors.positiveSurfaceStrong
                : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? brandGreen : muted, fontSize: 10),
        ),
      ),
    ),
  );
}

class InventoryAlertsScreen extends StatelessWidget {
  const InventoryAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Alerts')),
    body: const Center(
      child: Text(
        'No stock alerts configured yet.',
        style: TextStyle(color: muted, fontSize: 13),
      ),
    ),
  );
}

class InventoryQrScanner extends StatefulWidget {
  const InventoryQrScanner({super.key});

  @override
  State<InventoryQrScanner> createState() => _InventoryQrScannerState();
}

class _InventoryQrScannerState extends State<InventoryQrScanner> {
  String? scannedValue;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan QR code')),
    body: Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          errorBuilder: (context, error) => ColoredBox(
            color: Colors.black87,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Camera unavailable (${error.errorCode.name}).',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          onDetect: (capture) {
            if (scannedValue != null || capture.barcodes.isEmpty) return;
            final value = capture.barcodes.first.rawValue;
            if (value != null && value.isNotEmpty) {
              setState(() => scannedValue = value);
            }
          },
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: LedgerColors.primary, width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 28,
          child: Card(
            color: LedgerColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                scannedValue == null
                    ? 'Place a QR code inside the frame to scan.'
                    : 'Scanned: $scannedValue',
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        if (scannedValue != null)
          Positioned(
            left: 24,
            right: 24,
            bottom: 92,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(scannedValue),
              child: const Text('Done'),
            ),
          ),
      ],
    ),
  );
}

class InventoryPdfPreviewScreen extends StatelessWidget {
  const InventoryPdfPreviewScreen({
    required this.company,
    required this.items,
    super.key,
  });

  final String company;
  final List<ItemRecord> items;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Items')),
    body: PdfPreview(
      pdfFileName: 'stock-items.pdf',
      canChangeOrientation: false,
      canChangePageFormat: false,
      build: (format) => _buildPdf(format),
    ),
  );

  Future<Uint8List> _buildPdf(PdfPageFormat format) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  company.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(DateTime.now().toIso8601String().substring(0, 10)),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Stock Items',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: const ['Item', 'Code', 'Category', 'Quantity', 'Rate'],
            data: [
              for (final item in items)
                [
                  item.name,
                  item.code,
                  item.category,
                  '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                  item.rate.toStringAsFixed(2),
                ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
            ),
            cellStyle: const pw.TextStyle(fontSize: 8),
            border: pw.TableBorder.all(color: PdfColors.grey600, width: .5),
          ),
        ],
      ),
    );
    return document.save();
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
