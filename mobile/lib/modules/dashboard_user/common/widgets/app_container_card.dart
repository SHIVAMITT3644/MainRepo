import 'package:flutter/material.dart';

class AppContainerCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color backgroundColor;
  final double borderRadius;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;
  final double? width;

  const AppContainerCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.backgroundColor = Colors.white,
    this.borderRadius = 20,
    this.border,
    this.boxShadow,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
       
      width: width,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ??
            Border.all(
              color: const Color(0xFFE5E5E5),
              width: 1,
            ),
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
