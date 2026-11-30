import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.shadowColor,
    this.surfaceTintColor,
    this.elevation,
    this.shape,
    this.margin = EdgeInsets.zero,
    this.clipBehavior,
    this.semanticContainer = true,
    this.borderOnForeground = true,
  });

  final Widget child;
  final Color? color;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final double? elevation;
  final ShapeBorder? shape;
  final EdgeInsetsGeometry margin;
  final Clip? clipBehavior;
  final bool semanticContainer;
  final bool borderOnForeground;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    shadowColor: shadowColor,
    surfaceTintColor: surfaceTintColor,
    elevation: elevation,
    shape: shape,
    margin: margin,
    clipBehavior: clipBehavior,
    semanticContainer: semanticContainer,
    borderOnForeground: borderOnForeground,
    child: child,
  );
}
