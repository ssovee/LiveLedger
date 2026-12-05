import 'package:flutter/material.dart';

import '../../widgets/app_card.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/common_search_screen.dart';
import '../../widgets/screen_components.dart';
import 'report_analysis_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({this.store, super.key});

  final DemoStore? store;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int selectedCategoryIndex = 0;
  final favorites = <String>[
    'My Vouchers',
    'Ledger Report',
    'Balance Sheet',
    'Day Book',
  ];
  final categories = const <_ReportCategory>[
    _ReportCategory('Favourites', Icons.star_border_rounded, []),
    _ReportCategory('Accounting Reports', Icons.receipt_long_outlined, [
      'Day Book',
      'Expenses',
      'Inactive Customers',
      'Inactive Items',
      'Ledger Report',
      'Sales Register',
      'Purchase Register',
      'Expense Summary',
      'GST Sales Summary',
      'GST Purchase Summary',
      'GSTR-1',
      'GSTR-3B',
      'E-Invoice Register',
      'E-Way Bill Register',
      'Quotation Register',
      'Sales Order Pending',
      'Purchase Order Pending',
      'Delivery Note Register',
      'Receipt Note Register',
      'Credit Note Register',
      'Debit Note Register',
    ]),
    _ReportCategory('My Entries', Icons.fact_check_outlined, [
      'My Vouchers',
      'My Quotation',
      'My Parties',
      'My Stock Items',
      'My eWay Bills',
      'My eInvoices',
      'Tracking Report',
      'Data Entry',
    ]),
    _ReportCategory('Financial Reports', Icons.query_stats_outlined, [
      'Balance Sheet',
      'Profit & Loss',
      'Trial Balance',
      'Receivables',
      'Payables',
      'Cash Flow',
      'Ledger',
      'Cash Book',
      'Bank Book',
      'Group Summary',
      'Receivables Aging',
      'Payables Aging',
    ]),
    _ReportCategory('Top Reports', Icons.assignment_turned_in_outlined, [
      'Top Customer',
      'Top Suppliers',
      'Items Sold By Value',
      'Items Purchased By Value',
      'Items Sold By Qty',
      'Items Purchased By Qty',
      'Top Selling Items',
      'Sales by Party',
    ]),
    _ReportCategory('Sales Overview', Icons.summarize_outlined, [
      'By Month',
      'By Bills',
      'By Ledger',
      'By Stock Item',
      'By Voucher Type',
      'By Ledger Group',
      'By Stock Group',
      'By Stock Category',
    ]),
    _ReportCategory('Stock Reports', Icons.inventory_2_outlined, [
      'In Stock',
      'Not In Stock',
      'Negative Stock',
      'Stock Groups',
      'Stock Category',
      'Stock Summary',
      'Godown-wise Stock',
      'Batch-wise Stock',
      'Item Movement',
      'Physical Stock Variance',
      'Stock Reorder List',
    ]),
  ];
  final reports = const [
    ReportRecord(
      'Balance Sheet',
      'Assets, liabilities and capital',
      Icons.pie_chart_outline,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'Day Book',
      'All transactions by date',
      Icons.menu_book_outlined,
      LedgerColors.reportAmber,
    ),
    ReportRecord(
      'Expenses',
      'Expense heads and totals',
      Icons.money_off_csred_outlined,
      LedgerColors.reportCoral,
    ),
    ReportRecord(
      'Profit & Loss',
      'Income and expense summary',
      Icons.account_balance_wallet_outlined,
      brandGreen,
    ),
    ReportRecord(
      'Inactive Customers',
      'Customers without recent sales',
      Icons.person_off_outlined,
      LedgerColors.reportPurple,
    ),
    ReportRecord(
      'Inactive Items',
      'Items without recent transactions',
      Icons.inventory_2_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Tracking Report',
      'Track stock and voucher movements',
      Icons.timeline_outlined,
      brandGreen,
    ),
    ReportRecord(
      'Trial Balance',
      'Ledger balances and totals',
      Icons.balance_outlined,
      LedgerColors.reportPurple,
    ),
    ReportRecord(
      'Stock Summary',
      'Quantity and value by item',
      Icons.inventory_2_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Sales Register',
      'Sales vouchers and taxes',
      Icons.point_of_sale_outlined,
      LedgerColors.reportCoral,
    ),
    ReportRecord(
      'Receivables',
      'Party-wise amounts due',
      Icons.call_received,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Payables',
      'Supplier balances due',
      Icons.call_made,
      LedgerColors.reportPink,
    ),
    ReportRecord(
      'Cash Flow',
      'Cash and bank movements',
      Icons.currency_rupee,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'Ledger',
      'Account activity and balance',
      Icons.menu_book,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'Cash Book',
      'Cash receipts and payments',
      Icons.payments_outlined,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'Bank Book',
      'Bank transactions and balances',
      Icons.account_balance_outlined,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'Group Summary',
      'Balances grouped by account',
      Icons.account_tree_outlined,
      LedgerColors.reportPurple,
    ),
    ReportRecord(
      'Godown-wise Stock',
      'Item quantities by location',
      Icons.warehouse_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Batch-wise Stock',
      'Lots, batches and expiry',
      Icons.qr_code_2,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Item Movement',
      'Inward and outward quantity',
      Icons.swap_horiz,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Physical Stock Variance',
      'Count differences by item',
      Icons.fact_check_outlined,
      LedgerColors.reportCoral,
    ),
    ReportRecord(
      'Purchase Register',
      'Purchases, suppliers and GST',
      Icons.shopping_bag_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'Receivables Aging',
      'Customer dues by age',
      Icons.schedule,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Payables Aging',
      'Supplier dues by age',
      Icons.schedule_outlined,
      LedgerColors.reportPink,
    ),
    ReportRecord(
      'Expense Summary',
      'Expense heads and totals',
      Icons.money_off_csred_outlined,
      LedgerColors.reportCoral,
    ),
    ReportRecord(
      'GST Sales Summary',
      'Taxable sales and tax',
      Icons.receipt_long_outlined,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'GST Purchase Summary',
      'Input tax and purchases',
      Icons.receipt_outlined,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'GSTR-1',
      'Outward supply summary',
      Icons.description_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'GSTR-3B',
      'Monthly GST summary',
      Icons.description,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'E-Invoice Register',
      'IRNs and invoice status',
      Icons.qr_code_2,
      LedgerColors.reportPurpleAlt,
    ),
    ReportRecord(
      'E-Way Bill Register',
      'Transport documents',
      Icons.local_shipping_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'Quotation Register',
      'Quotes sent to customers',
      Icons.request_quote_outlined,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Sales Order Pending',
      'Orders awaiting delivery',
      Icons.pending_actions,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Purchase Order Pending',
      'Orders awaiting receipt',
      Icons.shopping_cart_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'Delivery Note Register',
      'Goods delivered to parties',
      Icons.local_shipping,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Receipt Note Register',
      'Goods received from suppliers',
      Icons.inventory_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Credit Note Register',
      'Sales returns and credits',
      Icons.assignment_return_outlined,
      LedgerColors.reportPink,
    ),
    ReportRecord(
      'Debit Note Register',
      'Purchase returns and debits',
      Icons.assignment_return,
      LedgerColors.reportPink,
    ),
    ReportRecord(
      'Top Selling Items',
      'Items ranked by sales',
      Icons.trending_up,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'Sales by Party',
      'Party-wise sales comparison',
      Icons.people_outline,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Stock Reorder List',
      'Items below minimum levels',
      Icons.warning_amber_outlined,
      LedgerColors.reportCoral,
    ),
    ReportRecord(
      'My Vouchers',
      'Your saved and recent vouchers',
      Icons.receipt_long_outlined,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Ledger Report',
      'Ledger balances and transactions',
      Icons.menu_book_outlined,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'My Quotation',
      'Your quotations',
      Icons.request_quote_outlined,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'My Parties',
      'Your customer and supplier accounts',
      Icons.people_outline,
      LedgerColors.reportPurple,
    ),
    ReportRecord(
      'My Stock Items',
      'Your inventory items',
      Icons.inventory_2_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'My eWay Bills',
      'Your e-way bill records',
      Icons.local_shipping_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'My eInvoices',
      'Your e-invoice records',
      Icons.description_outlined,
      LedgerColors.reportPurpleAlt,
    ),
    ReportRecord(
      'Data Entry',
      'Recent data entry activity',
      Icons.edit_note_outlined,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'Top Customer',
      'Customers ranked by sales',
      Icons.people_outline,
      LedgerColors.reportBlueAlt,
    ),
    ReportRecord(
      'Top Suppliers',
      'Suppliers ranked by purchases',
      Icons.storefront_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'Items Sold By Value',
      'Items ranked by sales value',
      Icons.trending_up,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'Items Purchased By Value',
      'Items ranked by purchase value',
      Icons.shopping_bag_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'Items Sold By Qty',
      'Items ranked by quantity sold',
      Icons.bar_chart_outlined,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'Items Purchased By Qty',
      'Items ranked by quantity purchased',
      Icons.bar_chart_outlined,
      LedgerColors.reportOrange,
    ),
    ReportRecord(
      'By Month',
      'Sales grouped by month',
      Icons.calendar_month_outlined,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'By Bills',
      'Sales grouped by bill',
      Icons.receipt_long_outlined,
      LedgerColors.reportGreen,
    ),
    ReportRecord(
      'By Ledger',
      'Sales grouped by ledger',
      Icons.menu_book_outlined,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'By Stock Item',
      'Sales grouped by stock item',
      Icons.inventory_2_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'By Voucher Type',
      'Sales grouped by voucher type',
      Icons.receipt_outlined,
      LedgerColors.reportBlue,
    ),
    ReportRecord(
      'By Ledger Group',
      'Sales grouped by ledger group',
      Icons.account_tree_outlined,
      LedgerColors.reportPurple,
    ),
    ReportRecord(
      'By Stock Group',
      'Sales grouped by stock group',
      Icons.inventory_2_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'By Stock Category',
      'Sales grouped by stock category',
      Icons.category_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'In Stock',
      'Items currently available',
      Icons.inventory_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Not In Stock',
      'Items with no current balance',
      Icons.inventory_2_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Negative Stock',
      'Items with negative quantity',
      Icons.warning_amber_outlined,
      LedgerColors.reportCoral,
    ),
    ReportRecord(
      'Stock Groups',
      'Inventory grouped by stock group',
      Icons.account_tree_outlined,
      LedgerColors.reportTeal,
    ),
    ReportRecord(
      'Stock Category',
      'Inventory grouped by category',
      Icons.category_outlined,
      LedgerColors.reportTeal,
    ),
  ];

  void _openSearch() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ReportSearchScreen(reports: reports),
    ),
  );

  void _openAnalysis() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ReportAnalysisScreen(
        store: widget.store,
        onSearch: _openSearch,
        onOpenReport: (name) => _showReport(context, name),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final category = categories[selectedCategoryIndex];
    final filteredReports = category.name == 'Favourites'
        ? favorites
              .map(
                (name) => reports.firstWhere((report) => report.name == name),
              )
              .toList()
        : reports
              .where((report) => category.reportNames.contains(report.name))
              .toList();

    return Container(
      color: LedgerColors.surface,
      child: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: (MediaQuery.sizeOf(context).width * .28).clamp(
                      100.0,
                      136.0,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: LedgerColors.divider),
                        ),
                      ),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: categories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _buildCategoryTile(index),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: filteredReports.isEmpty
                          ? const Center(
                              child: Text(
                                'No reports found',
                                style: TextStyle(color: muted),
                              ),
                            )
                          : Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: LedgerColors.border,
                                  ),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: filteredReports.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: LedgerColors.dividerSoft,
                                      ),
                                  itemBuilder: (context, index) {
                                    final report = filteredReports[index];
                                    final isFavorite = favorites.contains(
                                      report.name,
                                    );
                                    return SizedBox(
                                      height: 50,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          border:
                                              index ==
                                                  filteredReports.length - 1
                                              ? const Border(
                                                  bottom: BorderSide(
                                                    color: LedgerColors
                                                        .dividerSoft,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        child: InkWell(
                                          onTap: () =>
                                              _showReport(context, report.name),
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 46,
                                                child: IconButton(
                                                  tooltip: isFavorite
                                                      ? 'Remove from favourites'
                                                      : 'Add to favourites',
                                                  onPressed: () => setState(() {
                                                    if (isFavorite) {
                                                      favorites.remove(
                                                        report.name,
                                                      );
                                                    } else {
                                                      favorites.add(
                                                        report.name,
                                                      );
                                                    }
                                                  }),
                                                  icon: Icon(
                                                    isFavorite
                                                        ? Icons.star_rounded
                                                        : Icons
                                                              .star_border_rounded,
                                                    size: 20,
                                                    color: isFavorite
                                                        ? LedgerColors
                                                              .warningStrong
                                                        : muted,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  report.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                ),
                                                child: Icon(
                                                  Icons.chevron_right,
                                                  size: 19,
                                                  color: muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Container(
    height: 58,
    padding: const EdgeInsets.only(left: 20, right: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: LedgerColors.divider)),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Reports',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        TextButton.icon(
          onPressed: _openAnalysis,
          style: TextButton.styleFrom(
            foregroundColor: LedgerColors.positiveAccent,
            backgroundColor: LedgerColors.positiveSurfaceAction,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 34),
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.bar_chart, size: 16),
          label: const Text('Analysis'),
        ),
        IconButton(
          tooltip: 'Search reports',
          onPressed: _openSearch,
          icon: const Icon(Icons.search, size: 23),
        ),
      ],
    ),
  );

  Widget _buildCategoryTile(int index) {
    final category = categories[index];
    final selected = selectedCategoryIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: () => setState(() => selectedCategoryIndex = index),
        child: Container(
          height: 118,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? LedgerColors.positiveSurfaceStrong : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? LedgerColors.surface : LedgerColors.positiveSurfaceSubtle,
                  shape: BoxShape.circle,
                ),
                child: Icon(category.icon, size: 23, color: ink),
              ),
              const SizedBox(height: 7),
              Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReport(BuildContext context, String name) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => ReportDetailScreen(name: name)),
  );
}

class ReportRecord {
  const ReportRecord(this.name, this.description, this.icon, this.color);
  final String name, description;
  final IconData icon;
  final Color color;
}

class _ReportCategory {
  const _ReportCategory(this.name, this.icon, this.reportNames);

  final String name;
  final IconData icon;
  final List<String> reportNames;
}

class ReportSearchScreen extends StatefulWidget {
  const ReportSearchScreen({required this.reports, super.key});

  final List<ReportRecord> reports;

  @override
  State<ReportSearchScreen> createState() => _ReportSearchScreenState();
}

class _ReportSearchScreenState extends State<ReportSearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? const <ReportRecord>[]
        : widget.reports
              .where((report) => report.name.toLowerCase().contains(query))
              .toList();

    return Scaffold(
      body: CommonSearchScreen(
        controller: _searchController,
        hintText: 'Search reports',
        onBack: () => Navigator.of(context).maybePop(),
        onChanged: (value) => setState(() => _query = value),
        results: _query.trim().isEmpty
            ? const Align(
                alignment: Alignment(0, -0.2),
                child: Text(
                  'Search for reports',
                  style: TextStyle(color: muted),
                ),
              )
            : filtered.isEmpty
            ? const Center(
                child: Text(
                  'No matching reports',
                  style: TextStyle(color: muted),
                ),
              )
            : ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1, indent: 58, endIndent: 12),
                itemBuilder: (context, index) {
                  final report = filtered[index];
                  return ListTile(
                    leading: Icon(report.icon, color: brandGreen),
                    title: Text(report.name),
                    subtitle: Text(
                      report.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => ReportDetailScreen(name: report.name),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({required this.name, super.key});
  final String name;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(name)),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.calendar_month, color: brandGreen),
                const SizedBox(width: 10),
                const Expanded(child: Text('1 Jun 2026 – 30 Jun 2026')),
                TextButton(
                  onPressed: () =>
                      showDemoMessage(context, 'Date picker is demo-only.'),
                  child: const Text('Change'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: muted)),
                const SizedBox(height: 6),
                const Text(
                  '₹ 3,24,360',
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Demo figures · Connect your accounting service for live results',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const SectionTitle(title: 'Summary'),
        const SizedBox(height: 8),
        const AppCard(
          child: Column(
            children: [
              ReportRow(label: 'Sales accounts', value: '₹ 8,42,600'),
              Divider(height: 1, indent: 16, endIndent: 16),
              ReportRow(label: 'Purchase accounts', value: '₹ 5,18,240'),
              Divider(height: 1, indent: 16, endIndent: 16),
              ReportRow(label: 'Expenses', value: '₹ 74,800'),
              Divider(height: 1, indent: 16, endIndent: 16),
              ReportRow(label: 'Net result', value: '₹ 2,49,560', strong: true),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () =>
              showDemoMessage(context, 'Export is not connected in this demo.'),
          icon: const Icon(Icons.ios_share),
          label: const Text('Share or export report'),
        ),
      ],
    ),
  );
}

class ReportRow extends StatelessWidget {
  const ReportRow({
    required this.label,
    required this.value,
    this.strong = false,
    super.key,
  });
  final String label, value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
