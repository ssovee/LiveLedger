import 'package:flutter/foundation.dart';

const demoVoucherTypes = <String>[
  'Sales Order',
  'Delivery Note',
  'Sales',
  'Receipt',
  'Credit Note',
  'Purchase Order',
  'Receipt Note',
  'Purchase',
  'Payment',
  'Debit Note',
  'Quotation',
  'Journal',
  'Contra',
  'Stock Journal',
  'Physical Stock',
];

class DemoStore extends ChangeNotifier {
  String company = 'Aarav Traders';
  final companies = <String>[
    'Aarav Traders',
    'Northstar Components',
    'Mira Retail',
  ];
  final parties = <PartyRecord>[
    PartyRecord('Shree Ganesh Stores', 'Sundry Debtors', 82400, '14 days'),
    PartyRecord('Mehta Electricals', 'Sundry Debtors', 53200, '21 days'),
    PartyRecord('Kavya Distributors', 'Sundry Creditors', 41800, '8 days'),
    PartyRecord('Om Sai Hardware', 'Sundry Debtors', 36750, '31 days'),
    PartyRecord('R K Packaging', 'Sundry Creditors', 28900, '12 days'),
  ];
  final vouchers = <VoucherRecord>[
    VoucherRecord(
      'Sales',
      'INV-2406',
      'Shree Ganesh Stores',
      18600,
      'Today, 10:42 AM',
      item: 'LED Panel 18W',
      quantity: 20,
    ),
    VoucherRecord(
      'Receipt',
      'REC-1183',
      'Mehta Electricals',
      12000,
      'Today, 9:16 AM',
    ),
    VoucherRecord(
      'Purchase',
      'PUR-0784',
      'R K Packaging',
      8650,
      'Yesterday, 4:38 PM',
      item: 'Corrugated Box',
      quantity: 50,
    ),
    VoucherRecord(
      'Payment',
      'PAY-0527',
      'Kavya Distributors',
      7500,
      'Yesterday, 1:05 PM',
    ),
  ];
  final items = <ItemRecord>[
    ItemRecord(
      'LED Panel 18W',
      'ITM-1001',
      'Lighting',
      148,
      'pcs',
      425,
      'Main Godown',
      'LOT-26A',
    ),
    ItemRecord(
      'Copper Wire 1.5mm',
      'ITM-1002',
      'Electrical',
      82,
      'coil',
      920,
      'Main Godown',
      'LOT-25C',
    ),
    ItemRecord(
      'PVC Conduit 20mm',
      'ITM-1003',
      'Electrical',
      265,
      'm',
      34,
      'Sector 18 Store',
      'LOT-26B',
    ),
    ItemRecord(
      'Corrugated Box',
      'ITM-1004',
      'Packaging',
      510,
      'pcs',
      18,
      'Main Godown',
      'LOT-25D',
    ),
    ItemRecord(
      'Ceiling Fan 1200mm',
      'ITM-1005',
      'Appliances',
      27,
      'pcs',
      2450,
      'Sector 18 Store',
      'LOT-26C',
    ),
    ItemRecord(
      'Switch 6A',
      'ITM-1006',
      'Electrical',
      14,
      'pcs',
      42,
      'Main Godown',
      'LOT-26D',
    ),
  ];
  final backups = <BackupRecord>[
    BackupRecord('Today, 8:00 AM', 'Completed', '248 MB'),
    BackupRecord('Yesterday, 8:00 AM', 'Completed', '247 MB'),
    BackupRecord('23 Jun 2026, 8:00 AM', 'Completed', '247 MB'),
  ];
  final reminders = <ReminderRecord>[
    ReminderRecord('Shree Ganesh Stores', 82400, 'WhatsApp', 'Due today'),
    ReminderRecord('Mehta Electricals', 53200, 'SMS', 'Sent yesterday'),
  ];
  final users = <AccessUser>[
    AccessUser('Aarav Mehta', 'Admin', 'aarav@example.test', true, true, true),
    AccessUser(
      'Priya Sharma',
      'Sales Manager',
      'priya@example.test',
      true,
      true,
      false,
    ),
    AccessUser(
      'Rohan Verma',
      'Accountant',
      'rohan@example.test',
      true,
      false,
      false,
    ),
  ];
  final approvals = <ApprovalRecord>[
    ApprovalRecord(
      'SAL-2408',
      'Sales',
      'Metro Lights',
      42600,
      'Today, 11:20 AM',
    ),
    ApprovalRecord(
      'PUR-0787',
      'Purchase',
      'Bright Electricals',
      31800,
      'Today, 10:05 AM',
    ),
    ApprovalRecord(
      'PAY-0529',
      'Payment',
      'Kavya Distributors',
      8900,
      'Yesterday, 4:16 PM',
    ),
  ];
  final notifications = <DemoNotification>[
    DemoNotification(
      'Payment received',
      'Mehta Electricals · ₹12,000',
      'Today, 9:16 AM',
    ),
    DemoNotification(
      'Backup completed',
      'Your company data is backed up.',
      'Today, 8:00 AM',
    ),
    DemoNotification(
      'Outstanding reminder',
      '3 parties have overdue bills.',
      'Yesterday, 6:30 PM',
    ),
  ];

  bool remindersEnabled = true;
  bool automaticBackup = true;
  bool punchedIn = false;
  bool showGstInInvoice = true;
  bool showBankDetails = true;
  String invoiceTemplate = 'Modern Green';
  String lastSync = 'Today, 10:42 AM';
  String attendanceSince = '';
  String selectedGodown = 'All godowns';

  double get receivableTotal => parties
      .where((party) => party.group == 'Sundry Debtors')
      .fold(0, (sum, party) => sum + party.amount);

  double get payableTotal => parties
      .where((party) => party.group == 'Sundry Creditors')
      .fold(0, (sum, party) => sum + party.amount);

  int get unreadNotifications =>
      notifications.where((item) => !item.read).length;

  void selectCompany(String value) {
    company = value;
    notifyListeners();
  }

  void addCompany(String value) {
    if (value.trim().isEmpty || companies.contains(value.trim())) return;
    companies.add(value.trim());
    company = value.trim();
    notifyListeners();
  }

  bool removeCompany(String value) {
    if (companies.length <= 1 || !companies.remove(value)) return false;
    if (company == value) company = companies.first;
    notifyListeners();
    return true;
  }

  void addUser(AccessUser user) {
    users.add(user);
    notifyListeners();
  }

  void addVoucher(VoucherRecord voucher) {
    vouchers.insert(0, voucher);
    approvals.insert(
      0,
      ApprovalRecord(
        voucher.number,
        voucher.type,
        voucher.party,
        voucher.amount,
        'Just now',
      ),
    );
    final stockIndex = items.indexWhere(
      (item) => item.name == voucher.item && item.godown == voucher.godown,
    );
    if (stockIndex >= 0 && {'Sales', 'Delivery Note'}.contains(voucher.type)) {
      final item = items[stockIndex];
      items[stockIndex] = item.copyWith(
        quantity: (item.quantity - voucher.quantity * voucher.unitFactor)
            .clamp(0, double.infinity)
            .toDouble(),
      );
    } else if (stockIndex >= 0 &&
        {'Purchase', 'Receipt Note'}.contains(voucher.type)) {
      final item = items[stockIndex];
      items[stockIndex] = item.copyWith(
        quantity: item.quantity + voucher.quantity * voucher.unitFactor,
      );
    }
    notifications.insert(
      0,
      DemoNotification(
        'Voucher created',
        '${voucher.type} · ${voucher.number}',
        'Just now',
      ),
    );
    notifyListeners();
  }

  void updateVoucher(VoucherRecord previous, VoucherRecord updated) {
    final index = vouchers.indexOf(previous);
    if (index < 0) return;
    vouchers[index] = updated;
    if (previous.status != 'Cancelled' && updated.status == 'Cancelled') {
      final stockIndex = items.indexWhere(
        (item) => item.name == previous.item && item.godown == previous.godown,
      );
      if (stockIndex >= 0 &&
          {'Sales', 'Delivery Note'}.contains(previous.type)) {
        final item = items[stockIndex];
        items[stockIndex] = item.copyWith(
          quantity: item.quantity + previous.quantity * previous.unitFactor,
        );
      } else if (stockIndex >= 0 &&
          {'Purchase', 'Receipt Note'}.contains(previous.type)) {
        final item = items[stockIndex];
        items[stockIndex] = item.copyWith(
          quantity: (item.quantity - previous.quantity * previous.unitFactor)
              .clamp(0, double.infinity)
              .toDouble(),
        );
      }
    }
    notifyListeners();
  }

  void collect(PartyRecord party, double amount) {
    final index = parties.indexOf(party);
    if (index < 0 || amount <= 0 || amount > party.amount) return;
    parties[index] = party.copyWith(amount: party.amount - amount);
    reminders.insert(
      0,
      ReminderRecord(party.name, amount, 'Receipt', 'Collected just now'),
    );
    notifyListeners();
  }

  void pay(PartyRecord party, double amount) {
    final index = parties.indexOf(party);
    if (index < 0 ||
        party.group != 'Sundry Creditors' ||
        amount <= 0 ||
        amount > party.amount) {
      return;
    }
    parties[index] = party.copyWith(amount: party.amount - amount);
    reminders.insert(
      0,
      ReminderRecord(party.name, amount, 'Payment', 'Paid just now'),
    );
    vouchers.insert(
      0,
      VoucherRecord(
        'Payment',
        'PAY-${DateTime.now().millisecondsSinceEpoch % 10000}',
        party.name,
        amount,
        'Just now',
      ),
    );
    notifyListeners();
  }

  void adjustStock(ItemRecord item, double quantity) {
    final index = items.indexOf(item);
    if (index < 0) return;
    items[index] = item.copyWith(quantity: quantity);
    notifyListeners();
  }

  void addItem(ItemRecord item) {
    items.add(item);
    notifyListeners();
  }

  void transferStock(ItemRecord item, double quantity, String destination) {
    final index = items.indexOf(item);
    if (index < 0 ||
        quantity <= 0 ||
        quantity > item.quantity ||
        destination == item.godown) {
      return;
    }
    if (quantity == item.quantity) {
      items[index] = item.copyWith(godown: destination);
    } else {
      items[index] = item.copyWith(quantity: item.quantity - quantity);
      items.add(item.copyWith(quantity: quantity, godown: destination));
    }
    notifyListeners();
  }

  void addBackup() {
    backups.insert(0, BackupRecord('Just now', 'Completed', '248 MB'));
    notifications.insert(
      0,
      DemoNotification('Backup completed', 'Demo backup finished.', 'Just now'),
    );
    notifyListeners();
  }

  void sendReminder(PartyRecord party, String method) {
    reminders.insert(
      0,
      ReminderRecord(party.name, party.amount, method, 'Sent just now'),
    );
    notifyListeners();
  }

  void togglePunch() {
    punchedIn = !punchedIn;
    attendanceSince = punchedIn ? 'Today, 9:02 AM' : '';
    notifyListeners();
  }

  void setApproval(ApprovalRecord record, String status) {
    final index = approvals.indexOf(record);
    if (index < 0) return;
    approvals[index] = record.copyWith(status: status);
    notifyListeners();
  }

  void updateUser(AccessUser user, AccessUser updated) {
    final index = users.indexOf(user);
    if (index < 0) return;
    users[index] = updated;
    notifyListeners();
  }

  void markNotificationRead(DemoNotification item) {
    final index = notifications.indexOf(item);
    if (index < 0) return;
    notifications[index] = item.copyWith(read: true);
    notifyListeners();
  }

  void syncNow() {
    lastSync = 'Just now';
    notifications.insert(
      0,
      DemoNotification(
        'Sync completed',
        '$company demo data is up to date.',
        'Just now',
      ),
    );
    notifyListeners();
  }
}

class PartyRecord {
  const PartyRecord(this.name, this.group, this.amount, this.age);
  final String name;
  final String group;
  final double amount;
  final String age;

  PartyRecord copyWith({double? amount}) =>
      PartyRecord(name, group, amount ?? this.amount, age);
}

class VoucherRecord {
  const VoucherRecord(
    this.type,
    this.number,
    this.party,
    this.amount,
    this.time, {
    this.item = 'General entry',
    this.quantity = 1,
    this.unit = 'pcs',
    this.godown = 'Main Godown',
    this.batch = 'LOT-26A',
    this.status = 'Pending sync',
    this.shippingAddress = '',
    this.gstRate = 18,
    this.unitFactor = 1,
    this.paymentMode = '',
    this.narration = '',
  });
  final String type, number, party, time, item, unit, godown, batch, status;
  final String shippingAddress;
  final String paymentMode, narration;
  final double amount, quantity;
  final double gstRate;
  final double unitFactor;

  VoucherRecord copyWith({String? party, String? status, double? amount}) =>
      VoucherRecord(
        type,
        number,
        party ?? this.party,
        amount ?? this.amount,
        time,
        item: item,
        quantity: quantity,
        unit: unit,
        godown: godown,
        batch: batch,
        status: status ?? this.status,
        shippingAddress: shippingAddress,
        gstRate: gstRate,
        unitFactor: unitFactor,
        paymentMode: paymentMode,
        narration: narration,
      );
}

class ItemRecord {
  const ItemRecord(
    this.name,
    this.code,
    this.category,
    this.quantity,
    this.unit,
    this.rate,
    this.godown,
    this.batch,
  );
  final String name, code, category, unit, godown, batch;
  final double quantity, rate;

  ItemRecord copyWith({double? quantity, String? godown}) => ItemRecord(
    name,
    code,
    category,
    quantity ?? this.quantity,
    unit,
    rate,
    godown ?? this.godown,
    batch,
  );
}

class BackupRecord {
  const BackupRecord(this.date, this.status, this.size);
  final String date, status, size;
}

class ReminderRecord {
  const ReminderRecord(this.party, this.amount, this.method, this.status);
  final String party, method, status;
  final double amount;
}

class AccessUser {
  const AccessUser(
    this.name,
    this.role,
    this.email,
    this.canView,
    this.canCreate,
    this.canApprove,
  );
  final String name, role, email;
  final bool canView, canCreate, canApprove;

  AccessUser copyWith({bool? canView, bool? canCreate, bool? canApprove}) =>
      AccessUser(
        name,
        role,
        email,
        canView ?? this.canView,
        canCreate ?? this.canCreate,
        canApprove ?? this.canApprove,
      );
}

class ApprovalRecord {
  const ApprovalRecord(
    this.number,
    this.type,
    this.party,
    this.amount,
    this.time, {
    this.status = 'Awaiting review',
  });
  final String number, type, party, time, status;
  final double amount;

  ApprovalRecord copyWith({String? status}) => ApprovalRecord(
    number,
    type,
    party,
    amount,
    time,
    status: status ?? this.status,
  );
}

class DemoNotification {
  const DemoNotification(
    this.title,
    this.message,
    this.time, {
    this.read = false,
  });
  final String title, message, time;
  final bool read;

  DemoNotification copyWith({bool? read}) =>
      DemoNotification(title, message, time, read: read ?? this.read);
}
