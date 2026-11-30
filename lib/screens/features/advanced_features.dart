import 'package:flutter/material.dart';

import '../../data/demo_store.dart';
import 'backup_reminder_screens.dart';
import 'company_screens.dart';
import 'compliance_screens.dart';
import 'inventory_screens.dart';
import 'team_screens.dart';
export 'backup_reminder_screens.dart';
export 'company_screens.dart';
export 'compliance_screens.dart';
export 'feature_components.dart';
export 'inventory_screens.dart';
export 'team_screens.dart';

class AdvancedFeatureScreen extends StatelessWidget {
  const AdvancedFeatureScreen({
    required this.title,
    required this.store,
    super.key,
  });
  final String title;
  final DemoStore store;

  @override
  Widget build(BuildContext context) => switch (title) {
    'GST invoices' => InvoiceDesignerScreen(store: store),
    'E-Invoice' => EInvoiceScreen(store: store),
    'E-Way Bill' => EWayBillScreen(store: store),
    'Data Backup' => BackupScreen(store: store),
    'Reminders' => RemindersScreen(store: store),
    'Attendance' => AttendanceScreen(store: store),
    'Users & access' => UsersAccessScreen(store: store),
    'Company settings' => CompanySettingsScreen(store: store),
    'Inventory' => InventoryScreen(store: store),
    'Physical Stock' => PhysicalStockScreen(store: store),
    'Stock Journal' => StockJournalScreen(store: store),
    'Checker Maker' => CheckerMakerScreen(store: store),
    'Notifications' => NotificationsScreen(store: store),
    'Sales Tracking' => SalesTrackingScreen(store: store),
    'Subscription' => const SubscriptionScreen(),
    'Support' => const SupportScreen(),
    _ => CompanySettingsScreen(store: store),
  };
}
