import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/demo_store_builder.dart';
import '../parties/parties_screen.dart';

class LedgersScreen extends StatefulWidget {
  const LedgersScreen({required this.store, super.key});

  final DemoStore store;

  @override
  State<LedgersScreen> createState() => _LedgersScreenState();
}

class _LedgersScreenState extends State<LedgersScreen> {
  static const _filters = [
    'All',
    'Recent Active',
    'Favourites',
    'Sundry Creditors',
    'Sundry Debtors',
  ];
  static const _noteSuggestions = [
    'Payment received ✅',
    'Not picking call',
    'Will share tomorrow',
  ];

  final _search = TextEditingController();
  final _favourites = <String>{};
  final _notes = <String, List<String>>{};
  String _query = '';
  String _filter = 'All';
  bool _sortByName = true;
  bool _nameAscending = true;
  bool _balanceAscending = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) {
      final ledgers = _visibleLedgers();
      return SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilters(),
            _buildColumnHeader(),
            Expanded(
              child: ledgers.isEmpty
                  ? const Center(
                      child: Text(
                        'No ledgers found',
                        style: TextStyle(color: muted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 76),
                      itemCount: ledgers.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, color: LedgerColors.divider),
                      itemBuilder: (context, index) =>
                          _buildLedgerRow(context, ledgers[index]),
                    ),
            ),
          ],
        ),
      );
    },
  );

  Widget _buildHeader() => Container(
    color: LedgerColors.surface,
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ledgers',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              Text(
                'Outstanding: ${formatRupees(widget.store.receivableTotal)}',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 164,
          height: 38,
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, size: 18),
              prefixIconConstraints: const BoxConstraints(minWidth: 34),
              hintText: 'Search',
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              isDense: true,
              filled: true,
              fillColor: LedgerColors.surfaceSubtle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildFilters() => Container(
    height: 42,
    color: LedgerColors.surface,
    alignment: Alignment.centerLeft,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      scrollDirection: Axis.horizontal,
      itemCount: _filters.length,
      separatorBuilder: (context, index) => const SizedBox(width: 7),
      itemBuilder: (context, index) {
        final filter = _filters[index];
        final selected = _filter == filter;
        return InkWell(
          onTap: () => setState(() => _filter = filter),
          borderRadius: BorderRadius.circular(9),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected ? brandGreen : LedgerColors.surface,
              border: Border.all(
                color: selected ? brandGreen : LedgerColors.border,
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              filter,
              style: TextStyle(
                color: selected ? LedgerColors.surface : muted,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _buildColumnHeader() => Container(
    color: LedgerColors.surface,
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 7),
    child: Row(
      children: [
        InkWell(
          onTap: () => setState(() {
            _sortByName = true;
            _nameAscending = !_nameAscending;
          }),
          child: Row(
            children: [
              const Text('Name', style: TextStyle(color: muted, fontSize: 12)),
              const SizedBox(width: 3),
              Icon(
                _nameAscending ? Icons.arrow_upward : Icons.arrow_downward,
                color: brandGreen,
                size: 16,
              ),
            ],
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: () => setState(() {
            _sortByName = false;
            _balanceAscending = !_balanceAscending;
          }),
          child: Row(
            children: [
              const Text(
                'Balance',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(width: 3),
              Icon(
                _balanceAscending ? Icons.arrow_upward : Icons.arrow_downward,
                color: brandGreen,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildLedgerRow(BuildContext context, PartyRecord ledger) => Material(
    color: LedgerColors.surface,
    child: InkWell(
      onTap: () => _openLedger(context, ledger),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ledger.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        formatRupees(ledger.amount),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        ledger.group == 'Sundry Debtors' ? 'Dr' : 'Cr',
                        style: TextStyle(
                          color: ledger.group == 'Sundry Debtors'
                              ? LedgerColors.errorAccent
                              : LedgerColors.positiveAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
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
            _iconAction(
              tooltip: 'Add a note',
              icon: Icons.edit_note_outlined,
              color: LedgerColors.iconMuted,
              onPressed: () => _showNotes(context, ledger),
            ),
            PopupMenuButton<String>(
              tooltip: 'Ledger actions',
              padding: EdgeInsets.zero,
              iconSize: 20,
              color: LedgerColors.canvas,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onSelected: (action) =>
                  _handleLedgerAction(context, ledger, action),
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
                  _favourites.contains(ledger.name)
                      ? 'Remove Favourite'
                      : 'Mark Favourite',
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

  Widget _iconAction({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, color: color, size: 21),
    padding: const EdgeInsets.symmetric(horizontal: 5),
    constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
    visualDensity: VisualDensity.compact,
  );

  List<PartyRecord> _visibleLedgers() {
    final results = widget.store.parties.where((ledger) {
      final matchesFilter = switch (_filter) {
        'Recent Active' => ledger.amount > 0,
        'Favourites' => _favourites.contains(ledger.name),
        'Sundry Creditors' => ledger.group == 'Sundry Creditors',
        'Sundry Debtors' => ledger.group == 'Sundry Debtors',
        _ => true,
      };
      return matchesFilter &&
          '${ledger.name} ${ledger.group}'.toLowerCase().contains(
            _query.toLowerCase(),
          );
    }).toList();
    results.sort((a, b) {
      if (_sortByName) {
        final comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return _nameAscending ? comparison : -comparison;
      }
      final comparison = a.amount.compareTo(b.amount);
      return _balanceAscending ? comparison : -comparison;
    });
    return results;
  }

  void _openLedger(BuildContext context, PartyRecord ledger) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) =>
            PartyLedgerScreen(store: widget.store, party: ledger),
      ),
    );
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
          if (!_favourites.add(ledger.name)) {
            _favourites.remove(ledger.name);
          }
        });
      case 'excel':
        showDemoMessage(context, 'Excel export is not available in this demo.');
    }
  }

  Future<void> _showNotes(BuildContext context, PartyRecord ledger) async {
    final controller = TextEditingController();
    final activities = List<String>.of(_notes[ledger.name] ?? const []);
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
            _notes[ledger.name] = List.of(activities);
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
}
