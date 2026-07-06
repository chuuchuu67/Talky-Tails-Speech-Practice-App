import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PageBackground extends StatelessWidget {
  final Widget child;

  const PageBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.backgroundWhite,
      child: child,
    );
  }
}