import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

IconData voucherIcon(String type) => switch (type) {
  'Sales' => Icons.point_of_sale_outlined,
  'Receipt' => Icons.call_received,
  'Payment' => Icons.call_made,
  'Purchase' => Icons.shopping_bag_outlined,
  _ => Icons.menu_book_outlined,
};

Color voucherTint(String type) => switch (type) {
  'Sales' => brandGreen,
  'Receipt' => const Color(0xFF4387CF),
  'Payment' => const Color(0xFFE29B2D),
  'Purchase' => const Color(0xFF855BD1),
  _ => const Color(0xFF2E9E9A),
};
