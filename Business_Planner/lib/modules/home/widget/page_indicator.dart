import 'package:flutter/material.dart';

class HomePageIndicator extends StatelessWidget {
  const HomePageIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == 0 ? 16 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: index == 0
                ? const Color(0xFF4970FF)
                : const Color(0xFFD0D8EC),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
