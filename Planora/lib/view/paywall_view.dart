import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/paywall_view_model.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PaywallView extends StatelessWidget {
  const PaywallView({super.key});

  @override
  Widget build(BuildContext context) {
    // Register controller dynamically if not already bound
    final controller = Get.put(PaywallViewModel());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor = isDark ? const Color(0xFF08111F) : AppColors.background;
    final Color cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final Color titleColor = isDark ? const Color(0xFFF8FAFC) : AppColors.darkText;
    final Color bodyColor = isDark ? const Color(0xFFE2E8F0) : AppColors.darkText;
    final Color mutedColor = isDark ? const Color(0xFF94A3B8) : AppColors.softText;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Background Gradient Glow
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.18),
                    blurRadius: 100,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEC4899).withValues(alpha: 0.12),
                    blurRadius: 100,
                  ),
                ],
              ),
            ),
          ),

          // Content Scroll
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Top Close button
                SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                      child: IconButton(
                        icon: Icon(Icons.close, color: titleColor),
                        onPressed: () => Get.back(),
                      ),
                    ),
                  ),
                ),

                // Header section
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          size: 48,
                          color: Color(0xFF6366F1),
                        ),
                      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                      const SizedBox(height: 16),
                      Text(
                        'Unlock Planora Premium',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 8),
                      Text(
                        'Achieve 10x focus with unlimited AI tools',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),

                // Premium benefits list
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildBenefitRow(
                        Icons.block_flipped,
                        '100% Ad-Free Experience',
                        'Focus entirely on your goals without interrupts',
                        bodyColor,
                        mutedColor,
                      ),
                      const SizedBox(height: 16),
                      _buildBenefitRow(
                        Icons.chat_bubble_outline_rounded,
                        'Unlimited AI Assist',
                        'Ask AI to schedule, optimize & explain tasks',
                        bodyColor,
                        mutedColor,
                      ),
                      const SizedBox(height: 16),
                      _buildBenefitRow(
                        Icons.notifications_active_outlined,
                        'Custom Notification Sounds',
                        'Choose high-impact alert sounds for high tasks',
                        bodyColor,
                        mutedColor,
                      ),
                      const SizedBox(height: 16),
                      _buildBenefitRow(
                        Icons.analytics_outlined,
                        'Advanced Analytics & Insights',
                        'Gain deep productivity stats and tracking logs',
                        bodyColor,
                        mutedColor,
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),

                // Pricing products selector
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Obx(() {
                      if (controller.isBusy) {
                        return const Center(
                          child: CircularProgressIndicator(color: Color(0xFF6366F1)),
                        );
                      }

                      // Fallback dummy models if no products are loaded from Google Play / App Store (development environment)
                      if (controller.products.isEmpty) {
                        return _buildMockSelector(controller, cardColor, titleColor, bodyColor, mutedColor);
                      }

                      return Column(
                        children: controller.products.map((product) {
                          final isSelected = controller.selectedProduct.value?.id == product.id;
                          return _buildProductOption(
                            product,
                            isSelected,
                            controller,
                            cardColor,
                            titleColor,
                            bodyColor,
                            mutedColor,
                          );
                        }).toList(),
                      );
                    }),
                  ),
                ),

                // Purchase Actions & legal text
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Obx(() {
                          if (controller.isBusy) return const SizedBox.shrink();
                          return SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6366F1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                              ),
                              onPressed: () => controller.buySelectedProduct(),
                              child: const Text(
                                'Continue to Upgrade',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ).animate().scale(duration: 400.ms, curve: Curves.easeOutCubic);
                        }),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () => controller.restorePurchases(),
                            child: Text(
                              'Restore Purchases',
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(
                          'Subscriptions will automatically renew unless canceled 24 hours prior to renewal. Manage subscriptions via your Account Settings.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedColor.withValues(alpha: 0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBenefitRow(
    IconData icon,
    String title,
    String description,
    Color titleColor,
    Color descColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF6366F1).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF6366F1)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: descColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.02, end: 0);
  }

  Widget _buildProductOption(
    ProductDetails product,
    bool isSelected,
    PaywallViewModel controller,
    Color cardColor,
    Color titleColor,
    Color bodyColor,
    Color mutedColor,
  ) {
    final isYearly = product.id == 'com.hr28elor.yearly';
    final isWeekly = product.id == 'com.hr28elor.weekly';

    String typeLabel = isYearly ? 'Yearly Access' : (isWeekly ? 'Weekly Access' : 'Premium Plan');
    String tagText = isYearly ? '3-Day Free Trial • Best Value' : '';

    return InkWell(
      onTap: () => controller.selectProduct(product),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF6366F1) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? const Color(0xFF6366F1).withValues(alpha: 0.1) 
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tagText.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '3-Day Free Trial • Best Value',
                        style: TextStyle(
                          color: Color(0xFF6366F1),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    typeLabel,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.description,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              product.price,
              style: TextStyle(
                color: titleColor,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Beautiful local fallback cards for simulators / test runs
  Widget _buildMockSelector(
    PaywallViewModel controller,
    Color cardColor,
    Color titleColor,
    Color bodyColor,
    Color mutedColor,
  ) {
    return Column(
      children: [
        // Mock Weekly Plan
        _buildMockCard(
          title: 'Weekly Access',
          description: 'Unlock all features for 1 week',
          price: '\$4.99',
          subtitle: 'Billing weekly',
          isSelected: controller.selectedProduct.value == null || 
              controller.selectedProduct.value?.id == 'com.hr28elor.weekly',
          onTap: () {
            final dummyProduct = ProductDetails(
              id: 'com.hr28elor.weekly',
              title: 'Weekly Access',
              description: 'Unlock all features for 1 week',
              price: '\$4.99',
              rawPrice: 4.99,
              currencyCode: 'USD',
            );
            controller.selectProduct(dummyProduct);
          },
          cardColor: cardColor,
          titleColor: titleColor,
          mutedColor: mutedColor,
        ),
        const SizedBox(height: 12),
        // Mock Yearly Plan with 3-Day Free Trial
        _buildMockCard(
          title: 'Yearly Access',
          description: 'Complete yearly access',
          price: '\$19.99',
          subtitle: '3-Day Free Trial, then \$19.99/yr',
          tagText: '3-Day Free Trial • Best Value',
          isSelected: controller.selectedProduct.value?.id == 'com.hr28elor.yearly',
          onTap: () {
            final dummyProduct = ProductDetails(
              id: 'com.hr28elor.yearly',
              title: 'Yearly Access',
              description: 'Complete yearly access',
              price: '\$19.99',
              rawPrice: 19.99,
              currencyCode: 'USD',
            );
            controller.selectProduct(dummyProduct);
          },
          cardColor: cardColor,
          titleColor: titleColor,
          mutedColor: mutedColor,
        ),
      ],
    );
  }

  Widget _buildMockCard({
    required String title,
    required String description,
    required String price,
    required String subtitle,
    String? tagText,
    required bool isSelected,
    required VoidCallback onTap,
    required Color cardColor,
    required Color titleColor,
    required Color mutedColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF6366F1) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? const Color(0xFF6366F1).withValues(alpha: 0.1) 
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tagText != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tagText,
                        style: const TextStyle(
                          color: Color(0xFF6366F1),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF6366F1),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              price,
              style: TextStyle(
                color: titleColor,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
