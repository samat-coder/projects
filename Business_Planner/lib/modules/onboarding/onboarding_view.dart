import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Dynamic Background Image (Cross-fades on currentPage change)
          Obx(() {
            final item = controller.items[controller.currentPage.value];
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              transitionBuilder: (child, animation) {
                final scale = Tween<double>(begin: 1.06, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                );
                final opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic),
                );
                return FadeTransition(
                  opacity: opacity,
                  child: ScaleTransition(
                    scale: scale,
                    child: child,
                  ),
                );
              },
              child: Container(
                key: ValueKey(item.image),
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(item.image),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          }),

          // 2. Invisible PageView for swipe detection
          PageView.builder(
            controller: controller.pageController,
            itemCount: controller.items.length,
            onPageChanged: controller.onPageChanged,
            itemBuilder: (context, index) => const SizedBox.expand(),
          ),

          // 3. Animated Text Content (Reactive to PageView)
          Positioned(
            left: 24,
            right: 24,
            bottom: 240,
            child: IgnorePointer(
              child: Obx(() {
                final item = controller.items[controller.currentPage.value];
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 700),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0.0, 0.25),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ));
                    final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOutCubic,
                      ),
                    );
                    return FadeTransition(
                      opacity: fade,
                      child: SlideTransition(
                        position: slide,
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    key: ValueKey(controller.currentPage.value),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 18,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          // 4. Static Indicators
          Positioned(
            bottom: 180,
            left: 24,
            child: Obx(
              () => Row(
                children: List.generate(
                  controller.items.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 8),
                    width: controller.currentPage.value == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: controller.currentPage.value == index
                          ? const Color(0xFF4A72FF)
                          : Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 5. Static Fixed Buttons
          Positioned(
            right: 24,
            bottom: 60,
            child: Obx(() {
              final isLast =
                  controller.currentPage.value == controller.items.length - 1;
              final item = controller.items[controller.currentPage.value];

              return ElevatedButton(
                onPressed: controller.next,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A72FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                ),
                child: Text(
                  isLast ? 'Start' : (item.nextLabel ?? 'Next'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                   // color:
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 12),
          Positioned(
            top: 60,
            left: 20,
            child: Obx(() {
              final isLast =
                  controller.currentPage.value == controller.items.length - 1;

              if (isLast) return const SizedBox(); // ❌ hide on last page

              final item = controller.items[controller.currentPage.value];

              return GestureDetector(
                onTap: controller.skip,
                child: Text(
                  item.skipLabel ?? 'Skip',
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.9),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
