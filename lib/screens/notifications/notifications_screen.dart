import 'package:flutter/material.dart';
import '../../data/demo_store.dart';
import '../../widgets/demo_store_builder.dart';
import '../../widgets/notification_list_card.dart';
import '../../widgets/screen_components.dart';
import '../features/feature_components.dart' show FeaturePage, SummaryCard;

Future<void> openNotificationsScreen(BuildContext context, DemoStore store) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(store: store),
      ),
    );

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
          NotificationListCard(
            notification: item,
            onTap: () => store.markNotificationRead(item),
          ),
        const DemoNotice(
          message:
              'Demo mode: actions update only the sample data on this device.',
        ),
      ],
    ),
  );
}
