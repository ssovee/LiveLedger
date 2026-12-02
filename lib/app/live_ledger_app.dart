import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/api/business_api_client.dart';
import '../data/auth/auth_session_store.dart';
import '../data/auth/business_auth_service.dart';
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
  final authSessionStore = AuthSessionStore();
  late final BusinessApiClient apiClient;
  BusinessAuthSession? session;
  bool enteredOfflineDemo = false;
  bool isRestoringSession = true;
  AuthSessionPersistenceException? sessionRestoreError;
  bool retryUnauthorizedSessionClear = false;

  @override
  void initState() {
    super.initState();
    apiClient = BusinessApiClient(
      sessionProvider: () => session,
      onUnauthorized: _handleUnauthorized,
    );
    unawaited(_restoreSession());
  }

  @override
  void dispose() {
    apiClient.close();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    try {
      final restoredSession = await authSessionStore.restore();
      if (!mounted) return;
      setState(() {
        session = restoredSession;
        sessionRestoreError = null;
        isRestoringSession = false;
      });
    } on AuthSessionPersistenceException catch (error) {
      if (!mounted) return;
      setState(() {
        sessionRestoreError = error;
        isRestoringSession = false;
      });
    }
  }

  void _retrySessionRestore() {
    setState(() {
      sessionRestoreError = null;
      isRestoringSession = true;
    });
    if (retryUnauthorizedSessionClear) {
      unawaited(_handleUnauthorized());
    } else {
      unawaited(_restoreSession());
    }
  }

  Future<void> _handleUnauthorized() async {
    if (mounted) {
      setState(() {
        isRestoringSession = true;
        sessionRestoreError = null;
      });
    }
    try {
      await authSessionStore.clear();
    } on AuthSessionPersistenceException catch (error) {
      if (!mounted) return;
      setState(() {
        session = null;
        enteredOfflineDemo = false;
        sessionRestoreError = error;
        isRestoringSession = false;
        retryUnauthorizedSessionClear = true;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      session = null;
      enteredOfflineDemo = false;
      sessionRestoreError = null;
      isRestoringSession = false;
      retryUnauthorizedSessionClear = false;
    });
  }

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
    home: isRestoringSession
        ? const Scaffold(body: Center(child: CircularProgressIndicator()))
        : sessionRestoreError != null
        ? _buildSessionRestoreError()
        : session != null || enteredOfflineDemo
        ? DemoShell(store: store, apiClient: apiClient)
        : DemoEntryScreen(
            onAuthenticated: (value) => setState(() => session = value),
            onExploreDemo: () => setState(() => enteredOfflineDemo = true),
            persistSession: authSessionStore.save,
          ),
  );

  Widget _buildSessionRestoreError() => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Could not restore your sign-in',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                sessionRestoreError!.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _retrySessionRestore,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
