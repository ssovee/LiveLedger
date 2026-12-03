import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import 'feature_components.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) => FeaturePage(
      title: 'Data Backup',
      children: [
        SummaryCard(
          title: 'Last backup',
          value: widget.store.backups.first.date,
          footnote: 'Company data · ${widget.store.backups.first.size}',
          icon: Icons.backup_outlined,
        ),
        const SizedBox(height: 10),
        SwitchListTile(
          tileColor: LedgerColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Automatic daily backup',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('Run after company data syncs'),
          value: widget.store.automaticBackup,
          onChanged: (value) =>
              setState(() => widget.store.automaticBackup = value),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              widget.store.addBackup();
              showDemoMessage(context, 'Demo backup completed.');
            },
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Back up now'),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeading('Backup history'),
        for (final backup in widget.store.backups)
          AppCard(
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              leading: const Icon(
                Icons.check_circle_outline,
                color: brandGreen,
              ),
              title: Text(backup.date),
              subtitle: Text('${backup.status} · ${backup.size}'),
              trailing: IconButton(
                tooltip: 'Email backup',
                onPressed: () =>
                    showDemoMessage(context, 'A demo backup email was queued.'),
                icon: const Icon(Icons.email_outlined),
              ),
            ),
          ),
        const SizedBox(height: 12),
        const DemoNotice(
          message:
              'Demo mode: actions update only the sample data on this device.',
        ),
      ],
    ),
  );
}

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) => FeaturePage(
      title: 'Payment reminders',
      children: [
        SwitchListTile(
          tileColor: LedgerColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Automatic reminders',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('Track overdue balances for this company'),
          value: widget.store.remindersEnabled,
          onChanged: (value) =>
              setState(() => widget.store.remindersEnabled = value),
        ),
        const SizedBox(height: 12),
        const SectionHeading('Send a reminder'),
        for (final party in widget.store.parties.where(
          (item) => item.group == 'Sundry Debtors',
        ))
          AppCard(
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              title: Text(
                party.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${formatRupees(party.amount)} due · ${party.age} overdue',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
              trailing: PopupMenuButton<String>(
                tooltip: 'Send reminder',
                onSelected: (method) {
                  widget.store.sendReminder(party, method);
                  showDemoMessage(
                    context,
                    '$method reminder recorded in the demo.',
                  );
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'WhatsApp', child: Text('WhatsApp')),
                  PopupMenuItem(value: 'SMS', child: Text('SMS')),
                  PopupMenuItem(value: 'Email', child: Text('Email')),
                ],
                child: const Icon(Icons.send_outlined, color: brandGreen),
              ),
            ),
          ),
        const SizedBox(height: 15),
        const SectionHeading('Reminder activity'),
        for (final reminder in widget.store.reminders)
          AppCard(
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              leading: const Icon(
                Icons.notifications_active_outlined,
                color: brandGreen,
              ),
              title: Text(reminder.party),
              subtitle: Text('${reminder.method} · ${reminder.status}'),
              trailing: Text(
                formatRupees(reminder.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        const DemoNotice(
          message:
              'Demo mode: actions update only the sample data on this device.',
        ),
      ],
    ),
  );
}
