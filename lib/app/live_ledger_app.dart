import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/demo_store.dart';
import '../screens/auth/entry_screen.dart';
import '../screens/home/home_shell.dart';

class LiveLedgerApp extends StatefulWidget {
  const LiveLedgerApp({super.key});

  @override
  State<LiveLedgerApp> createState() => _LiveLedgerAppState();
}

class _LiveLedgerAppState extends State<LiveLedgerApp> {
  final store = DemoStore();
  bool entered = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Live Ledger',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: brandGreen)
          .copyWith(primary: brandGreen, surface: Colors.white),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF4F6F4),
        hintStyle: const TextStyle(color: muted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    home: entered
        ? DemoShell(store: store)
        : DemoEntryScreen(onEnter: () => setState(() => entered = true)),
  );
}
