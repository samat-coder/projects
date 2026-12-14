import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AppLoadingIndicator extends StatelessWidget {
  final double size;
  
  const AppLoadingIndicator({
    super.key,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/images/Trail loading.json',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
