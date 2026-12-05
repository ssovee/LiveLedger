import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/demo_store_builder.dart';
import '../parties/parties_screen.dart';

enum _CollectSortOption {
  overdueHighToLow('Overdue: High to Low'),
  overdueLowToHigh('Overdue: Low to High'),
  outstandingHighToLow('Outstanding: High to Low'),
  outstandingLowToHigh('Outstanding: Low to High'),
  partyNameAscending('Party name A to Z');

  const _CollectSortOption(this.label);

  final String label;
}

class CollectScreen extends StatefulWidget {
  const CollectScreen({required this.store, super.key});

  final DemoStore store;

  @override
  State<CollectScreen> createState() => _CollectScreenState();
}

class _CollectScreenState extends State<CollectScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _ledgerRange = 'All';
  String _billRange = 'All';
  bool _showBills = false;
  _CollectSortOption _sortOption = _CollectSortOption.overdueHighToLow;
  bool _onAccount = false;
  int _firstDayLimit = 30;
  int _secondDayLimit = 60;
  Set<String> _ledgerGroups = {'All Receivables'};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) => Scaffold(
      backgroundColor: LedgerColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: AppTextField(
                        controller: _search,
                        onChanged: (value) =>
                            setState(() => _query = value.trim().toLowerCase()),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search, size: 19),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 42,
                          ),
                          hintText: _showBills
                              ? 'Search Bills'
                              : 'Search Party',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!_showBills)
                    IconButton(
                      tooltip: 'Customise filters',
                      onPressed: _openFilters,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.tune, size: 21),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            _buildFilterBar(),
            const SizedBox(height: 7),
            Container(height: 6, color: LedgerColors.canvas),
            Expanded(
              child: _showBills
                  ? _buildBillsList()
                  : _buildLedgersList(context),
            ),
          ],
        ),
      ),
      floatingActionButton: !_showBills
          ? FloatingActionButton.extended(
              heroTag: 'collectBulkReminders',
              onPressed: _sendBulkReminders,
              backgroundColor: Colors.black,
              foregroundColor: LedgerColors.surface,
              icon: const Icon(Icons.notifications_active, size: 17),
              label: const Text(
                'BULK REMINDERS',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            )
          : null,
    ),
  );

  Widget _buildHeader(BuildContext context) {
    final total = widget.store.receivableTotal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Receivables',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Text(
                  formatRupees(total),
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
          _buildLedgerBillToggle(),
          IconButton(
            tooltip: 'Export PDF',
            onPressed: () => showDemoMessage(
              context,
              'PDF export is not available in this demo.',
            ),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            icon: const Icon(
              Icons.picture_as_pdf_outlined,
              color: LedgerColors.errorAccent,
              size: 19,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            padding: EdgeInsets.zero,
            iconSize: 20,
            color: LedgerColors.canvas,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
            onSelected: _handleTopAction,
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'on_account',
                child: Row(
                  children: [
                    const Expanded(child: Text('On Account')),
                    Switch.adaptive(
                      value: _onAccount,
                      activeTrackColor: brandGreen,
                      onChanged: (value) {
                        setState(() => _onAccount = value);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'reminders',
                child: Text('Manage Reminders'),
              ),
              const PopupMenuItem(value: 'sms', child: Text('SMS Credits')),
              const PopupMenuItem(
                value: 'templates',
                child: Text('Customize Templates'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerBillToggle() => Container(
    height: 38,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: const Color(0xFFF2F4F7),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _toggleOption('Ledgers', !_showBills, () {
          setState(() {
            _showBills = false;
            _ledgerRange = 'All';
          });
        }),
        _toggleOption('Bills', _showBills, () {
          setState(() {
            _showBills = true;
            _billRange = 'All';
          });
        }),
      ],
    ),
  );

  Widget _toggleOption(String label, bool selected, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minWidth: 62),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? brandGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? LedgerColors.surface : muted,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      );

  Widget _buildFilterBar() => SizedBox(
    height: 40,
    child: Row(
      children: [
        PopupMenuButton<_CollectSortOption>(
          tooltip: 'Sort by',
          position: PopupMenuPosition.under,
          constraints: const BoxConstraints(minWidth: 220),
          elevation: 5,
          color: LedgerColors.canvas,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: EdgeInsets.zero,
          onSelected: (option) => setState(() => _sortOption = option),
          itemBuilder: (context) => [
            const PopupMenuItem<_CollectSortOption>(
              enabled: false,
              height: 38,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sort by',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ),
            for (final option in _CollectSortOption.values)
              _buildSortOptionItem(option),
          ],
          child: const SizedBox(
            width: 42,
            height: 40,
            child: Icon(Icons.swap_vert, size: 21),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _showBills ? _billFilterChips() : _ledgerFilterChips(),
            ),
          ),
        ),
      ],
    ),
  );

  PopupMenuItem<_CollectSortOption> _buildSortOptionItem(
    _CollectSortOption option,
  ) {
    final selected = _sortOption == option;
    return PopupMenuItem<_CollectSortOption>(
      value: option,
      height: 42,
      padding: EdgeInsets.zero,
      child: Container(
        color: selected ? LedgerColors.positiveSurface : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                style: TextStyle(
                  color: selected ? LedgerColors.mutedGreen : ink,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, color: LedgerColors.mutedGreen, size: 17),
          ],
        ),
      ),
    );
  }

  List<Widget> _ledgerFilterChips() {
    final parties = _groupedParties();
    final options = <(String, double)>[
      ('All', parties.fold(0, (total, party) => total + party.amount)),
      (
        '0–$_firstDayLimit',
        _amountForAge(parties, (days) => days <= _firstDayLimit),
      ),
      (
        '$_firstDayLimit–$_secondDayLimit',
        _amountForAge(
          parties,
          (days) => days > _firstDayLimit && days <= _secondDayLimit,
        ),
      ),
      (
        '$_secondDayLimit+',
        _amountForAge(parties, (days) => days > _secondDayLimit),
      ),
    ];
    return [
      for (final option in options)
        _CollectFilterChip(
          label: option.$1,
          amount: _compactAmount(option.$2),
          selected: _ledgerRange == option.$1,
          onTap: () => setState(() => _ledgerRange = option.$1),
        ),
    ];
  }

  List<Widget> _billFilterChips() {
    final bills = _salesBills();
    final options = <(String, double)>[
      ('All', _billAmount(bills, (_) => true)),
      ('Overdue', _billAmount(bills, (bill) => _billStatus(bill) == 'Overdue')),
      ('Unpaid', _billAmount(bills, (bill) => _billStatus(bill) == 'Unpaid')),
      (
        'Partially',
        _billAmount(bills, (bill) => _billStatus(bill) == 'Partially'),
      ),
    ];
    return [
      for (final option in options)
        _CollectFilterChip(
          label: option.$1,
          amount: _compactAmount(option.$2),
          selected: _billRange == option.$1,
          onTap: () => setState(() => _billRange = option.$1),
        ),
    ];
  }

  Widget _buildLedgersList(BuildContext context) {
    final parties = _visibleParties();
    if (parties.isEmpty) return _emptyState('No matching parties found');
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: parties.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: LedgerColors.divider),
      itemBuilder: (context, index) => _buildLedgerRow(context, parties[index]),
    );
  }

  Widget _buildLedgerRow(BuildContext context, PartyRecord party) {
    final days = _ageDays(party.age);
    final firstBucket = days > _firstDayLimit && days <= _secondDayLimit
        ? party.amount
        : 0.0;
    final secondBucket = days > _secondDayLimit ? party.amount : 0.0;
    final isDebtor = party.group == 'Sundry Debtors';
    return Material(
      color: LedgerColors.surface,
      child: InkWell(
        onTap: () => _openPartyLedger(context, party),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      party.name,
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
                    formatRupees(party.amount),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${party.age} credit',
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ),
                  const Text(
                    'Overdue ',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                  Text(
                    formatRupees(party.amount),
                    style: const TextStyle(
                      color: LedgerColors.errorAccent,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _AgingSummary(
                      firstLabel: '30–$_secondDayLimit',
                      firstAmount: firstBucket,
                      secondLabel: '$_secondDayLimit+',
                      secondAmount: secondBucket,
                    ),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton.icon(
                    onPressed: () =>
                        isDebtor ? _sendReminder(party) : _recordPayment(party),
                    icon: Icon(
                      isDebtor
                          ? Icons.notifications_none
                          : Icons.payments_outlined,
                      size: 14,
                    ),
                    label: Text(isDebtor ? 'Remind' : 'Pay'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: LedgerColors.mutedGreen,
                      side: const BorderSide(
                        color: LedgerColors.positiveSurface,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  _iconAction(
                    tooltip: 'Export PDF',
                    icon: Icons.picture_as_pdf_outlined,
                    color: LedgerColors.errorAccent,
                    onPressed: () => showDemoMessage(
                      context,
                      'PDF export is not available in this demo.',
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Party actions',
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    color: LedgerColors.canvas,
                    surfaceTintColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    onSelected: (action) =>
                        _handlePartyAction(context, party, action),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'call', child: Text('Call')),
                      PopupMenuItem(value: 'note', child: Text('Add Note')),
                      PopupMenuItem(
                        value: 'greetings',
                        child: Text('Send Greetings'),
                      ),
                      PopupMenuItem(
                        value: 'excel',
                        child: Text('Export Excel'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillsList() {
    final bills = _visibleBills();
    if (bills.isEmpty) return _emptyState('No matching bills found');
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: bills.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: LedgerColors.divider),
      itemBuilder: (context, index) => _buildBillRow(bills[index]),
    );
  }

  Widget _buildBillRow(VoucherRecord bill) {
    final party = _partyForBill(bill);
    final status = _billStatus(bill);
    final dueDate = _dueDate(party);
    final statusColor = status == 'Settled'
        ? LedgerColors.mutedGreen
        : status == 'Overdue'
        ? LedgerColors.errorAccent
        : LedgerColors.reportAmber;
    final statusFill = status == 'Settled'
        ? LedgerColors.positiveSurface
        : status == 'Overdue'
        ? LedgerColors.warningSurface
        : LedgerColors.surfaceSubtle;
    return Material(
      color: LedgerColors.surface,
      child: InkWell(
        onTap: () => _showBillDetails(bill),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bill.party,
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
                    formatRupees(bill.amount),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '#${bill.number} · ${bill.time}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: muted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Due $dueDate',
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusFill,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _iconAction(
                    tooltip: 'Export PDF',
                    icon: Icons.picture_as_pdf_outlined,
                    color: LedgerColors.errorAccent,
                    onPressed: () => showDemoMessage(
                      context,
                      'PDF export is not available in this demo.',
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

  Widget _emptyState(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, style: const TextStyle(color: muted)),
    ),
  );

  Widget _iconAction({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, color: color, size: 20),
    padding: const EdgeInsets.symmetric(horizontal: 5),
    constraints: const BoxConstraints(minWidth: 32, minHeight: 34),
    visualDensity: VisualDensity.compact,
  );

  List<PartyRecord> _groupedParties() => widget.store.parties.where((party) {
    final groupMatches = _ledgerGroups.contains('All Receivables')
        ? party.group == 'Sundry Debtors'
        : _ledgerGroups.contains(party.group);
    return groupMatches;
  }).toList();

  List<PartyRecord> _visibleParties() {
    final parties = _groupedParties().where((party) {
      final matchesSearch = party.name.toLowerCase().contains(_query);
      final days = _ageDays(party.age);
      final matchesRange = _ledgerRange == '0–$_firstDayLimit'
          ? days <= _firstDayLimit
          : _ledgerRange == '$_firstDayLimit–$_secondDayLimit'
          ? days > _firstDayLimit && days <= _secondDayLimit
          : _ledgerRange == '$_secondDayLimit+'
          ? days > _secondDayLimit
          : true;
      return matchesSearch && matchesRange;
    }).toList();
    parties.sort(_compareParties);
    return parties;
  }

  List<VoucherRecord> _salesBills() => widget.store.vouchers
      .where((voucher) => voucher.type == 'Sales')
      .toList();

  List<VoucherRecord> _visibleBills() {
    final bills = _salesBills().where((bill) {
      final matchesSearch = '${bill.party} ${bill.number}'
          .toLowerCase()
          .contains(_query);
      final matchesStatus =
          _billRange == 'All' || _billStatus(bill) == _billRange;
      return matchesSearch && matchesStatus;
    }).toList();
    bills.sort(_compareBills);
    return bills;
  }

  int _compareParties(PartyRecord a, PartyRecord b) => switch (_sortOption) {
    _CollectSortOption.overdueHighToLow => _ageDays(
      b.age,
    ).compareTo(_ageDays(a.age)),
    _CollectSortOption.overdueLowToHigh => _ageDays(
      a.age,
    ).compareTo(_ageDays(b.age)),
    _CollectSortOption.outstandingHighToLow => b.amount.compareTo(a.amount),
    _CollectSortOption.outstandingLowToHigh => a.amount.compareTo(b.amount),
    _CollectSortOption.partyNameAscending => a.name.toLowerCase().compareTo(
      b.name.toLowerCase(),
    ),
  };

  int _compareBills(VoucherRecord a, VoucherRecord b) {
    final partyA = _partyForBill(a);
    final partyB = _partyForBill(b);
    return switch (_sortOption) {
      _CollectSortOption.overdueHighToLow => _ageDays(
        partyB?.age ?? '',
      ).compareTo(_ageDays(partyA?.age ?? '')),
      _CollectSortOption.overdueLowToHigh => _ageDays(
        partyA?.age ?? '',
      ).compareTo(_ageDays(partyB?.age ?? '')),
      _CollectSortOption.outstandingHighToLow =>
        (partyB?.amount ?? b.amount).compareTo(partyA?.amount ?? a.amount),
      _CollectSortOption.outstandingLowToHigh =>
        (partyA?.amount ?? a.amount).compareTo(partyB?.amount ?? b.amount),
      _CollectSortOption.partyNameAscending => a.party.toLowerCase().compareTo(
        b.party.toLowerCase(),
      ),
    };
  }

  PartyRecord? _partyForBill(VoucherRecord bill) {
    for (final party in widget.store.parties) {
      if (party.name == bill.party) return party;
    }
    return null;
  }

  String _billStatus(VoucherRecord bill) {
    final party = _partyForBill(bill);
    if (party == null) return 'Unpaid';
    if (party.amount <= 0) return 'Settled';
    if (_ageDays(party.age) > _firstDayLimit) return 'Overdue';
    if (party.amount < bill.amount) return 'Partially';
    return 'Unpaid';
  }

  String _dueDate(PartyRecord? party) {
    final days = _ageDays(party?.age ?? '');
    final due = DateTime.now().subtract(Duration(days: days));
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
    return '${due.day} ${months[due.month - 1]} ${due.year}';
  }

  double _amountForAge(
    List<PartyRecord> parties,
    bool Function(int days) matches,
  ) => parties
      .where((party) => matches(_ageDays(party.age)))
      .fold(0, (total, party) => total + party.amount);

  double _billAmount(
    List<VoucherRecord> bills,
    bool Function(VoucherRecord bill) matches,
  ) => bills.where(matches).fold(0, (total, bill) => total + bill.amount);

  int _ageDays(String age) {
    final match = RegExp(r'\d+').firstMatch(age);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  String _compactAmount(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(1)}Cr';
    }
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}K';
    return amount.toStringAsFixed(0);
  }

  Future<void> _openFilters() async {
    final result = await Navigator.of(context).push<_CollectFilterValues>(
      MaterialPageRoute(
        builder: (context) => _CustomiseFiltersScreen(
          firstDayLimit: _firstDayLimit,
          secondDayLimit: _secondDayLimit,
          ledgerGroups: _ledgerGroups,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _firstDayLimit = result.firstDayLimit;
      _secondDayLimit = result.secondDayLimit;
      _ledgerGroups = result.ledgerGroups;
    });
  }

  void _handleTopAction(String action) {
    switch (action) {
      case 'on_account':
        setState(() => _onAccount = !_onAccount);
      case 'reminders':
        _showManageReminders();
      case 'sms':
        showDemoMessage(context, 'SMS credits are not connected in this demo.');
      case 'templates':
        showDemoMessage(
          context,
          'Reminder templates are not configurable in this demo.',
        );
    }
  }

  void _handlePartyAction(
    BuildContext context,
    PartyRecord party,
    String action,
  ) {
    switch (action) {
      case 'call':
        showDemoMessage(context, 'Calling is not available in this demo.');
      case 'note':
        showDemoMessage(context, 'Notes are not available in this demo.');
      case 'greetings':
        showDemoMessage(context, 'Greetings are not available in this demo.');
      case 'excel':
        showDemoMessage(context, 'Excel export is not available in this demo.');
    }
  }

  void _openPartyLedger(BuildContext context, PartyRecord party) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) =>
            PartyLedgerScreen(store: widget.store, party: party),
      ),
    );
  }

  void _sendReminder(PartyRecord party) {
    widget.store.sendReminder(party, 'WhatsApp');
    showDemoMessage(context, 'Reminder sent to ${party.name}.');
  }

  Future<void> _recordPayment(PartyRecord party) async {
    final amount = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Record payment'),
        content: AppTextField(
          controller: amount,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Amount',
            prefixText: '₹ ',
            hintText: 'Balance ${party.amount.toStringAsFixed(0)}',
          ),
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
    if (result == null || !mounted) return;
    widget.store.pay(party, result);
    showDemoMessage(context, 'Payment saved for ${party.name}.');
  }

  Future<void> _sendBulkReminders() async {
    final parties = _visibleParties()
        .where((party) => party.group == 'Sundry Debtors' && party.amount > 0)
        .toList();
    if (parties.isEmpty) {
      showDemoMessage(context, 'There are no receivables to remind.');
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Send bulk reminders?'),
        content: Text(
          'Send a WhatsApp reminder to ${parties.length} parties with '
          'outstanding balances?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Send reminders'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    for (final party in parties) {
      widget.store.sendReminder(party, 'WhatsApp');
    }
    showDemoMessage(context, 'Bulk reminders sent.');
  }

  void _showManageReminders() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Manage Reminders'),
        content: SizedBox(
          width: 340,
          child: widget.store.reminders.isEmpty
              ? const Text('No reminders yet.')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final reminder in widget.store.reminders)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(reminder.party),
                        subtitle: Text(
                          '${reminder.method} · ${reminder.status}',
                        ),
                        trailing: Text(
                          formatRupees(reminder.amount),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBillDetails(VoucherRecord bill) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(bill.party),
        content: Text(
          '${bill.type} · ${bill.number}\n'
          '${bill.time}\n\n'
          'Amount: ${formatRupees(bill.amount)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _CollectFilterChip extends StatelessWidget {
  const _CollectFilterChip({
    required this.label,
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        height: 31,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF4FBEF) : LedgerColors.surface,
          border: Border.all(
            color: selected ? brandGreen : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? LedgerColors.reportGreen : muted,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              amount,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AgingSummary extends StatelessWidget {
  const _AgingSummary({
    required this.firstLabel,
    required this.firstAmount,
    required this.secondLabel,
    required this.secondAmount,
  });

  final String firstLabel;
  final double firstAmount;
  final String secondLabel;
  final double secondAmount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _AgingColumn(label: firstLabel, amount: firstAmount),
      Container(
        height: 30,
        width: 1,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: LedgerColors.divider,
      ),
      _AgingColumn(label: secondLabel, amount: secondAmount),
      const SizedBox(width: 3),
      const Icon(Icons.chevron_right, size: 16, color: LedgerColors.mutedSoft),
    ],
  );
}

class _AgingColumn extends StatelessWidget {
  const _AgingColumn({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: const TextStyle(color: muted, fontSize: 10)),
      Text(
        _formatCompactAmount(amount),
        style: const TextStyle(color: muted, fontSize: 11),
      ),
    ],
  );

  static String _formatCompactAmount(double amount) {
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(2)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}K';
    return amount.toStringAsFixed(0);
  }
}

class _CollectFilterValues {
  const _CollectFilterValues({
    required this.firstDayLimit,
    required this.secondDayLimit,
    required this.ledgerGroups,
  });

  final int firstDayLimit;
  final int secondDayLimit;
  final Set<String> ledgerGroups;
}

class _CustomiseFiltersScreen extends StatefulWidget {
  const _CustomiseFiltersScreen({
    required this.firstDayLimit,
    required this.secondDayLimit,
    required this.ledgerGroups,
  });

  final int firstDayLimit;
  final int secondDayLimit;
  final Set<String> ledgerGroups;

  @override
  State<_CustomiseFiltersScreen> createState() =>
      _CustomiseFiltersScreenState();
}

class _CustomiseFiltersScreenState extends State<_CustomiseFiltersScreen> {
  late final TextEditingController _firstLimit;
  late final TextEditingController _secondLimit;
  late Set<String> _groups;

  @override
  void initState() {
    super.initState();
    _firstLimit = TextEditingController(text: widget.firstDayLimit.toString());
    _secondLimit = TextEditingController(
      text: widget.secondDayLimit.toString(),
    );
    _groups = Set.of(widget.ledgerGroups);
  }

  @override
  void dispose() {
    _firstLimit.dispose();
    _secondLimit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: LedgerColors.canvas,
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Back',
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
      ),
      title: const Text(
        'Customise Filters',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      actions: [
        TextButton(
          onPressed: _reset,
          child: const Text(
            'Reset',
            style: TextStyle(color: LedgerColors.mutedGreen),
          ),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              Container(
                color: LedgerColors.surface,
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Day Filters',
                      style: TextStyle(
                        color: LedgerColors.mutedGreen,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _dayRangeRow('0 to', _firstLimit, 'days'),
                    Divider(height: 1, color: LedgerColors.divider),
                    _dayRangeRow(
                      '${_firstDayLimit + 1} to',
                      _secondLimit,
                      'days',
                    ),
                    Divider(height: 1, color: LedgerColors.divider),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        '${_secondDayLimit + 1}+ days',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Container(
                color: LedgerColors.surface,
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ledger Group',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        _groupChip('All Receivables'),
                        _groupChip('Sundry Creditors'),
                        _groupChip('Sundry Debtors'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            color: LedgerColors.surface,
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _apply,
                style: FilledButton.styleFrom(
                  backgroundColor: brandGreen,
                  foregroundColor: LedgerColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Apply'),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _dayRangeRow(
    String startLabel,
    TextEditingController controller,
    String endLabel,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Text(startLabel, style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(width: 8),
        SizedBox(
          width: 54,
          height: 34,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              filled: true,
              fillColor: LedgerColors.surface,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: LedgerColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: LedgerColors.border),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 9),
        Text(endLabel, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    ),
  );

  Widget _groupChip(String group) {
    final selected = _groups.contains(group);
    return InkWell(
      onTap: () {
        setState(() {
          if (group == 'All Receivables') {
            _groups = {'All Receivables'};
          } else {
            _groups.remove('All Receivables');
            if (selected) {
              _groups.remove(group);
            } else {
              _groups.add(group);
            }
            if (_groups.isEmpty) _groups.add('All Receivables');
          }
        });
      },
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5FAF1) : LedgerColors.surface,
          border: Border.all(
            color: selected ? brandGreen : LedgerColors.border,
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, color: LedgerColors.mutedGreen, size: 14),
              const SizedBox(width: 4),
            ],
            Text(
              group,
              style: TextStyle(
                color: selected ? LedgerColors.mutedGreen : ink,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int get _firstDayLimit => int.tryParse(_firstLimit.text) ?? 0;
  int get _secondDayLimit => int.tryParse(_secondLimit.text) ?? 0;

  void _reset() {
    setState(() {
      _firstLimit.text = '30';
      _secondLimit.text = '60';
      _groups = {'All Receivables'};
    });
  }

  void _apply() {
    final first = int.tryParse(_firstLimit.text);
    final second = int.tryParse(_secondLimit.text);
    if (first == null || second == null || first < 1 || second <= first) {
      showDemoMessage(context, 'Enter valid day ranges in increasing order.');
      return;
    }
    Navigator.pop(
      context,
      _CollectFilterValues(
        firstDayLimit: first,
        secondDayLimit: second,
        ledgerGroups: Set.of(_groups),
      ),
    );
  }
}
