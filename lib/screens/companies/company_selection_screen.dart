import 'package:flutter/material.dart';

import '../../data/demo_store.dart';

class CompanySelectionScreen extends StatefulWidget {
  const CompanySelectionScreen({required this.store, super.key});

  final DemoStore store;

  @override
  State<CompanySelectionScreen> createState() => _CompanySelectionScreenState();
}

class _CompanySelectionScreenState extends State<CompanySelectionScreen> {
  final search = TextEditingController();
  String query = '';
  bool isSearching = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final companies = widget.store.companies
        .where((company) => company.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: isSearching
            ? TextField(
                controller: search,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search companies',
                  border: InputBorder.none,
                  filled: false,
                ),
                onChanged: (value) => setState(() => query = value.trim()),
              )
            : const Text(
                'Select Company',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
        actions: [
          IconButton(
            tooltip: isSearching ? 'Close search' : 'Search companies',
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                query = '';
                search.clear();
              });
            },
            icon: Icon(isSearching ? Icons.close : Icons.search),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            color: colors.surfaceContainerHighest,
            child: Text(
              'My Companies',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: companies.isEmpty
                ? Center(
                    child: Text(
                      'No companies found',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    itemCount: companies.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: 5,
                      endIndent: 5,
                      color:
                          Theme.of(context).dividerTheme.color ??
                          colors.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final company = companies[index];
                      final isSelected = company == widget.store.company;
                      return ListTile(
                        contentPadding: const EdgeInsets.only(
                          left: 12,
                          right: 4,
                        ),
                        minVerticalPadding: 8,
                        title: Text(
                          company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          isSelected
                              ? 'Synced ${widget.store.lastSync}'
                              : 'Not synced in this demo',
                          style: TextStyle(
                            color: isSelected ? colors.primary : colors.error,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Company options',
                          icon: Icon(Icons.more_vert, color: colors.onSurface),
                          onSelected: (action) =>
                              _handleCompanyAction(company, action),
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'info', child: Text('Info')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                        onTap: () => _selectCompany(company),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _selectCompany(String company) {
    widget.store.selectCompany(company);
    Navigator.pop(context);
  }

  void _handleCompanyAction(String company, String action) {
    if (action == 'info') {
      _showCompanyInformation(company);
      return;
    }
    _confirmDeleteCompany(company);
  }

  void _showCompanyInformation(String company) {
    final isSelected = company == widget.store.company;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CompanyInformationSheet(
        company: company,
        lastSync: isSelected
            ? widget.store.lastSync
            : 'Not synced in this demo',
        syncStatus: isSelected ? 'Completed (demo)' : 'Not synced in this demo',
      ),
    );
  }

  Future<void> _confirmDeleteCompany(String company) async {
    final isLastCompany = widget.store.companies.length <= 1;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline, color: colors.error),
          title: const Text('Delete company?'),
          content: Text(
            isLastCompany
                ? 'At least one company must remain in the demo list.'
                : 'Remove "$company" from the demo company list? This does not '
                      'delete data from an accounting service.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: isLastCompany
                  ? null
                  : () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;
    if (!widget.store.removeCompany(company)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete this company.')),
      );
      return;
    }

    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$company removed from the demo list.')),
    );
  }
}

class _CompanyInformationSheet extends StatelessWidget {
  const _CompanyInformationSheet({
    required this.company,
    required this.lastSync,
    required this.syncStatus,
  });

  final String company;
  final String lastSync;
  final String syncStatus;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final details = <(String, String)>[
      ('Company', company),
      ('Start From', 'Not configured in demo'),
      ('Sync From', 'Not configured in demo'),
      ('Last Sync', lastSync),
      ('Data path', 'Demo workspace'),
      ('Created', 'Demo dataset'),
      ('Sync Status', syncStatus),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Company Information',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Close company information',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Divider(color: colors.outlineVariant),
          const SizedBox(height: 4),
          for (final (label, value) in details)
            _CompanyInformationRow(label: label, value: value),
        ],
      ),
    );
  }
}

class _CompanyInformationRow extends StatelessWidget {
  const _CompanyInformationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            '$label :',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}
