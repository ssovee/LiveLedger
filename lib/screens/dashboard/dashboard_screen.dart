import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/api/tally_data_service.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../vouchers/voucher_form.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.store,
    required this.onNavigate,
    this.tallyDataService,
    super.key,
  });
  final DemoStore store;
  final ValueChanged<int> onNavigate;
  final TallyDataService? tallyDataService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _tallyTable = 'mst_ledger';
  static const _tallyPageSize = 5;
  static const _tallyCompanyId = '454d7fb1-bd2f-45de-a6e8-9868ca066ee2';

  List<TallyDataRecord> _tallyRecords = [];
  int _tallyTotal = 0;
  int _tallyPage = 0;
  String? _tallyError;
  String? _tallyResponseJson;
  bool _isLoadingTally = false;
  bool _isLoadingMoreTally = false;
  bool _hideSyncBanner = false;
  bool _showAllSummary = false;
  late int _selectedFinancialYearStart = _currentFinancialYearStart;

  int get _currentFinancialYearStart {
    final now = DateTime.now();
    return now.month >= 4 ? now.year : now.year - 1;
  }

  String _financialYearLabel(int startYear) {
    final start = (startYear % 100).toString().padLeft(2, '0');
    final end = ((startYear + 1) % 100).toString().padLeft(2, '0');
    return "Apr'$start - Mar'$end";
  }

  @override
  void initState() {
    super.initState();
    if (widget.tallyDataService != null) {
      unawaited(_loadTallyData(reset: true));
    }
  }

  Future<void> _loadTallyData({required bool reset}) async {
    final service = widget.tallyDataService;
    if (service == null || _isLoadingTally || _isLoadingMoreTally) return;

    final page = reset ? 1 : _tallyPage + 1;
    setState(() {
      _tallyError = null;
      if (reset) {
        _isLoadingTally = true;
        _tallyRecords = [];
        _tallyTotal = 0;
        _tallyPage = 0;
        _tallyResponseJson = null;
      } else {
        _isLoadingMoreTally = true;
      }
    });

    try {
      final result = await service.readTable(
        dataType: _tallyTable,
        page: page,
        limit: _tallyPageSize,
        companyId: _tallyCompanyId,
      );
      if (!mounted) return;
      setState(() {
        _tallyRecords = reset
            ? result.items
            : [..._tallyRecords, ...result.items];
        _tallyTotal = result.total;
        _tallyPage = result.page;
        _tallyResponseJson = result.responseJson;
      });
    } on TallyDataException catch (error) {
      if (!mounted) return;
      setState(() => _tallyError = error.message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingTally = false;
          _isLoadingMoreTally = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final sales = _voucherTotal('Sales');
    final purchases = _voucherTotal('Purchase');
    final receipts = _voucherTotal('Receipt');
    final payments = _voucherTotal('Payment');
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        if (!_hideSyncBanner) ...[
          _buildSyncBanner(),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 82,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _HomeShortcut(
                icon: Icons.receipt_long_outlined,
                label: 'Unsent\nVoucher',
                onTap: () => widget.onNavigate(1),
              ),
              _HomeShortcut(
                icon: Icons.mark_email_unread_outlined,
                label: 'Unread\nVoucher',
                onTap: () => widget.onNavigate(1),
              ),
              _HomeShortcut(
                icon: Icons.payments_outlined,
                label: 'Unpaid\nVoucher',
                onTap: () => widget.onNavigate(1),
              ),
              _HomeShortcut(
                icon: Icons.menu_book_outlined,
                label: 'Ledger\nReport',
                onTap: () => widget.onNavigate(3),
              ),
              _HomeShortcut(
                icon: Icons.bar_chart_outlined,
                label: 'Profit & Loss',
                onTap: () => widget.onNavigate(5),
              ),
              _HomeShortcut(
                icon: Icons.person_off_outlined,
                label: 'Inactive\nCustomers',
                onTap: () => widget.onNavigate(5),
              ),
              _HomeShortcut(
                icon: Icons.inventory_2_outlined,
                label: 'Inactive\nItems',
                onTap: () => widget.onNavigate(5),
              ),
              _HomeShortcut(
                icon: Icons.timeline_outlined,
                label: 'Tracking\nReport',
                onTap: () => widget.onNavigate(5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Summary',
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  ),
                  PopupMenuButton<int>(
                    tooltip: 'Select financial year',
                    position: PopupMenuPosition.under,
                    offset: const Offset(0, 4),
                    constraints: const BoxConstraints(minWidth: 132),
                    elevation: 4,
                    color: LedgerColors.surface,
                    surfaceTintColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (year) =>
                        setState(() => _selectedFinancialYearStart = year),
                    itemBuilder: (context) => [
                      for (final year in [
                        _currentFinancialYearStart,
                        _currentFinancialYearStart - 1,
                      ])
                        PopupMenuItem(
                          value: year,
                          height: 34,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _financialYearLabel(year),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                              if (year == _selectedFinancialYearStart)
                                const Icon(
                                  Icons.check,
                                  color: brandGreen,
                                  size: 15,
                                ),
                            ],
                          ),
                        ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: LedgerColors.borderStrong),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _financialYearLabel(_selectedFinancialYearStart),
                            style: const TextStyle(color: muted, fontSize: 10),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: muted,
                            size: 15,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Column(
                children: [
                  _SummaryRow(label: 'Sales', value: formatRupees(sales)),
                  _SummaryRow(
                    label: 'Receivables',
                    value: formatRupees(widget.store.receivableTotal),
                    action: 'Collect',
                    onAction: () => widget.onNavigate(2),
                  ),
                  _SummaryRow(
                    label: 'Purchase',
                    value: formatRupees(purchases),
                  ),
                  _SummaryRow(
                    label: 'Payable',
                    value: formatRupees(widget.store.payableTotal),
                  ),
                  _SummaryRow(label: 'Receipt', value: formatRupees(receipts)),
                  if (_showAllSummary) ...[
                    _SummaryRow(
                      label: 'Payment',
                      value: formatRupees(payments),
                    ),
                    _SummaryRow(label: 'Bank', value: formatRupees(0)),
                    _SummaryRow(label: 'Cash', value: formatRupees(0)),
                    _SummaryRow(
                      label: 'Credit Note',
                      value: formatRupees(_voucherTotal('Credit Note')),
                    ),
                    _SummaryRow(
                      label: 'Debit Note',
                      value: formatRupees(_voucherTotal('Debit Note')),
                    ),
                    _SummaryRow(
                      label: 'Delivery Note',
                      value: formatRupees(_voucherTotal('Delivery Note')),
                    ),
                    _SummaryRow(
                      label: 'Receipt Note',
                      value: formatRupees(_voucherTotal('Receipt Note')),
                    ),
                    _SummaryRow(
                      label: 'Sales Order',
                      value: formatRupees(_voucherTotal('Sales Order')),
                    ),
                    _SummaryRow(
                      label: 'Purchase Order',
                      value: formatRupees(_voucherTotal('Purchase Order')),
                    ),
                  ],
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showAllSummary = !_showAllSummary),
                    style: TextButton.styleFrom(
                      foregroundColor: brandGreen,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: Icon(
                      _showAllSummary
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 18,
                    ),
                    label: Text(_showAllSummary ? 'View Less' : 'View More'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildReportsSection(surface),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _HomeSectionTitle(
                title: 'Explore',
                action: 'View All',
                onAction: () => Scaffold.of(context).openDrawer(),
              ),
              const SizedBox(height: 5),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 6,
                mainAxisSpacing: 8,
                childAspectRatio: 1.15,
                children: [
                  _ExploreAction(
                    icon: Icons.receipt_long_outlined,
                    label: 'Sales Bill',
                    onTap: () =>
                        showVoucherForm(context, widget.store, type: 'Sales'),
                  ),
                  _ExploreAction(
                    icon: Icons.south_rounded,
                    label: 'Receipt',
                    onTap: () =>
                        showVoucherForm(context, widget.store, type: 'Receipt'),
                  ),
                  _ExploreAction(
                    icon: Icons.request_quote_outlined,
                    label: 'Quotation',
                    onTap: () => showVoucherForm(
                      context,
                      widget.store,
                      type: 'Quotation',
                    ),
                  ),
                  _ExploreAction(
                    icon: Icons.north_rounded,
                    label: 'Payment',
                    onTap: () =>
                        showVoucherForm(context, widget.store, type: 'Payment'),
                  ),
                  _ExploreAction(
                    icon: Icons.speed_outlined,
                    label: 'Credit Score',
                    onTap: () => showDemoMessage(
                      context,
                      'Credit score is not available in this demo.',
                    ),
                  ),
                  _ExploreAction(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Buy Now',
                    onTap: () => showDemoMessage(
                      context,
                      'Purchases can be created from the Vouchers tab.',
                    ),
                  ),
                  _ExploreAction(
                    icon: Icons.menu_book_outlined,
                    label: 'Journal',
                    onTap: () =>
                        showVoucherForm(context, widget.store, type: 'Journal'),
                  ),
                  _ExploreAction(
                    icon: Icons.local_shipping_outlined,
                    label: 'Sales Order',
                    onTap: () => showVoucherForm(
                      context,
                      widget.store,
                      type: 'Sales Order',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (widget.tallyDataService != null) ...[
          const SizedBox(height: 8),
          _buildTallyDataSection(),
        ],
      ],
    );
  }

  Widget _buildReportsSection(Color surface) {
    const firstRowShortcuts = <(String, int)>[
      ('My Vouchers', 1),
      ('Ledger Report', 3),
      ('Balance Sheet', 5),
      ('Day Book', 5),
      ('Expenses', 5),
      ('Profit & Loss', 5),
    ];
    const secondRowShortcuts = <(String, int)>[
      ('Top Customer', 5),
      ('Trial Balance', 5),
      ('Inactive Customers', 5),
      ('Inactive Items', 5),
      ('Tracking Report', 5),
      ('Data Entry', 1),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _HomeSectionTitle(
            title: 'Reports',
            action: 'View All',
            onAction: () => widget.onNavigate(5),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 82,
            key: const Key('dashboard-report-shortcuts'),
            child: SingleChildScrollView(
              key: const Key('dashboard-report-shortcuts-scroll'),
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (
                        var index = 0;
                        index < firstRowShortcuts.length;
                        index++
                      ) ...[
                        if (index > 0) const SizedBox(width: 6),
                        _ReportShortcut(
                          label: firstRowShortcuts[index].$1,
                          onTap: () =>
                              widget.onNavigate(firstRowShortcuts[index].$2),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (
                        var index = 0;
                        index < secondRowShortcuts.length;
                        index++
                      ) ...[
                        if (index > 0) const SizedBox(width: 6),
                        _ReportShortcut(
                          label: secondRowShortcuts[index].$1,
                          onTap: () =>
                              widget.onNavigate(secondRowShortcuts[index].$2),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncBanner() => Container(
    padding: const EdgeInsets.fromLTRB(11, 9, 6, 9),
    decoration: BoxDecoration(
      color: LedgerColors.warningSurface,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          color: LedgerColors.errorStrong,
          size: 19,
        ),
        const SizedBox(width: 7),
        const Expanded(
          child: Text(
            'Sync pending since 154 days',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(
          onPressed: () => showDemoMessage(
            context,
            'Sync help is not available in this demo.',
          ),
          style: TextButton.styleFrom(
            foregroundColor: LedgerColors.surface,
            backgroundColor: LedgerColors.errorAction,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 32),
            visualDensity: VisualDensity.compact,
          ),
          child: const Text('GET HELP', style: TextStyle(fontSize: 10)),
        ),
        IconButton(
          tooltip: 'Dismiss',
          onPressed: () => setState(() => _hideSyncBanner = true),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close, size: 16, color: muted),
        ),
      ],
    ),
  );

  double _voucherTotal(String type) => widget.store.vouchers
      .where((voucher) => voucher.type == type)
      .fold(0, (total, voucher) => total + voucher.amount);

  Widget _buildTallyDataSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Tally ledger data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Refresh Tally data',
            onPressed: _isLoadingTally || _isLoadingMoreTally
                ? null
                : () => unawaited(_loadTallyData(reset: true)),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      AppCard(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoadingTally && _tallyRecords.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_tallyError != null && _tallyRecords.isEmpty)
                _TallyDataMessage(
                  message: _tallyError!,
                  actionLabel: 'Try again',
                  onAction: () => unawaited(_loadTallyData(reset: true)),
                )
              else if (_tallyRecords.isEmpty)
                const _TallyDataMessage(
                  message: 'No Tally ledgers have been synced yet.',
                )
              else ...[
                Text(
                  'Showing ${_tallyRecords.length} of $_tallyTotal · $_tallyTable',
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                for (final record in _tallyRecords)
                  _TallyRecordTile(record: record),
                if (_tallyError != null) ...[
                  const SizedBox(height: 8),
                  _TallyDataMessage(
                    message: _tallyError!,
                    actionLabel: 'Retry',
                    onAction: () => unawaited(_loadTallyData(reset: false)),
                  ),
                ] else if (_tallyRecords.length < _tallyTotal) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _isLoadingMoreTally
                          ? null
                          : () => unawaited(_loadTallyData(reset: false)),
                      child: _isLoadingMoreTally
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Load more'),
                    ),
                  ),
                ],
              ],
              if (_tallyResponseJson != null) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 4),
                const Text(
                  'Latest API response · JSON',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 220,
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LedgerColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    key: const Key('tally-json-scrollbox'),
                    child: SelectableText(
                      _tallyResponseJson!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

class _TallyRecordTile extends StatelessWidget {
  const _TallyRecordTile({required this.record});

  final TallyDataRecord record;

  @override
  Widget build(BuildContext context) {
    final title = _displayTitle(record);
    final summary = record.data.entries
        .where((entry) => entry.value is String || entry.value is num)
        .take(3)
        .map((entry) => '${entry.key}: ${entry.value}')
        .join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.receipt_long_outlined, color: brandGreen),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        summary.isEmpty ? record.externalId : summary,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: muted),
      ),
    );
  }

  String _displayTitle(TallyDataRecord record) {
    for (final key in const [
      'voucher_number',
      'voucher_no',
      'number',
      'name',
    ]) {
      final value = record.data[key];
      if (value is String && value.isNotEmpty) return value;
      if (value is num) return value.toString();
    }
    return record.externalId;
  }
}

class _TallyDataMessage extends StatelessWidget {
  const _TallyDataMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(message, style: const TextStyle(color: muted, fontSize: 12)),
      if (actionLabel != null)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ),
    ],
  );
}

class _HomeShortcut extends StatelessWidget {
  const _HomeShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    width: 82,
    margin: const EdgeInsets.only(right: 7),
    child: Material(
      color: LedgerColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: brandGreen),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.action,
    this.onAction,
  });

  final String label;
  final String value;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 40),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: LedgerColors.divider)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        if (action != null) ...[
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: brandGreen,
              backgroundColor: LedgerColors.positiveSurface,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action!, style: const TextStyle(fontSize: 10)),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _HomeSectionTitle extends StatelessWidget {
  const _HomeSectionTitle({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Tooltip(
                    message: 'Open $title',
                    child: Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: LedgerColors.blueAccent,
            visualDensity: VisualDensity.compact,
          ),
          child: Text(action, style: const TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

class _ReportShortcut extends StatelessWidget {
  const _ReportShortcut({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onSurfaceVariant,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide(color: colors.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

class _ExploreAction extends StatelessWidget {
  const _ExploreAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 21, color: LedgerColors.iconMuted),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    ),
  );
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.title,
    required this.value,
    required this.delta,
    required this.icon,
    required this.tint,
    super.key,
  });
  final String title, value, delta;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: icon,
                radius: 15,
                backgroundColor: tint,
                iconColor: brandGreen,
                iconSize: 16,
              ),
              const Spacer(),
              const Icon(Icons.more_horiz, color: muted, size: 18),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 12, color: muted)),
          const SizedBox(height: 3),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            delta,
            style: TextStyle(
              fontSize: 10,
              color: delta.startsWith('+') ? brandGreen : muted,
            ),
          ),
        ],
      ),
    ),
  );
}

class TrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = LedgerColors.neutralSurfaceAlt
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = size.height * row / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    const points = [
      0.72,
      0.63,
      0.68,
      0.45,
      0.52,
      0.39,
      0.48,
      0.31,
      0.37,
      0.20,
      0.29,
      0.17,
    ];
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = Offset(
        size.width * i / (points.length - 1),
        size.height * points[i],
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [
            brandGreen.withValues(alpha: .20),
            brandGreen.withValues(alpha: .01),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = brandGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
