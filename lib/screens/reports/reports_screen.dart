import 'package:flutter/material.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../widgets/screen_components.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final search = TextEditingController();
  String query = '';
  final reports = const [
    ReportRecord(
      'Profit & Loss',
      'Income and expense summary',
      Icons.account_balance_wallet_outlined,
      brandGreen,
    ),
    ReportRecord(
      'Balance Sheet',
      'Assets, liabilities and capital',
      Icons.pie_chart_outline,
      Color(0xFF4B80D0),
    ),
    ReportRecord(
      'Day Book',
      'All transactions by date',
      Icons.menu_book_outlined,
      Color(0xFFDC9A32),
    ),
    ReportRecord(
      'Trial Balance',
      'Ledger balances and totals',
      Icons.balance_outlined,
      Color(0xFF8864CC),
    ),
    ReportRecord(
      'Stock Summary',
      'Quantity and value by item',
      Icons.inventory_2_outlined,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'Sales Register',
      'Sales vouchers and taxes',
      Icons.point_of_sale_outlined,
      Color(0xFFE27655),
    ),
    ReportRecord(
      'Receivables',
      'Party-wise amounts due',
      Icons.call_received,
      Color(0xFF427BCC),
    ),
    ReportRecord(
      'Payables',
      'Supplier balances due',
      Icons.call_made,
      Color(0xFFB66AC8),
    ),
    ReportRecord(
      'Cash Flow',
      'Cash and bank movements',
      Icons.currency_rupee,
      Color(0xFF4C9D72),
    ),
    ReportRecord(
      'Ledger',
      'Account activity and balance',
      Icons.menu_book,
      Color(0xFF4B80D0),
    ),
    ReportRecord(
      'Cash Book',
      'Cash receipts and payments',
      Icons.payments_outlined,
      Color(0xFF4C9D72),
    ),
    ReportRecord(
      'Bank Book',
      'Bank transactions and balances',
      Icons.account_balance_outlined,
      Color(0xFF4B80D0),
    ),
    ReportRecord(
      'Group Summary',
      'Balances grouped by account',
      Icons.account_tree_outlined,
      Color(0xFF8864CC),
    ),
    ReportRecord(
      'Godown-wise Stock',
      'Item quantities by location',
      Icons.warehouse_outlined,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'Batch-wise Stock',
      'Lots, batches and expiry',
      Icons.qr_code_2,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'Item Movement',
      'Inward and outward quantity',
      Icons.swap_horiz,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'Physical Stock Variance',
      'Count differences by item',
      Icons.fact_check_outlined,
      Color(0xFFE27655),
    ),
    ReportRecord(
      'Purchase Register',
      'Purchases, suppliers and GST',
      Icons.shopping_bag_outlined,
      Color(0xFFE29B2D),
    ),
    ReportRecord(
      'Receivables Aging',
      'Customer dues by age',
      Icons.schedule,
      Color(0xFF427BCC),
    ),
    ReportRecord(
      'Payables Aging',
      'Supplier dues by age',
      Icons.schedule_outlined,
      Color(0xFFB66AC8),
    ),
    ReportRecord(
      'Expense Summary',
      'Expense heads and totals',
      Icons.money_off_csred_outlined,
      Color(0xFFE27655),
    ),
    ReportRecord(
      'GST Sales Summary',
      'Taxable sales and tax',
      Icons.receipt_long_outlined,
      Color(0xFF4C9D72),
    ),
    ReportRecord(
      'GST Purchase Summary',
      'Input tax and purchases',
      Icons.receipt_outlined,
      Color(0xFF4B80D0),
    ),
    ReportRecord(
      'GSTR-1',
      'Outward supply summary',
      Icons.description_outlined,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'GSTR-3B',
      'Monthly GST summary',
      Icons.description,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'E-Invoice Register',
      'IRNs and invoice status',
      Icons.qr_code_2,
      Color(0xFF855BD1),
    ),
    ReportRecord(
      'E-Way Bill Register',
      'Transport documents',
      Icons.local_shipping_outlined,
      Color(0xFFE29B2D),
    ),
    ReportRecord(
      'Quotation Register',
      'Quotes sent to customers',
      Icons.request_quote_outlined,
      Color(0xFF427BCC),
    ),
    ReportRecord(
      'Sales Order Pending',
      'Orders awaiting delivery',
      Icons.pending_actions,
      Color(0xFF427BCC),
    ),
    ReportRecord(
      'Purchase Order Pending',
      'Orders awaiting receipt',
      Icons.shopping_cart_outlined,
      Color(0xFFE29B2D),
    ),
    ReportRecord(
      'Delivery Note Register',
      'Goods delivered to parties',
      Icons.local_shipping,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'Receipt Note Register',
      'Goods received from suppliers',
      Icons.inventory_outlined,
      Color(0xFF2E9E9A),
    ),
    ReportRecord(
      'Credit Note Register',
      'Sales returns and credits',
      Icons.assignment_return_outlined,
      Color(0xFFB66AC8),
    ),
    ReportRecord(
      'Debit Note Register',
      'Purchase returns and debits',
      Icons.assignment_return,
      Color(0xFFB66AC8),
    ),
    ReportRecord(
      'Inactive Customers',
      'Customers without recent sales',
      Icons.person_off_outlined,
      Color(0xFF8864CC),
    ),
    ReportRecord(
      'Top Selling Items',
      'Items ranked by sales',
      Icons.trending_up,
      Color(0xFF4C9D72),
    ),
    ReportRecord(
      'Sales by Party',
      'Party-wise sales comparison',
      Icons.people_outline,
      Color(0xFF427BCC),
    ),
    ReportRecord(
      'Stock Reorder List',
      'Items below minimum levels',
      Icons.warning_amber_outlined,
      Color(0xFFE27655),
    ),
  ];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = reports
        .where(
          (report) => report.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Reports',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Business insights from your books',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 16),
        AppSearchField(
          controller: search,
          hintText: 'Search reports',
          onChanged: (value) => setState(() => query = value),
        ),
        const SizedBox(height: 17),
        const Text(
          'POPULAR REPORTS',
          style: TextStyle(
            color: muted,
            letterSpacing: 1,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 11,
            mainAxisSpacing: 11,
            childAspectRatio: 1.22,
          ),
          itemBuilder: (context, index) {
            final report = filtered[index];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _showReport(context, report.name),
              child: AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIconBadge(
                        icon: report.icon,
                        backgroundColor: report.color.withValues(alpha: .12),
                        iconColor: report.color,
                      ),
                      const Spacer(),
                      Text(
                        report.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        report.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: muted),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 15),
        const DemoNotice(),
      ],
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
