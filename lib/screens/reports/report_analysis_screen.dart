import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';

class ReportAnalysisScreen extends StatefulWidget {
  const ReportAnalysisScreen({
    required this.onSearch,
    required this.onOpenReport,
    this.store,
    super.key,
  });

  final DemoStore? store;
  final VoidCallback onSearch;
  final ValueChanged<String> onOpenReport;

  @override
  State<ReportAnalysisScreen> createState() => _ReportAnalysisScreenState();
}

class _ReportAnalysisScreenState extends State<ReportAnalysisScreen> {
  static const _topics = [
    'Sales',
    'Receivables',
    'Balance Sheet',
    'Profit & Loss',
    'Expenses',
    'Parties',
    'Stock Items',
    'Payables',
    'Vouchers',
  ];

  int _financialYear = 2026;
  String _selectedTopic = 'Sales';
  String _stockView = 'Stocks';
  final _topicKeys = <String, GlobalKey>{
    for (final topic in _topics) topic: GlobalKey(),
  };
  final _sectionKeys = <String, GlobalKey>{
    for (final topic in _topics) topic: GlobalKey(),
  };

  double get _salesTotal {
    final store = widget.store;
    if (store == null) return 0;
    return store.vouchers
        .where((voucher) => voucher.type == 'Sales')
        .fold<double>(0, (total, voucher) => total + voucher.amount);
  }

  double get _receivables => widget.store?.receivableTotal ?? 0;
  double get _payables => widget.store?.payableTotal ?? 0;

  List<double> get _receivableAging => _agingFor('Sundry Debtors');

  double get _averageBillValue {
    final salesCount =
        widget.store?.vouchers
            .where((voucher) => voucher.type == 'Sales')
            .length ??
        0;
    return salesCount == 0 ? 0 : _salesTotal / salesCount;
  }

  double get _overdueTotal =>
      _receivableAging.skip(1).fold(0, (total, amount) => total + amount);

  List<double> get _payablesAging => _agingFor('Sundry Creditors');

  List<double> _agingFor(String group) {
    final parties = widget.store?.parties.where(
      (party) => party.group == group,
    );
    if (parties == null) return const [0, 0, 0, 0, 0];
    final buckets = [0.0, 0.0, 0.0, 0.0, 0.0];
    for (final party in parties) {
      final days =
          int.tryParse(RegExp(r'\d+').firstMatch(party.age)?.group(0) ?? '') ??
          0;
      final bucket = days <= 0
          ? 0
          : days <= 30
          ? 1
          : days <= 60
          ? 2
          : days <= 120
          ? 3
          : 4;
      buckets[bucket] += party.amount;
    }
    return buckets;
  }

  List<PartyRecord> get _topCustomers {
    final parties =
        widget.store?.parties
            .where((party) => party.group == 'Sundry Debtors')
            .toList() ??
        [];
    parties.sort((a, b) => b.amount.compareTo(a.amount));
    return parties.take(5).toList();
  }

  List<ItemRecord> get _topStockItems {
    final items = widget.store?.items.toList() ?? [];
    items.sort((a, b) => (b.quantity * b.rate).compareTo(a.quantity * a.rate));
    return items.take(5).toList();
  }

  double get _stockValue =>
      widget.store?.items.fold<double>(
        0,
        (total, item) => total + item.quantity * item.rate,
      ) ??
      0;

  double get _expensesTotal => _totalFor('Expense') + _totalFor('Expenses');
  double get _grossProfit => _salesTotal - _totalFor('Purchase');
  double get _netProfit => _grossProfit - _expensesTotal;
  double get _assetTotal => _stockValue + _receivables;

  void _selectTopic(String topic) {
    setState(() => _selectedTopic = topic);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chipContext = _topicKeys[topic]?.currentContext;
      if (chipContext != null) {
        unawaited(
          Scrollable.ensureVisible(
            chipContext,
            duration: const Duration(milliseconds: 250),
            alignment: 0.5,
            curve: Curves.easeInOut,
          ),
        );
      }
      final targetContext = _sectionKeys[topic]?.currentContext;
      if (targetContext == null) return;
      unawaited(
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 350),
          alignment: .05,
          curve: Curves.easeInOut,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: LedgerColors.surface,
    appBar: AppBar(
      leading: const BackButton(),
      titleSpacing: 0,
      title: const Text(
        'Reports',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      actions: [
        _HeaderIconButton(
          tooltip: 'Search reports',
          icon: Icons.search_rounded,
          onPressed: widget.onSearch,
        ),
        _HeaderIconButton(
          tooltip: 'Analysis',
          icon: Icons.bar_chart_rounded,
          onPressed: null,
          selected: true,
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                _buildDateRange(context),
                const SizedBox(height: 10),
                SizedBox(
                  height: 74,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _MetricCard(
                        label: 'Revenue',
                        value: _compactRupees(_salesTotal),
                      ),
                      _MetricCard(
                        label: 'Receivables',
                        value: _compactRupees(_receivables),
                      ),
                      _MetricCard(
                        label: 'Payable',
                        value: _compactRupees(_payables),
                      ),
                      _MetricCard(
                        label: 'Purchases',
                        value: _compactRupees(_totalFor('Purchase')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _PinnedWidgetDelegate(
            height: 96,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
              child: _buildReportShortcuts(),
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _PinnedWidgetDelegate(
            height: 52,
            child: Container(
              color: LedgerColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _topics.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final topic = _topics[index];
                    return ChoiceChip(
                      key: _topicKeys[topic],
                      label: Text(topic),
                      selected: topic == _selectedTopic,
                      showCheckmark: false,
                      selectedColor: LedgerColors.positiveTab,
                      backgroundColor: LedgerColors.surfaceNeutral,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        color: topic == _selectedTopic ? LedgerColors.surface : ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (_) => _selectTopic(topic),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                _buildSalesOverview(),
                _buildReceivablesOverview(),
                _buildBalanceSheetOverview(),
                _buildProfitLossOverview(),
                _buildExpensesOverview(),
                _buildPartiesOverview(),
                _buildStockItemsOverview(),
                _buildPayablesOverview(),
                _buildCreatedVouchers(),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  double _totalFor(String type) {
    final store = widget.store;
    if (store == null) return 0;
    return store.vouchers
        .where((voucher) => voucher.type == type)
        .fold<double>(0, (total, voucher) => total + voucher.amount);
  }

  Widget _buildDateRange(BuildContext context) {
    final nextYear = _financialYear + 1;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Previous financial year',
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() => _financialYear--),
          icon: const Icon(Icons.chevron_left),
        ),
        const Icon(Icons.calendar_month_outlined, size: 18, color: muted),
        const SizedBox(width: 6),
        Text(
          'Apr ${_financialYear % 100} - Mar ${nextYear % 100}',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        IconButton(
          tooltip: 'Next financial year',
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() => _financialYear++),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildReportShortcuts() => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: LedgerColors.surface,
      border: Border.all(color: LedgerColors.border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        _AnalysisShortcut(
          label: 'My Vouchers',
          icon: Icons.receipt_long_outlined,
          onTap: () => widget.onOpenReport('My Vouchers'),
        ),
        _AnalysisShortcut(
          label: 'Ledger Report',
          icon: Icons.menu_book_outlined,
          onTap: () => widget.onOpenReport('Ledger Report'),
        ),
        _AnalysisShortcut(
          label: 'Balance Sheet',
          icon: Icons.description_outlined,
          onTap: () => widget.onOpenReport('Balance Sheet'),
        ),
        _AnalysisShortcut(
          label: 'Day Book',
          icon: Icons.menu_book_outlined,
          onTap: () => widget.onOpenReport('Day Book'),
        ),
      ],
    ),
  );

  Widget _buildSalesOverview() => _AnalysisPanel(
    key: _sectionKeys['Sales'],
    title: 'Sales Overview',
    child: Column(
      children: [
        Row(
          children: [
            _StatTile(label: 'Total Sales', value: _compactRupees(_salesTotal)),
            const SizedBox(width: 6),
            _StatTile(
              label: 'Avg Bill Value',
              value: _compactRupees(_averageBillValue),
            ),
            const SizedBox(width: 6),
            const _StatTile(label: 'Repeat Customer', value: '61%'),
          ],
        ),
        const SizedBox(height: 12),
        const _MonthlySalesChart(),
        const Divider(height: 12),
        Row(
          children: [
            _AnalysisShortcut(
              label: 'Day Book',
              icon: Icons.menu_book_outlined,
              onTap: () => widget.onOpenReport('Day Book'),
            ),
            _AnalysisShortcut(
              label: 'Bill Wise',
              icon: Icons.receipt_long_outlined,
              onTap: () => widget.onOpenReport('By Bills'),
            ),
            _AnalysisShortcut(
              label: 'Item Wise',
              icon: Icons.inventory_2_outlined,
              onTap: () => widget.onOpenReport('By Stock Item'),
            ),
            _AnalysisShortcut(
              label: 'Ledger Report',
              icon: Icons.menu_book_outlined,
              onTap: () => widget.onOpenReport('Ledger Report'),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildReceivablesOverview() => _AnalysisPanel(
    key: _sectionKeys['Receivables'],
    title: 'Receivables',
    child: Column(
      children: [
        Row(
          children: [
            _StatTile(label: 'Total Due', value: _compactRupees(_receivables)),
            const SizedBox(width: 6),
            _StatTile(label: 'Overdue', value: _compactRupees(_overdueTotal)),
            const SizedBox(width: 6),
            _StatTile(
              label: 'Pending Invoices',
              value: _compactRupees(_receivables),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            SizedBox(
              width: 132,
              height: 132,
              child: CustomPaint(
                painter: _ReceivablesDonutPainter(values: _receivableAging),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  _LegendRow(
                    label: 'Not Due',
                    value: _compactRupees(_receivableAging[0]),
                    color: LedgerColors.chartCoral,
                  ),
                  _LegendRow(
                    label: '1-30 Days',
                    value: _compactRupees(_receivableAging[1]),
                    color: LedgerColors.chartBlueLight,
                  ),
                  _LegendRow(
                    label: '31-60 Days',
                    value: _compactRupees(_receivableAging[2]),
                    color: LedgerColors.chartYellow,
                  ),
                  _LegendRow(
                    label: '61-120 Days',
                    value: _compactRupees(_receivableAging[3]),
                    color: LedgerColors.positiveChart,
                  ),
                  _LegendRow(
                    label: '>120 Days',
                    value: _compactRupees(_receivableAging[4]),
                    color: LedgerColors.chartOrange,
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 12),
        Row(
          children: [
            _AgingBucket(label: 'All'),
            _AgingBucket(label: '0-30 Days'),
            _AgingBucket(label: '30-60 Days'),
            _AgingBucket(label: '60+ Days'),
          ],
        ),
      ],
    ),
  );

  Widget _buildBalanceSheetOverview() {
    final fixedAssets = _totalFor('Fixed Assets');
    final capitalAccount = math
        .max(0.0, _assetTotal - _payables - math.max(_netProfit, 0.0))
        .toDouble();
    return _AnalysisPanel(
      key: _sectionKeys['Balance Sheet'],
      title: 'Balance Sheet',
      action: _ExportActions(
        onExport: () => showDemoMessage(context, 'Export is demo-only.'),
      ),
      child: Column(
        children: [
          _BalanceSheetGroup(
            title: 'Assets',
            total: _ledgerRupees(_assetTotal),
            color: LedgerColors.balanceAssetSurface,
            rows: [
              ('Fixed Assets', _ledgerRupees(fixedAssets)),
              ('Current Assets', _ledgerRupees(_assetTotal - fixedAssets)),
            ],
          ),
          const SizedBox(height: 12),
          _BalanceSheetGroup(
            title: 'Liabilities',
            total: _ledgerRupees(_assetTotal),
            color: LedgerColors.warningSurfaceAlt,
            rows: [
              ('Capital Account', _ledgerRupees(capitalAccount)),
              ('Current Liabilities', _ledgerRupees(_payables)),
              ('Profit & Loss A/c', _ledgerRupees(_netProfit)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfitLossOverview() => _AnalysisPanel(
    key: _sectionKeys['Profit & Loss'],
    title: 'Profit & Loss',
    action: _ExportActions(
      onExport: () => showDemoMessage(context, 'Export is demo-only.'),
    ),
    child: Column(
      children: [
        Row(
          children: [
            _StatTile(label: 'Revenue', value: _compactRupees(_salesTotal)),
            const SizedBox(width: 6),
            _StatTile(
              label: 'Gross Profit',
              value: _compactRupees(_grossProfit),
            ),
            const SizedBox(width: 6),
            _StatTile(label: 'Nett Profit', value: _compactRupees(_netProfit)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: LedgerColors.divider),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Detailed Breakdown',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              _StatementRow(
                label: 'Sales Accounts (+)',
                value: _ledgerRupees(_salesTotal),
              ),
              _StatementRow(
                label: 'Direct Incomes (+)',
                value: _ledgerRupees(_totalFor('Direct Income')),
              ),
              _StatementRow(
                label: 'Opening Stock (-)',
                value: _ledgerRupees(0),
              ),
              _StatementRow(
                label: 'Purchase Accounts (-)',
                value: _ledgerRupees(_totalFor('Purchase')),
              ),
              _StatementRow(
                label: 'Less: Closing Stock (+)',
                value: _ledgerRupees(_stockValue),
              ),
              _StatementRow(
                label: 'Direct Expenses (-)',
                value: _ledgerRupees(_expensesTotal * .3),
              ),
              _StatementRow(
                label: 'Indirect Incomes (-)',
                value: _ledgerRupees(_totalFor('Indirect Income')),
              ),
              _StatementRow(
                label: 'Indirect Expenses (-)',
                value: _ledgerRupees(_expensesTotal * .7),
              ),
              _StatementRow(
                label: 'Nett Profit',
                value: _ledgerRupees(_netProfit),
                highlighted: true,
              ),
              _StatementRow(
                label: 'Gross Profit',
                value: _ledgerRupees(_grossProfit),
                highlighted: true,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildExpensesOverview() {
    final directExpenses = _expensesTotal * .14;
    final indirectExpenses = _expensesTotal - directExpenses;
    return _AnalysisPanel(
      key: _sectionKeys['Expenses'],
      title: 'Expenses',
      child: Column(
        children: [
          Row(
            children: [
              _StatTile(label: 'Total', value: _compactRupees(_expensesTotal)),
              const SizedBox(width: 6),
              _StatTile(label: 'Direct', value: _compactRupees(directExpenses)),
              const SizedBox(width: 6),
              _StatTile(
                label: 'Indirect',
                value: _compactRupees(indirectExpenses),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _MonthlySalesChart(
            scaleLabels: ['2L', '1L', '95K', '47K', '0'],
            monthLabels: ["Mar'27", "Feb'27", "Jan'27", "Dec'26"],
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ChartLegend(color: LedgerColors.positiveChart, label: 'Direct'),
              SizedBox(width: 18),
              _ChartLegend(color: LedgerColors.chartBlue, label: 'Indirect'),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              _AnalysisShortcut(
                label: 'Cash',
                icon: Icons.payments_outlined,
                onTap: () => widget.onOpenReport('Cash Book'),
              ),
              _AnalysisShortcut(
                label: 'Bank',
                icon: Icons.account_balance_outlined,
                onTap: () => widget.onOpenReport('Bank Book'),
              ),
              _AnalysisShortcut(
                label: 'Trial Balance',
                icon: Icons.account_balance_wallet_outlined,
                onTap: () => widget.onOpenReport('Trial Balance'),
              ),
              _AnalysisShortcut(
                label: 'Top Suppliers',
                icon: Icons.people_outline,
                onTap: () => widget.onOpenReport('Top Suppliers'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPartiesOverview() {
    final totalParties = widget.store?.parties.length ?? 0;
    final topCustomerTotal = _topCustomers.fold<double>(
      0,
      (total, party) => total + party.amount,
    );
    final maxAmount = _topCustomers.isEmpty ? 0.0 : _topCustomers.first.amount;
    return _AnalysisPanel(
      key: _sectionKeys['Parties'],
      title: 'Parties',
      child: Column(
        children: [
          Row(
            children: [
              _StatTile(label: 'Total Parties', value: '$totalParties'),
              const SizedBox(width: 6),
              _StatTile(
                label: 'Top 5 Customers',
                value: _compactRupees(topCustomerTotal),
              ),
              const SizedBox(width: 6),
              const _StatTile(label: 'Inactive Parties', value: '—'),
            ],
          ),
          const SizedBox(height: 10),
          for (final party in _topCustomers)
            _HorizontalBar(
              label: party.name,
              value: party.amount,
              maxValue: maxAmount,
            ),
          const Divider(height: 16),
          Row(
            children: [
              _AnalysisShortcut(
                label: 'Active',
                icon: Icons.person_outline,
                onTap: () => widget.onOpenReport('Sales by Party'),
              ),
              _AnalysisShortcut(
                label: 'Top Customers',
                icon: Icons.groups_outlined,
                onTap: () => widget.onOpenReport('Top Customer'),
              ),
              _AnalysisShortcut(
                label: 'Top Suppliers',
                icon: Icons.workspace_premium_outlined,
                onTap: () => widget.onOpenReport('Top Suppliers'),
              ),
              _AnalysisShortcut(
                label: 'Outstanding',
                icon: Icons.receipt_long_outlined,
                onTap: () => widget.onOpenReport('Receivables'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockItemsOverview() {
    final items = widget.store?.items ?? const <ItemRecord>[];
    final inStock = items.where((item) => item.quantity > 0).length;
    final outOfStock = items.where((item) => item.quantity == 0).length;
    final negativeStock = items.where((item) => item.quantity < 0).length;
    final maxValue = _topStockItems.isEmpty
        ? 0.0
        : _topStockItems.first.quantity * _topStockItems.first.rate;
    return _AnalysisPanel(
      key: _sectionKeys['Stock Items'],
      title: 'Stock Items',
      child: Column(
        children: [
          Row(
            children: [
              _StatTile(label: 'In Stock', value: '$inStock'),
              const SizedBox(width: 5),
              _StatTile(label: 'Not In Stock', value: '$outOfStock'),
              const SizedBox(width: 5),
              _StatTile(label: 'Negative', value: '$negativeStock'),
              const SizedBox(width: 5),
              _StatTile(label: 'Inactive', value: '0'),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Highest Sales',
                  style: TextStyle(color: muted, fontSize: 10),
                ),
                const SizedBox(width: 5),
                for (final view in [
                  'Stocks',
                  'Stock Groups',
                  'Stock Categories',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(view),
                      selected: _stockView == view,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        color: _stockView == view ? brandGreen : muted,
                        fontSize: 9,
                      ),
                      onSelected: (_) => setState(() => _stockView = view),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final item in _topStockItems)
            _HorizontalBar(
              label: item.name,
              value: item.quantity * item.rate,
              maxValue: maxValue,
            ),
          const Divider(height: 16),
          Row(
            children: [
              _AnalysisShortcut(
                label: 'Sold by Value',
                icon: Icons.sell_outlined,
                onTap: () => widget.onOpenReport('Items Sold By Value'),
              ),
              _AnalysisShortcut(
                label: 'Purchased by Value',
                icon: Icons.price_check_outlined,
                onTap: () => widget.onOpenReport('Items Purchased By Value'),
              ),
              _AnalysisShortcut(
                label: 'Sold by Qty',
                icon: Icons.inventory_outlined,
                onTap: () => widget.onOpenReport('Items Sold By Qty'),
              ),
              _AnalysisShortcut(
                label: 'Purchased by Qty',
                icon: Icons.shopping_cart_outlined,
                onTap: () => widget.onOpenReport('Items Purchased By Qty'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPayablesOverview() {
    final creditors =
        widget.store?.parties
            .where((party) => party.group == 'Sundry Creditors')
            .toList() ??
        [];
    return _AnalysisPanel(
      key: _sectionKeys['Payables'],
      title: 'Payables',
      child: Column(
        children: [
          Row(
            children: [
              _StatTile(
                label: 'Total Payable',
                value: _compactRupees(_payables),
              ),
              const SizedBox(width: 6),
              _StatTile(
                label: 'Due <30d',
                value: _compactRupees(_payablesAging[1]),
              ),
              const SizedBox(width: 6),
              _StatTile(label: 'Pending Bill', value: '${creditors.length}'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: CustomPaint(
                  painter: _ReceivablesDonutPainter(values: _payablesAging),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    _LegendRow(
                      label: 'Not Due',
                      value: _compactRupees(_payablesAging[0]),
                      color: LedgerColors.chartOrange,
                    ),
                    _LegendRow(
                      label: '1-30 Days',
                      value: _compactRupees(_payablesAging[1]),
                      color: LedgerColors.chartBlueLight,
                    ),
                    _LegendRow(
                      label: '31-60 Days',
                      value: _compactRupees(_payablesAging[2]),
                      color: LedgerColors.chartYellow,
                    ),
                    _LegendRow(
                      label: '61-120 Days',
                      value: _compactRupees(_payablesAging[3]),
                      color: LedgerColors.positiveChart,
                    ),
                    _LegendRow(
                      label: '>120 Days',
                      value: _compactRupees(_payablesAging[4]),
                      color: LedgerColors.chartOrange,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreatedVouchers() => _AnalysisPanel(
    key: _sectionKeys['Vouchers'],
    title: 'My Created Vouchers',
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'No vouchers created in this period',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ),
        Row(
          children: [
            _AnalysisShortcut(
              label: 'My Vouchers',
              icon: Icons.receipt_long_outlined,
              onTap: () => widget.onOpenReport('My Vouchers'),
            ),
            _AnalysisShortcut(
              label: 'My Quotation',
              icon: Icons.request_quote_outlined,
              onTap: () => widget.onOpenReport('My Quotation'),
            ),
            _AnalysisShortcut(
              label: 'My Parties',
              icon: Icons.people_outline,
              onTap: () => widget.onOpenReport('My Parties'),
            ),
            _AnalysisShortcut(
              label: 'My Stock Items',
              icon: Icons.inventory_2_outlined,
              onTap: () => widget.onOpenReport('My Stock Items'),
            ),
          ],
        ),
        Row(
          children: [
            _AnalysisShortcut(
              label: 'My eWays',
              icon: Icons.local_shipping_outlined,
              onTap: () => widget.onOpenReport('My eWay Bills'),
            ),
            _AnalysisShortcut(
              label: 'My eInvoices',
              icon: Icons.description_outlined,
              onTap: () => widget.onOpenReport('My eInvoices'),
            ),
            const Expanded(child: SizedBox()),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    ),
  );
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Material(
      color: selected ? LedgerColors.positiveSurfaceSelected : LedgerColors.surfaceIconButton,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        icon: Icon(icon, size: 20, color: selected ? brandGreen : muted),
      ),
    ),
  );
}

class _PinnedWidgetDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedWidgetDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => SizedBox.expand(
    child: Container(color: LedgerColors.surface, child: child),
  );

  @override
  bool shouldRebuild(covariant _PinnedWidgetDelegate oldDelegate) =>
      oldDelegate.height != height || oldDelegate.child != child;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    width: 116,
    margin: const EdgeInsets.only(right: 8),
    decoration: BoxDecoration(
      color: LedgerColors.surface,
      border: Border.all(color: LedgerColors.borderPanel),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ],
    ),
  );
}

class _AnalysisShortcut extends StatelessWidget {
  const _AnalysisShortcut({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
        child: Column(
          children: [
            Icon(icon, size: 24, color: LedgerColors.positiveBright),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, height: 1.2),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AnalysisPanel extends StatelessWidget {
  const _AnalysisPanel({
    required this.title,
    required this.child,
    this.action,
    super.key,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
    decoration: BoxDecoration(
      color: LedgerColors.surface,
      border: Border.all(color: LedgerColors.borderSoft),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ?action,
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      decoration: BoxDecoration(
        color: LedgerColors.surfacePanel,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    ),
  );
}

class _MonthlySalesChart extends StatelessWidget {
  const _MonthlySalesChart({
    this.scaleLabels = const ['20L', '15L', '10L', '5L', '0'],
    this.monthLabels = const [
      "Mar'27",
      "Feb'27",
      "Jan'27",
      "Dec'26",
      "Nov'26",
      "Oct'26",
    ],
  });

  final List<String> scaleLabels;
  final List<String> monthLabels;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 178,
    child: Row(
      children: [
        SizedBox(
          width: 28,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: scaleLabels.map(_AxisLabel.new).toList(),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              const Expanded(
                child: CustomPaint(
                  painter: _SalesChartPainter(),
                  child: SizedBox.expand(),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: monthLabels.map(_AxisLabel.new).toList(),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AxisLabel extends StatelessWidget {
  const _AxisLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(color: LedgerColors.chartLabel, fontSize: 8),
  );
}

class _SalesChartPainter extends CustomPainter {
  const _SalesChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = LedgerColors.chartGrid
      ..strokeWidth = 1;
    final marker = Paint()
      ..color = LedgerColors.positiveChartLine
      ..strokeWidth = 1.5;
    for (var index = 0; index < 5; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (var index = 0; index < 6; index++) {
      final x = size.width * (index + .5) / 6;
      canvas.drawLine(
        Offset(x, size.height - 2),
        Offset(x, size.height + 1),
        marker,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SalesChartPainter oldDelegate) => false;
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 9),
          ),
        ),
        Text(value, style: const TextStyle(fontSize: 9)),
      ],
    ),
  );
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: muted, fontSize: 10)),
    ],
  );
}

class _BalanceSheetGroup extends StatelessWidget {
  const _BalanceSheetGroup({
    required this.title,
    required this.total,
    required this.color,
    required this.rows,
  });

  final String title;
  final String total;
  final Color color;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: LedgerColors.borderPanel),
      borderRadius: BorderRadius.circular(10),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          color: color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 12)),
              ),
              Text(
                total,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        for (var index = 0; index < rows.length; index++)
          _BalanceSheetRow(
            label: rows[index].$1,
            value: rows[index].$2,
            showDivider: index < rows.length - 1,
          ),
      ],
    ),
  );
}

class _BalanceSheetRow extends StatelessWidget {
  const _BalanceSheetRow({
    required this.label,
    required this.value,
    required this.showDivider,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: showDivider
          ? const Border(bottom: BorderSide(color: LedgerColors.dividerStrong))
          : null,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ),
        Text(value, style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(width: 5),
        const Icon(Icons.chevron_right, size: 16, color: muted),
      ],
    ),
  );
}

class _StatementRow extends StatelessWidget {
  const _StatementRow({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    color: highlighted ? LedgerColors.surfaceInfo : LedgerColors.surface,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: highlighted ? ink : muted,
              fontSize: 12,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: ink,
            fontSize: 12,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        if (!highlighted)
          const Icon(Icons.chevron_right, size: 16, color: muted),
      ],
    ),
  );
}

class _ExportActions extends StatelessWidget {
  const _ExportActions({required this.onExport});

  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Export PDF',
        visualDensity: VisualDensity.compact,
        onPressed: onExport,
        icon: const Icon(
          Icons.picture_as_pdf_outlined,
          color: LedgerColors.errorAccent,
          size: 19,
        ),
      ),
      IconButton(
        tooltip: 'Export spreadsheet',
        visualDensity: VisualDensity.compact,
        onPressed: onExport,
        icon: const Icon(
          Icons.grid_on_outlined,
          color: LedgerColors.positive,
          size: 19,
        ),
      ),
    ],
  );
}

class _HorizontalBar extends StatelessWidget {
  const _HorizontalBar({
    required this.label,
    required this.value,
    required this.maxValue,
  });

  final String label;
  final double value;
  final double maxValue;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        SizedBox(
          width: 94,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: LedgerColors.mutedSoft, fontSize: 10),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final factor = maxValue <= 0 ? 0.0 : value / maxValue;
              return Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 18,
                  width: constraints.maxWidth * factor,
                  decoration: BoxDecoration(
                    color: LedgerColors.positiveMint,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: Text(
            _compactRupees(value),
            maxLines: 1,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 9),
          ),
        ),
      ],
    ),
  );
}

class _ReceivablesDonutPainter extends CustomPainter {
  const _ReceivablesDonutPainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const colors = [
      LedgerColors.chartOrange,
      LedgerColors.chartBlueLight,
      LedgerColors.chartYellow,
      LedgerColors.positiveChart,
      LedgerColors.chartOrange,
    ];
    final total = values.fold<double>(0, (sum, value) => sum + value);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.butt;
    var startAngle = -math.pi / 2;
    if (total == 0) {
      stroke.color = LedgerColors.chartStroke;
      canvas.drawArc(rect.deflate(12), 0, math.pi * 2, false, stroke);
      return;
    }
    for (var index = 0; index < values.length; index++) {
      final sweep = values[index] / total * math.pi * 2;
      stroke.color = colors[index];
      canvas.drawArc(rect.deflate(12), startAngle, sweep, false, stroke);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _ReceivablesDonutPainter oldDelegate) =>
      oldDelegate.values != values;
}

class _AgingBucket extends StatelessWidget {
  const _AgingBucket({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        const Icon(Icons.grid_view_rounded, size: 17, color: brandGreen),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, fontSize: 8),
        ),
      ],
    ),
  );
}

String _compactRupees(double value) {
  if (value >= 10000000) return '₹ ${(value / 10000000).toStringAsFixed(1)}Cr';
  if (value >= 100000) return '₹ ${(value / 100000).toStringAsFixed(1)}L';
  if (value >= 1000) return '₹ ${(value / 1000).toStringAsFixed(1)}K';
  return formatRupees(value);
}

String _ledgerRupees(double value) => '${formatRupees(value)}.00';
