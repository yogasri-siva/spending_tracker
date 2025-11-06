import 'package:flutter/material.dart';

import '../core/constants.dart';

/// A simple container with a surface colour and rounded corners.  Use this to
/// wrap content in cards without worrying about margin and padding.
class CardContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const CardContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: padding,
      child: child,
    );
  }
}