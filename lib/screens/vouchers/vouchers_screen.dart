import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../features/advanced_features.dart';
import 'voucher_style.dart';
import '../parties/parties_screen.dart';

class VouchersScreen extends StatefulWidget {
  const VouchersScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<VouchersScreen> createState() => _VouchersScreenState();
}

class _VouchersScreenState extends State<VouchersScreen> {
  static const _categories = ['All', 'Sales', 'Purchase', 'Receipt', 'Payment'];
  static const _noteSuggestions = [
    'Payment received ✅',
    'Not picking call',
    'Will share tomorrow',
  ];
  static const _voucherPeriods = [
    'FY 26-27',
    "Jul'26",
    "Jun'26",
    "May'26",
    "Apr'26",
  ];
  static const _ledgerPeriods = [
    'FY 26-27',
    'This Week',
    "Jul'26",
    "Jun'26",
    "May'26",
    "Apr'26",
  ];
  static const _voucherTypeFilters = [
    'All',
    'Sales',
    'Purchase',
    'Receipt',
    'Payment',
    'Credit Note',
    'Debit Note',
    'Delivery Note',
    'Receipt Note',
    'Sales Order',
    'Purchase Order',
  ];
  static const _voucherDateFilters = [
    'Custom',
    'Today',
    'Yesterday',
    'This Week',
    'This Month',
    'This Quarter',
    'Last Quarter',
    'Last 7 days',
    'FY 26-27',
    'FY 25-26',
  ];
  static const _ledgerDateFilters = [
    'Today',
    'Yesterday',
    'This Week',
    'This Quarter',
    'Last Quarter',
    'Last 7 days',
    'FY 26-27',
    'FY 25-26',
  ];
  static const _viewTypes = [
    'Bills',
    'Ledger',
    'Ledger Group',
    'Voucher Type',
    'Stock Item',
    'Stock Group',
    'Stock Category',
  ];
  static const _monthNumbers = {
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

  final _search = TextEditingController();
  final _favourites = <String>{};
  final _ledgerNotes = <String, List<String>>{};
  String _query = '';
  String _mode = 'Vouchers';
  String _viewType = 'Bills';
  String _category = 'All';
  String _voucherTypeFilter = 'All';
  String _period = 'FY 26-27';
  DateTimeRange? _customDateRange;
  String? _statusFilter;
  bool _gross = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) {
      final vouchers = _visibleVouchers();
      final ledgers = _visibleLedgers();
      return SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            _buildToolbar(context, vouchers, ledgers),
            _buildCategories(),
            _buildPeriodFilters(),
            if (_mode == 'Vouchers' &&
                {'Bills', 'Voucher Type'}.contains(_viewType))
              _buildStatusFilters(),
            Expanded(child: _buildSelectedContent(context, vouchers, ledgers)),
          ],
        ),
      );
    },
  );

  Widget _buildToolbar(
    BuildContext context,
    List<VoucherRecord> vouchers,
    List<PartyRecord> ledgers,
  ) => Container(
    height: 58,
    color: LedgerColors.surface,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    child: Row(
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: LedgerColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [_modeButton('Vouchers'), _modeButton('Ledgers')],
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: _mode == 'Vouchers'
                    ? 'Search Vouchers...'
                    : 'Search Ledgers...',
                hintStyle: const TextStyle(fontSize: 11, color: muted),
                prefixIcon: const Icon(Icons.search, size: 18, color: muted),
                prefixIconConstraints: const BoxConstraints(minWidth: 32),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                filled: true,
                fillColor: LedgerColors.surfaceSubtle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 3),
        SizedBox(
          width: 43,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'GROSS',
                style: TextStyle(fontSize: 8, color: ink, height: 1),
              ),
              SizedBox(
                height: 25,
                child: Transform.scale(
                  scale: .72,
                  child: Switch(
                    value: _gross,
                    onChanged: (value) => setState(() => _gross = value),
                    activeTrackColor: brandGreen,
                    inactiveTrackColor: LedgerColors.borderStrong,
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Preview PDF',
          visualDensity: VisualDensity.compact,
          onPressed: () => _openPdfPreview(
            context,
            _mode == 'Vouchers'
                ? _voucherPdfRows(vouchers)
                : _ledgerPdfRows(ledgers),
            _mode,
          ),
          icon: const Icon(
            Icons.picture_as_pdf_outlined,
            color: LedgerColors.errorAccent,
            size: 22,
          ),
        ),
      ],
    ),
  );

  Widget _modeButton(String mode) {
    final selected = _mode == mode;
    return InkWell(
      onTap: () => setState(() {
        _mode = mode;
        _viewType = mode == 'Vouchers' ? 'Bills' : 'Ledger';
        _period = 'FY 26-27';
        _customDateRange = null;
        _statusFilter = null;
      }),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 67,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? brandGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          mode,
          style: TextStyle(
            color: selected ? Colors.white : ink,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() => Container(
    height: 44,
    decoration: const BoxDecoration(
      color: LedgerColors.surface,
      border: Border(bottom: BorderSide(color: LedgerColors.divider)),
    ),
    child: Row(
      children: [
        for (final category in _categories)
          Expanded(
            child: _CategoryTab(
              label: category,
              selected: _category == category,
              onTap: () => setState(() {
                _category = category;
                _voucherTypeFilter = category;
                _statusFilter = null;
              }),
            ),
          ),
        SizedBox(
          width: 38,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Filters',
                visualDensity: VisualDensity.compact,
                onPressed: _showFilters,
                icon: const Icon(Icons.tune, size: 20, color: ink),
              ),
              if (_statusFilter != null ||
                  _period != 'FY 26-27' ||
                  _viewType != (_mode == 'Vouchers' ? 'Bills' : 'Ledger'))
                Positioned(
                  top: 5,
                  right: 7,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: LedgerColors.errorAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildPeriodFilters() {
    final periods = [
      ...(_mode == 'Vouchers' ? _voucherPeriods : _ledgerPeriods),
    ];
    if (!periods.contains(_period)) periods.insert(0, _period);
    return Container(
      height: _mode == 'Vouchers' && _category != 'All' ? 58 : 48,
      color: LedgerColors.surface,
      alignment: Alignment.centerLeft,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        itemCount: periods.length,
        separatorBuilder: (context, index) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final period = periods[index];
          final selected = _period == period;
          final total = _mode == 'Vouchers' && _category != 'All'
              ? _periodTotal(period)
              : null;
          return _PeriodFilter(
            label: period,
            total: total,
            selected: selected,
            onTap: () => setState(() {
              _period = period;
              if (period != 'Custom') _customDateRange = null;
            }),
          );
        },
      ),
    );
  }

  Widget _buildStatusFilters() {
    final filters = switch (_category) {
      'Receipt' || 'Payment' => const ['Unread', 'Sent', 'Unsent', 'Altered'],
      'Purchase' => const [
        'Unread',
        'Paid',
        'Unpaid',
        'Sent',
        'Unsent',
        'Altered',
        'eWay',
        'eInvoice',
      ],
      _ => const ['Unread', 'Unsent', 'Unpaid', 'Altered', 'eWay', 'eInvoice'],
    };
    return Container(
      height: 39,
      decoration: const BoxDecoration(
        color: LedgerColors.surface,
        border: Border(bottom: BorderSide(color: LedgerColors.divider)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 5),
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final filter = filters[index];
          return _StatusFilter(
            label: filter,
            selected: _statusFilter == filter,
            onTap: () => setState(
              () => _statusFilter = _statusFilter == filter ? null : filter,
            ),
          );
        },
      ),
    );
  }

  Widget _buildVoucherList(List<VoucherRecord> vouchers) {
    if (vouchers.isEmpty) {
      return const Center(
        child: Text(
          'No vouchers match these filters',
          style: TextStyle(color: muted),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: vouchers.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: LedgerColors.divider),
      itemBuilder: (context, index) {
        final voucher = vouchers[index];
        return _VoucherRow(
          voucher: voucher,
          date: _dateLabel(voucher),
          status: _displayStatus(voucher),
          amount: _amountLabel(voucher),
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) =>
                  VoucherDetailScreen(store: widget.store, voucher: voucher),
            ),
          ),
          onPdf: () => _openPdfPreview(
            context,
            _voucherPdfRows([voucher]),
            voucher.type,
          ),
        );
      },
    );
  }

  Widget _buildLedgerList(BuildContext context, List<PartyRecord> ledgers) {
    if (ledgers.isEmpty) {
      return const Center(
        child: Text(
          'No ledgers match these filters',
          style: TextStyle(color: muted),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: ledgers.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: LedgerColors.divider),
      itemBuilder: (context, index) {
        final ledger = ledgers[index];
        return _LedgerRow(
          ledger: ledger,
          favourite: _favourites.contains(ledger.name),
          onTap: () => _openLedger(context, ledger),
          onPdf: () =>
              _openPdfPreview(context, _ledgerPdfRows([ledger]), 'Ledger'),
          onNote: () => _showLedgerNote(context, ledger),
          onAction: (action) => _handleLedgerAction(context, ledger, action),
        );
      },
    );
  }

  Widget _buildSelectedContent(
    BuildContext context,
    List<VoucherRecord> vouchers,
    List<PartyRecord> ledgers,
  ) => switch (_viewType) {
    'Bills' => _buildVoucherList(vouchers),
    'Ledger' => _buildLedgerList(context, ledgers),
    'Ledger Group' => _buildLedgerGroups(ledgers),
    'Voucher Type' => _buildVoucherTypeGroups(vouchers),
    'Stock Item' => _buildStockItems(),
    'Stock Group' || 'Stock Category' => _buildStockGroups(),
    _ => _buildVoucherList(vouchers),
  };

  Widget _buildLedgerGroups(List<PartyRecord> ledgers) {
    final grouped = <String, (double, int)>{};
    for (final ledger in ledgers) {
      final current = grouped[ledger.group] ?? (0, 0);
      grouped[ledger.group] = (current.$1 + ledger.amount, current.$2 + 1);
    }
    return _buildSummaryList([
      for (final entry in grouped.entries)
        (entry.key, '${entry.value.$2} ledgers', formatRupees(entry.value.$1)),
    ]);
  }

  Widget _buildVoucherTypeGroups(List<VoucherRecord> vouchers) {
    final grouped = <String, (double, int)>{};
    for (final voucher in vouchers) {
      final current = grouped[voucher.type] ?? (0, 0);
      grouped[voucher.type] = (
        current.$1 + (_gross ? voucher.amount : voucher.amount / 1.18),
        current.$2 + 1,
      );
    }
    return _buildSummaryList([
      for (final entry in grouped.entries)
        (entry.key, '${entry.value.$2} vouchers', formatRupees(entry.value.$1)),
    ]);
  }

  Widget _buildStockItems() {
    final items = widget.store.items
        .where(
          (item) => '${item.name} ${item.code} ${item.category}'
              .toLowerCase()
              .contains(_query.toLowerCase()),
        )
        .toList();
    return _buildSummaryList([
      for (final item in items)
        (
          item.name,
          '${item.code} · ${item.category}',
          '${item.quantity.toStringAsFixed(0)} ${item.unit}',
        ),
    ]);
  }

  Widget _buildStockGroups() {
    final grouped = <String, (double, double, int)>{};
    for (final item in widget.store.items) {
      final current = grouped[item.category] ?? (0, 0, 0);
      grouped[item.category] = (
        current.$1 + item.quantity,
        current.$2 + item.quantity * item.rate,
        current.$3 + 1,
      );
    }
    return _buildSummaryList([
      for (final entry in grouped.entries)
        (
          entry.key,
          '${entry.value.$3} items · ${entry.value.$1.toStringAsFixed(0)} units',
          formatRupees(entry.value.$2),
        ),
    ]);
  }

  Widget _buildSummaryList(List<(String, String, String)> entries) {
    if (entries.isEmpty) {
      return const Center(
        child: Text('No matching records', style: TextStyle(color: muted)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: entries.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: LedgerColors.divider),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return ListTile(
          title: Text(entry.$1, style: const TextStyle(fontSize: 13)),
          subtitle: Text(
            entry.$2,
            style: const TextStyle(color: muted, fontSize: 10),
          ),
          trailing: Text(
            entry.$3,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        );
      },
    );
  }

  List<VoucherRecord> _visibleVouchers() => widget.store.vouchers.where((v) {
    if (!_matchesCategory(v) ||
        !_matchesVoucherTypeFilter(v) ||
        !_matchesPeriod(v, _period)) {
      return false;
    }
    if (_statusFilter != null && !_matchesStatus(v, _statusFilter!)) {
      return false;
    }
    return '${v.party} ${v.number} ${v.type}'.toLowerCase().contains(
      _query.toLowerCase(),
    );
  }).toList();

  List<PartyRecord> _visibleLedgers() {
    final ledgerNames = widget.store.vouchers
        .where(
          (voucher) =>
              _matchesCategory(voucher) &&
              _matchesVoucherTypeFilter(voucher) &&
              _matchesPeriod(voucher, _period),
        )
        .map((voucher) => voucher.party)
        .toSet();
    final ledgers = widget.store.parties.where((ledger) {
      final matchesParty =
          _category == 'All' || ledgerNames.contains(ledger.name);
      return matchesParty &&
          '${ledger.name} ${ledger.group}'.toLowerCase().contains(
            _query.toLowerCase(),
          );
    }).toList()..sort((first, second) => second.amount.compareTo(first.amount));
    return ledgers;
  }

  bool _matchesCategory(VoucherRecord voucher) => switch (_category) {
    'Sales' => {
      'Sales',
      'Sales Order',
      'Delivery Note',
      'Credit Note',
    }.contains(voucher.type),
    'Purchase' => {
      'Purchase',
      'Purchase Order',
      'Receipt Note',
      'Debit Note',
    }.contains(voucher.type),
    'Receipt' => voucher.type == 'Receipt',
    'Payment' => voucher.type == 'Payment',
    _ => true,
  };

  bool _matchesVoucherTypeFilter(VoucherRecord voucher) {
    if (_voucherTypeFilter == 'All' ||
        {
          'Sales',
          'Purchase',
          'Receipt',
          'Payment',
        }.contains(_voucherTypeFilter)) {
      return true;
    }
    return voucher.type == _voucherTypeFilter;
  }

  bool _matchesStatus(VoucherRecord voucher, String status) {
    final currentStatus = _displayStatus(voucher);
    return switch (status) {
      'Unread' => voucher.status == 'Pending sync',
      'Unsent' => voucher.status == 'Pending sync',
      'Unpaid' => currentStatus == 'Unpaid',
      'Paid' => currentStatus == 'Paid',
      'Sent' => currentStatus == 'Sent',
      'Altered' => currentStatus == 'Altered',
      'eWay' => voucher.type == 'Sales' && voucher.shippingAddress.isNotEmpty,
      'eInvoice' => voucher.type == 'Sales' && voucher.gstRate > 0,
      _ => true,
    };
  }

  String _displayStatus(VoucherRecord voucher) =>
      voucher.status == 'Pending sync' ? 'Unpaid' : voucher.status;

  DateTime? _voucherDate(VoucherRecord voucher) {
    final time = voucher.time.toLowerCase();
    final now = DateTime.now();
    if (time.startsWith('today') || time == 'just now') return now;
    if (time.startsWith('yesterday')) {
      return now.subtract(const Duration(days: 1));
    }
    final match = RegExp(r'^(\d{1,2})\s+([a-z]{3})\s+(\d{2,4})')
        .firstMatch(time);
    if (match == null) return DateTime.tryParse(voucher.time);
    final month = _monthNumbers[match.group(2)];
    if (month == null) return null;
    var year = int.parse(match.group(3)!);
    if (year < 100) year += 2000;
    return DateTime.tryParse(
      '$year-${month.toString().padLeft(2, '0')}-${match.group(1)!.padLeft(2, '0')}',
    );
  }

  bool _matchesPeriod(VoucherRecord voucher, String period) {
    final date = _voucherDate(voucher);
    if (period == 'Custom') {
      final range = _customDateRange;
      if (range == null || date == null) return false;
      final day = DateTime(date.year, date.month, date.day);
      final firstDay = DateTime(
        range.start.year,
        range.start.month,
        range.start.day,
      );
      final lastDay = DateTime(range.end.year, range.end.month, range.end.day);
      return !day.isBefore(firstDay) && !day.isAfter(lastDay);
    }
    if (date == null) return true;
    final today = DateTime.now();
    final dateOnly = DateTime(date.year, date.month, date.day);
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (period == 'Today') return dateOnly == todayOnly;
    if (period == 'Yesterday') {
      return dateOnly == todayOnly.subtract(const Duration(days: 1));
    }
    if (period == 'Last 7 days') {
      return !dateOnly.isBefore(todayOnly.subtract(const Duration(days: 6))) &&
          !dateOnly.isAfter(todayOnly);
    }
    if (period == 'This Month') {
      return date.year == today.year && date.month == today.month;
    }
    if (period == 'This Quarter' || period == 'Last Quarter') {
      final currentQuarterStartMonth = ((today.month - 1) ~/ 3) * 3 + 1;
      final quarterStart = period == 'This Quarter'
          ? DateTime(today.year, currentQuarterStartMonth)
          : DateTime(today.year, currentQuarterStartMonth - 3);
      final nextQuarter = DateTime(quarterStart.year, quarterStart.month + 3);
      return !dateOnly.isBefore(quarterStart) && dateOnly.isBefore(nextQuarter);
    }
    if (period == 'FY 26-27') {
      return !date.isBefore(DateTime(2026, 4)) &&
          date.isBefore(DateTime(2027, 4));
    }
    if (period == 'FY 25-26') {
      return !date.isBefore(DateTime(2025, 4)) &&
          date.isBefore(DateTime(2026, 4));
    }
    if (period == 'This Week') {
      final startOfWeek = todayOnly.subtract(Duration(days: today.weekday - 1));
      return !dateOnly.isBefore(startOfWeek) &&
          dateOnly.isBefore(startOfWeek.add(const Duration(days: 7)));
    }
    final monthMatch = RegExp(
      r"^([a-z]{3})'(\d{2})$",
      caseSensitive: false,
    ).firstMatch(period);
    if (monthMatch == null) return true;
    final month = _monthNumbers[monthMatch.group(1)!.toLowerCase()];
    final year = 2000 + int.parse(monthMatch.group(2)!);
    return month != null && date.year == year && date.month == month;
  }

  String _dateLabel(VoucherRecord voucher) {
    final date = _voucherDate(voucher);
    if (date == null) return voucher.time;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year % 100}';
  }

  String _amountLabel(VoucherRecord voucher) {
    final amount = _gross
        ? voucher.amount
        : voucher.amount / (1 + voucher.gstRate / 100);
    return formatRupees(amount);
  }

  String? _periodTotal(String period) {
    final total = widget.store.vouchers
        .where(
          (voucher) =>
              _matchesCategory(voucher) && _matchesPeriod(voucher, period),
        )
        .fold<double>(
          0,
          (sum, voucher) =>
              sum +
              (_gross
                  ? voucher.amount
                  : voucher.amount / (1 + voucher.gstRate / 100)),
        );
    return formatRupees(total);
  }

  Future<void> _showFilters() async {
    final dateOptions = _mode == 'Vouchers'
        ? _voucherDateFilters
        : _ledgerDateFilters;
    final initialDate = dateOptions.contains(_period) ? _period : 'FY 26-27';
    final selection = await showModalBottomSheet<_VoucherFilterSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VoucherFilterSheet(
        voucherTypes: _voucherTypeFilters,
        voucherDates: _voucherDateFilters,
        ledgerDates: _ledgerDateFilters,
        viewTypes: _viewTypes,
        initialVoucherType: _voucherTypeFilter,
        initialDate: initialDate,
        initialCustomDateRange: _customDateRange,
        initialViewType: _viewType,
        isLedgersMode: _mode == 'Ledgers',
      ),
    );
    if (selection == null || !mounted) return;
    setState(() {
      _voucherTypeFilter = selection.voucherType;
      _category = _categoryForVoucherType(selection.voucherType);
      _period = selection.date;
      _customDateRange = selection.customDateRange;
      _viewType = selection.viewType;
      _mode = {'Ledger', 'Ledger Group'}.contains(selection.viewType)
          ? 'Ledgers'
          : 'Vouchers';
      _statusFilter = null;
    });
  }

  String _categoryForVoucherType(String type) =>
      _categories.contains(type) ? type : 'All';

  void _openPdfPreview(
    BuildContext context,
    List<List<String>> rows,
    String title,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _VoucherPdfPreviewScreen(
          company: widget.store.company,
          title: title,
          rows: rows,
          headers: _mode == 'Vouchers'
              ? const ['Party', 'Type', 'Number', 'Date', 'Amount']
              : const ['Ledger', 'Group', 'Balance', 'Age'],
        ),
      ),
    );
  }

  List<List<String>> _voucherPdfRows(List<VoucherRecord> vouchers) => [
    for (final voucher in vouchers)
      [
        voucher.party,
        voucher.type,
        voucher.number,
        _dateLabel(voucher),
        _amountLabel(voucher),
      ],
  ];

  List<List<String>> _ledgerPdfRows(List<PartyRecord> ledgers) => [
    for (final ledger in ledgers)
      [ledger.name, ledger.group, formatRupees(ledger.amount), ledger.age],
  ];

  void _openLedger(BuildContext context, PartyRecord ledger) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PartyLedgerScreen(store: widget.store, party: ledger),
      ),
    );
  }

  Future<void> _showLedgerNote(BuildContext context, PartyRecord ledger) async {
    final controller = TextEditingController();
    final activities = List<String>.of(_ledgerNotes[ledger.name] ?? const []);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LedgerColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          void addNote(String value) {
            final note = value.trim();
            if (note.isEmpty) return;
            setSheetState(() => activities.add(note));
            _ledgerNotes[ledger.name] = List.of(activities);
            controller.clear();
          }

          final keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.only(bottom: keyboardInset),
            child: SizedBox(
              height: MediaQuery.sizeOf(sheetContext).height * .64,
              child: Column(
                children: [
                  const SizedBox(height: 9),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LedgerColors.borderStrong,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notes',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ledger.name,
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: activities.isEmpty
                        ? const Center(
                            child: Text(
                              'No activities available',
                              style: TextStyle(color: muted, fontSize: 13),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: activities.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) => Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: LedgerColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(activities[index]),
                              ),
                            ),
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    decoration: const BoxDecoration(
                      color: LedgerColors.surface,
                      border: Border(
                        top: BorderSide(color: LedgerColors.divider),
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 34,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _noteSuggestions.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 7),
                            itemBuilder: (context, index) {
                              final suggestion = _noteSuggestions[index];
                              return ActionChip(
                                onPressed: () => addNote(suggestion),
                                label: Text(suggestion),
                                labelStyle: const TextStyle(
                                  color: muted,
                                  fontSize: 10,
                                ),
                                backgroundColor: LedgerColors.surfaceSubtle,
                                side: const BorderSide(
                                  color: LedgerColors.border,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                visualDensity: VisualDensity.compact,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                textInputAction: TextInputAction.send,
                                onSubmitted: addNote,
                                decoration: InputDecoration(
                                  hintText: 'Add a note or image',
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  filled: true,
                                  fillColor: LedgerColors.surfaceNeutral,
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Add image',
                              onPressed: () => showDemoMessage(
                                sheetContext,
                                'Image attachments are not available in this demo.',
                              ),
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                color: LedgerColors.iconMuted,
                              ),
                            ),
                            IconButton.filled(
                              tooltip: 'Send note',
                              onPressed: () => addNote(controller.text),
                              style: IconButton.styleFrom(
                                backgroundColor: LedgerColors.positiveAccent,
                                foregroundColor: LedgerColors.surface,
                              ),
                              icon: const Icon(Icons.send_rounded, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    controller.dispose();
  }

  void _handleLedgerAction(
    BuildContext context,
    PartyRecord ledger,
    String action,
  ) {
    switch (action) {
      case 'call':
        showDemoMessage(context, 'Calling is not available in this demo.');
      case 'greetings':
        showDemoMessage(context, 'Greetings are not available in this demo.');
      case 'favourite':
        setState(() {
          if (!_favourites.add(ledger.name)) _favourites.remove(ledger.name);
        });
      case 'excel':
        showDemoMessage(context, 'Excel export is not available in this demo.');
    }
  }
}

class _VoucherFilterSelection {
  const _VoucherFilterSelection({
    required this.voucherType,
    required this.date,
    required this.customDateRange,
    required this.viewType,
  });

  final String voucherType;
  final String date;
  final DateTimeRange? customDateRange;
  final String viewType;
}

class _VoucherFilterSheet extends StatefulWidget {
  const _VoucherFilterSheet({
    required this.voucherTypes,
    required this.voucherDates,
    required this.ledgerDates,
    required this.viewTypes,
    required this.initialVoucherType,
    required this.initialDate,
    required this.initialCustomDateRange,
    required this.initialViewType,
    required this.isLedgersMode,
  });

  final List<String> voucherTypes;
  final List<String> voucherDates;
  final List<String> ledgerDates;
  final List<String> viewTypes;
  final String initialVoucherType;
  final String initialDate;
  final DateTimeRange? initialCustomDateRange;
  final String initialViewType;
  final bool isLedgersMode;

  @override
  State<_VoucherFilterSheet> createState() => _VoucherFilterSheetState();
}

class _VoucherFilterSheetState extends State<_VoucherFilterSheet> {
  late String _voucherType = widget.initialVoucherType;
  late String _date = widget.initialDate;
  late String _viewType = widget.initialViewType;
  DateTimeRange? _customDateRange;

  @override
  void initState() {
    super.initState();
    _customDateRange = widget.initialCustomDateRange;
  }

  List<String> get _dateOptions =>
      widget.isLedgersMode ? widget.ledgerDates : widget.voucherDates;

  Future<void> _selectCustomRange() async {
    final today = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 2),
      initialDateRange:
          _customDateRange ?? DateTimeRange(start: today, end: today),
    );
    if (range == null) return;
    setState(() {
      _date = 'Custom';
      _customDateRange = range;
    });
  }

  void _clearAll() => setState(() {
    _voucherType = 'All';
    _date = 'FY 26-27';
    _customDateRange = null;
    _viewType = widget.isLedgersMode ? 'Ledger' : 'Bills';
  });

  void _apply() => Navigator.of(context).pop(
    _VoucherFilterSelection(
      voucherType: _voucherType,
      date: _date,
      customDateRange: _customDateRange,
      viewType: _viewType,
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    height: MediaQuery.sizeOf(context).height * .82,
    decoration: const BoxDecoration(
      color: LedgerColors.surface,
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    child: Column(
      children: [
        SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filters',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  tooltip: 'Close filters',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 21),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
            children: [
              _buildSection(
                title: 'Voucher Type',
                options: widget.voucherTypes,
                selected: _voucherType,
                onSelected: (value) => setState(() => _voucherType = value),
              ),
              _buildSection(
                title: 'Date',
                options: _dateOptions,
                selected: _date,
                onSelected: (value) {
                  if (value == 'Custom') {
                    _selectCustomRange();
                  } else {
                    setState(() => _date = value);
                  }
                },
              ),
              _buildSection(
                title: 'View Type',
                options: widget.viewTypes,
                selected: _viewType,
                onSelected: (value) => setState(() => _viewType = value),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: const BoxDecoration(
            color: LedgerColors.surface,
            border: Border(top: BorderSide(color: LedgerColors.divider)),
          ),
          child: Row(
            children: [
              TextButton(
                onPressed: _clearAll,
                style: TextButton.styleFrom(
                  foregroundColor: muted,
                  minimumSize: const Size(112, 44),
                ),
                child: const Text('Clear All', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(
                    backgroundColor: brandGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Apply Changes',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildSection({
    required String title,
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelected,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
    decoration: BoxDecoration(
      color: LedgerColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              _VoucherFilterChip(
                label: option,
                selected: selected == option,
                onTap: () => onSelected(option),
              ),
          ],
        ),
      ],
    ),
  );
}

class _VoucherFilterChip extends StatelessWidget {
  const _VoucherFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? LedgerColors.positiveSurface : Colors.white,
          border: Border.all(
            color: selected ? brandGreen : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? ink : muted,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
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
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? ink : muted,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: selected ? brandGreen : Colors.transparent,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PeriodFilter extends StatelessWidget {
  const _PeriodFilter({
    required this.label,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? total;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        constraints: BoxConstraints(
          minWidth: label.startsWith('FY')
              ? 72
              : label == 'This Week'
              ? 80
              : 62,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? LedgerColors.positiveSurface : Colors.white,
          border: Border.all(
            color: selected ? brandGreen : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? ink : muted,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (total != null) ...[
              const SizedBox(height: 1),
              Text(
                total!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 8, color: ink),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? LedgerColors.positiveSurface : LedgerColors.canvas,
          border: Border.all(
            color: selected ? brandGreen : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? brandGreen : ink,
            fontSize: 10,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

class _VoucherRow extends StatelessWidget {
  const _VoucherRow({
    required this.voucher,
    required this.date,
    required this.status,
    required this.amount,
    required this.onTap,
    required this.onPdf,
  });

  final VoucherRecord voucher;
  final String date;
  final String status;
  final String amount;
  final VoidCallback onTap;
  final VoidCallback onPdf;

  @override
  Widget build(BuildContext context) => Material(
    color: LedgerColors.surface,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 8, 8, 5),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          voucher.party,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        date,
                        style: const TextStyle(fontSize: 10, color: muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '#${voucher.number}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: muted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _VoucherStatusBadge(status),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amount, style: const TextStyle(fontSize: 13, color: ink)),
                SizedBox(
                  width: 30,
                  height: 31,
                  child: IconButton(
                    tooltip: 'Open voucher PDF',
                    onPressed: onPdf,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: LedgerColors.errorAccent,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _VoucherStatusBadge extends StatelessWidget {
  const _VoucherStatusBadge(this.status);
  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: LedgerColors.surfaceSubtle,
      border: Border.all(color: LedgerColors.border),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Text(
      status,
      style: const TextStyle(fontSize: 9, color: muted, height: 1.15),
    ),
  );
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.ledger,
    required this.favourite,
    required this.onTap,
    required this.onPdf,
    required this.onNote,
    required this.onAction,
  });

  final PartyRecord ledger;
  final bool favourite;
  final VoidCallback onTap;
  final VoidCallback onPdf;
  final VoidCallback onNote;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final isDebtor = ledger.group == 'Sundry Debtors';
    return Material(
      color: LedgerColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 5, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ledger.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          formatRupees(ledger.amount),
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isDebtor ? 'Dr' : 'Cr',
                          style: TextStyle(
                            color: isDebtor
                                ? LedgerColors.errorAccent
                                : LedgerColors.positiveAccent,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _ledgerActionButton(
                tooltip: 'Export PDF',
                icon: Icons.picture_as_pdf_outlined,
                color: LedgerColors.errorAccent,
                onPressed: onPdf,
              ),
              _ledgerActionButton(
                tooltip: 'Add a note',
                icon: Icons.edit_note_outlined,
                color: LedgerColors.iconMuted,
                onPressed: onNote,
              ),
              PopupMenuButton<String>(
                tooltip: 'Ledger actions',
                padding: EdgeInsets.zero,
                iconSize: 19,
                color: LedgerColors.canvas,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onSelected: onAction,
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    enabled: false,
                    child: Text(
                      'Actions',
                      style: TextStyle(
                        color: ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const PopupMenuDivider(height: 1),
                  _actionItem('Call', Icons.call_outlined, 'call'),
                  _actionItem(
                    'Send Greetings',
                    Icons.share_outlined,
                    'greetings',
                  ),
                  _actionItem(
                    favourite ? 'Remove Favourite' : 'Mark Favourite',
                    Icons.star_outline,
                    'favourite',
                  ),
                  _actionItem(
                    'Export Excel',
                    Icons.table_view_outlined,
                    'excel',
                    color: LedgerColors.positiveAccent,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ledgerActionButton({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, color: color, size: 20),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    constraints: const BoxConstraints(minWidth: 31, minHeight: 36),
    visualDensity: VisualDensity.compact,
  );

  PopupMenuItem<String> _actionItem(
    String label,
    IconData icon,
    String value, {
    Color color = LedgerColors.iconMuted,
  }) => PopupMenuItem<String>(
    value: value,
    height: 44,
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

class _VoucherPdfPreviewScreen extends StatelessWidget {
  const _VoucherPdfPreviewScreen({
    required this.company,
    required this.title,
    required this.rows,
    required this.headers,
  });

  final String company;
  final String title;
  final List<List<String>> rows;
  final List<String> headers;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('$title PDF')),
    body: PdfPreview(
      pdfFileName: '${title.toLowerCase()}-report.pdf',
      canChangeOrientation: false,
      canChangePageFormat: false,
      build: (format) async {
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
                    pw.Text(title),
                    pw.Text(DateTime.now().toIso8601String().substring(0, 10)),
                  ],
                ),
              ),
              pw.SizedBox(height: 18),
              pw.TableHelper.fromTextArray(
                headers: headers,
                data: rows,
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
      },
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
