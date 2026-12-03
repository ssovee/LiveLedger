import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/demo_store.dart';
import 'app_card.dart';
import 'screen_components.dart';

class NotificationListCard extends StatelessWidget {
  const NotificationListCard({
    required this.notification,
    required this.onTap,
    super.key,
  });

  final DemoNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: AppIconBadge(
        backgroundColor: notification.read
            ? LedgerColors.surfaceNeutralSelected
            : LedgerColors.positiveSurface,
        icon: _iconFor(notification.title),
        iconColor: notification.read ? muted : brandGreen,
        iconSize: 19,
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: notification.read ? FontWeight.w400 : FontWeight.w600,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        '${notification.message}\n${notification.time}',
        style: const TextStyle(color: muted, fontSize: 10, height: 1.5),
      ),
      isThreeLine: true,
      onTap: onTap,
    ),
  );

  IconData _iconFor(String title) {
    final value = title.toLowerCase();
    if (value.contains('payment')) return Icons.payments_outlined;
    if (value.contains('backup')) return Icons.backup_outlined;
    if (value.contains('reminder')) return Icons.notifications_active_outlined;
    if (value.contains('sync')) return Icons.sync_rounded;
    if (value.contains('voucher')) return Icons.receipt_long_outlined;
    return Icons.notifications_none_rounded;
  }
}
