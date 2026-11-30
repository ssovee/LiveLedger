import 'package:flutter/material.dart';

import '../data/demo_store.dart';

class DemoStoreBuilder extends StatelessWidget {
  const DemoStoreBuilder({
    super.key,
    required this.store,
    required this.builder,
  });

  final DemoStore store;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => builder(context),
  );
}
