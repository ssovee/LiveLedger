import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import 'feature_components.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({required this.store, super.key});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: store,
    builder: (context) => FeaturePage(
      title: 'Attendance & field activity',
      children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const AppIconBadge(
                  radius: 34,
                  icon: Icons.fingerprint,
                  iconSize: 35,
                  iconColor: brandGreen,
                ),
                const SizedBox(height: 12),
                Text(
                  store.punchedIn
                      ? 'You are checked in'
                      : 'You are checked out',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  store.punchedIn
                      ? 'Since ${store.attendanceSince}'
                      : 'Start your workday with a check-in',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: store.togglePunch,
                    icon: Icon(store.punchedIn ? Icons.logout : Icons.login),
                    label: Text(store.punchedIn ? 'Punch out' : 'Punch in'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoRow(
          label: 'Demo location',
          value: 'Sector 135, Noida · GPS not requested',
        ),
        const SizedBox(height: 14),
        const SectionHeading('Recent attendance'),
        const ActivityTile(
          icon: Icons.login,
          title: 'Punch in',
          detail: 'Today, 9:02 AM · Noida office',
        ),
        const ActivityTile(
          icon: Icons.logout,
          title: 'Punch out',
          detail: 'Yesterday, 6:18 PM · Noida office',
        ),
        const ActivityTile(
          icon: Icons.map_outlined,
          title: 'Customer visit',
          detail: 'Yesterday, 2:40 PM · Metro Lights',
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

class UsersAccessScreen extends StatelessWidget {
  const UsersAccessScreen({required this.store, super.key});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: store,
    builder: (context) => FeaturePage(
      title: 'Users & access',
      children: [
        const SummaryCard(
          title: 'Team access',
          value: 'Role based',
          footnote: 'Control who can view, create and approve entries',
          icon: Icons.manage_accounts_outlined,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _addUser(context, store),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add demo user'),
          ),
        ),
        const SizedBox(height: 10),
        for (final user in store.users)
          AppCard(
            margin: const EdgeInsets.only(bottom: 9),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFEAF6E5),
                child: Text(
                  user.name.characters.first,
                  style: const TextStyle(
                    color: brandGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                user.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${user.role} · ${user.email}',
                style: const TextStyle(color: muted, fontSize: 10),
              ),
              children: [
                _permission(
                  store,
                  user,
                  'View company data',
                  user.canView,
                  (value) => user.copyWith(canView: value),
                ),
                _permission(
                  store,
                  user,
                  'Create vouchers',
                  user.canCreate,
                  (value) => user.copyWith(canCreate: value),
                ),
                _permission(
                  store,
                  user,
                  'Approve entries',
                  user.canApprove,
                  (value) => user.copyWith(canApprove: value),
                ),
              ],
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

  Widget _permission(
    DemoStore store,
    AccessUser user,
    String title,
    bool value,
    AccessUser Function(bool) copy,
  ) => SwitchListTile(
    title: Text(title, style: const TextStyle(fontSize: 12)),
    value: value,
    onChanged: (next) => store.updateUser(user, copy(next)),
  );

  Future<void> _addUser(BuildContext context, DemoStore store) async {
    final name = TextEditingController();
    final email = TextEditingController();
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add demo user'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, (
              name.text.trim(),
              email.text.trim(),
            )),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    name.dispose();
    email.dispose();
    if (result != null && result.$1.isNotEmpty) {
      store.addUser(
        AccessUser(result.$1, 'Team member', result.$2, true, false, false),
      );
      if (context.mounted) showDemoMessage(context, 'Demo user added.');
    }
  }
}

class CheckerMakerScreen extends StatelessWidget {
  const CheckerMakerScreen({required this.store, super.key});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: store,
    builder: (context) {
      final waiting = store.approvals
          .where((item) => item.status == 'Awaiting review')
          .toList();
      return FeaturePage(
        title: 'Checker / maker',
        children: [
          SummaryCard(
            title: 'Awaiting review',
            value: '${waiting.length} entries',
            footnote: 'Review a demo entry before marking it complete',
            icon: Icons.fact_check_outlined,
          ),
          const SizedBox(height: 12),
          for (final record in store.approvals)
            AppCard(
              margin: const EdgeInsets.only(bottom: 9),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.party,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        StatusChip(record.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${record.type} · ${record.number} · ${record.time}',
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Text(
                          formatRupees(record.amount),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        if (record.status == 'Awaiting review') ...[
                          TextButton(
                            onPressed: () =>
                                store.setApproval(record, 'Rejected'),
                            child: const Text(
                              'Reject',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () {
                              store.setApproval(record, 'Approved');
                              showDemoMessage(
                                context,
                                'Entry approved in demo.',
                              );
                            },
                            child: const Text('Approve'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          const DemoNotice(
            message: 'Demo mode: actions update only the sample data on this device.',
          ),
        ],
      );
    },
  );
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({required this.store, super.key});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: store,
    builder: (context) => FeaturePage(
      title: 'Notifications',
      children: [
        SummaryCard(
          title: 'Unread',
          value: '${store.unreadNotifications}',
          footnote: 'Payment, backup and sync updates',
          icon: Icons.notifications_none_rounded,
        ),
        const SizedBox(height: 10),
        for (final item in store.notifications)
          AppCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: AppIconBadge(
                backgroundColor: item.read
                    ? const Color(0xFFF0F2F0)
                    : const Color(0xFFEAF6E5),
                icon: notificationIcon(item.title),
                iconColor: item.read ? muted : brandGreen,
                iconSize: 19,
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  fontWeight: item.read ? FontWeight.w400 : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${item.message}\n${item.time}',
                style: const TextStyle(color: muted, fontSize: 10, height: 1.5),
              ),
              isThreeLine: true,
              onTap: () => store.markNotificationRead(item),
            ),
          ),
        const DemoNotice(
          message:
              'Demo mode: actions update only the sample data on this device.',
        ),
      ],
    ),
  );
}
