import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/model/business_model.dart';

class CreatePlanController extends GetxController {
  final searchController = TextEditingController();
  final customBusinessController = TextEditingController();

  final selectedCategory = 'All'.obs;
  final selectedBusinessId = 'salon'.obs;
  final searchQuery = ''.obs;
  final planName = ''.obs;

  final categories = const [
    'All',
    'Retail',
    'Food',
    'Beauty',
    'Health',
    'Edu',
  ];

  final businessTypes = [
    const BusinessType(
      id: 'custom',
      title: 'Custom Plan',
      subtitle: 'Create your own type',
      icon: Icons.add_rounded,
      tint: Color(0xFFF3F7FF),
      iconColor: Color(0xFF4A7BFF),
      category: 'All',
    ),
    const BusinessType(
      id: 'kirana',
      title: 'Kirana Store',
      subtitle: 'Grocery & daily needs',
      icon: Icons.store_rounded,
      tint: Color(0xFFE8F5E9),
      iconColor: Color(0xFF2E7D32),
      category: 'Retail',
    ),
    const BusinessType(
      id: 'parlour',
      title: 'Parlour',
      subtitle: 'Skin & hair care',
      icon: Icons.face_retouching_natural_rounded,
      tint: Color(0xFFFCE4EC),
      iconColor: Color(0xFFD81B60),
      category: 'Beauty',
    ),
    const BusinessType(
      id: 'xerox',
      title: 'Xerox Shop',
      subtitle: 'Printing & stationery',
      icon: Icons.print_rounded,
      tint: Color(0xFFE3F2FD),
      iconColor: Color(0xFF1976D2),
      category: 'Retail',
    ),
    const BusinessType(
      id: 'jewelry',
      title: 'Jewelry Shop',
      subtitle: 'Gold & ornaments',
      icon: Icons.diamond_rounded,
      tint: Color(0xFFFFFDE7),
      iconColor: Color(0xFFFBC02D),
      category: 'Retail',
    ),
    const BusinessType(
      id: 'salon',
      title: 'Salon',
      subtitle: 'Beauty & grooming',
      icon: Icons.content_cut_rounded,
      tint: Color(0xFFE9F0FF),
      iconColor: Color(0xFF4B7BFF),
      category: 'Beauty',
    ),
    const BusinessType(
      id: 'restaurant',
      title: 'Restaurant',
      subtitle: 'Food & beverage',
      icon: Icons.dinner_dining_outlined,
      tint: Color(0xFFFFF1E8),
      iconColor: Color(0xFFFF8A45),
      category: 'Food',
    ),
    const BusinessType(
      id: 'retail',
      title: 'Retail Shop',
      subtitle: 'Products & goods',
      icon: Icons.shopping_cart_outlined,
      tint: Color(0xFFEAFBF1),
      iconColor: Color(0xFF33C476),
      category: 'Retail',
    ),
    const BusinessType(
      id: 'freelance',
      title: 'IT / Freelance',
      subtitle: 'Tech services',
      icon: Icons.laptop_mac_outlined,
      tint: Color(0xFFF2EDFF),
      iconColor: Color(0xFF9B73FF),
      category: 'All',
    ),
    const BusinessType(
      id: 'clinic',
      title: 'Clinic',
      subtitle: 'Health & wellness',
      icon: Icons.local_hospital_outlined,
      tint: Color(0xFFFFEDF3),
      iconColor: Color(0xFFFF5F95),
      category: 'Health',
    ),
    const BusinessType(
      id: 'coaching',
      title: 'Coaching',
      subtitle: 'Education & training',
      icon: Icons.school_rounded,
      tint: Color(0xFFFFF5E6),
      iconColor: Color(0xFFFFA726),
      category: 'Edu',
    ),
    const BusinessType(
      id: 'tea_stall',
      title: 'Tea Stall',
      subtitle: 'Chai & snacks cart',
      icon: Icons.local_cafe_rounded,
      tint: Color(0xFFFFF3E0),
      iconColor: Color(0xFF795548),
      category: 'Food',
    ),
    const BusinessType(
      id: 'cafe',
      title: 'Cafe',
      subtitle: 'Coffee & light meals',
      icon: Icons.coffee_rounded,
      tint: Color(0xFFFFF8E1),
      iconColor: Color(0xFF6D4C41),
      category: 'Food',
    ),
    const BusinessType(
      id: 'food_truck',
      title: 'Food Truck',
      subtitle: 'Mobile food service',
      icon: Icons.local_shipping_rounded,
      tint: Color(0xFFF3E5F5),
      iconColor: Color(0xFF7B1FA2),
      category: 'Food',
    ),
    const BusinessType(
      id: 'bakery',
      title: 'Bakery',
      subtitle: 'Cakes & breads',
      icon: Icons.cake_rounded,
      tint: Color(0xFFFCE4EC),
      iconColor: Color(0xFFC2185B),
      category: 'Food',
    ),
  ];

  List<BusinessType> get filteredBusinessTypes {
    final category = selectedCategory.value;
    final query = searchQuery.value.trim().toLowerCase();

    Iterable<BusinessType> filtered = businessTypes;

    if (category != 'All') {
      filtered = filtered.where((item) => item.category == category);
    }

    if (query.isNotEmpty) {
      filtered = filtered.where(
        (item) =>
            item.title.toLowerCase().contains(query) ||
            item.subtitle.toLowerCase().contains(query),
      );
    }

    return filtered.toList();
  }

  BusinessType? get selectedBusiness {
    for (final item in businessTypes) {
      if (item.id == selectedBusinessId.value) {
        return item;
      }
    }
    return null;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void selectBusiness(String id) {
    selectedBusinessId.value = id;
    if (id != 'custom') {
      planName.value = ''; // Reset custom name for standard categories
    }
  }

  String get selectedBusinessLabel {
    if (selectedBusinessId.value == 'custom' && planName.value.isNotEmpty) {
      return planName.value;
    }
    return selectedBusiness?.title ?? 'Business';
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  @override
  void onClose() {
    searchController.dispose();
    customBusinessController.dispose();
    super.onClose();
  }
}
