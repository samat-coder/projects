import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:smart_assistent/services/iap_service.dart';

class PaywallViewModel extends GetxController {
  final IapService _iapService = IapService.instance;

  final Rx<ProductDetails?> selectedProduct = Rx<ProductDetails?>(null);
  
  bool get isBusy => _iapService.isLoading.value;
  List<ProductDetails> get products => _iapService.availableProducts;
  bool get isPremium => _iapService.isPremium.value;

  @override
  void onInit() {
    super.onInit();
    // The startup fetch can fail (no network / store not ready). Retry when the
    // paywall opens so products can still load without an app restart.
    if (products.isEmpty) {
      _iapService.fetchProducts().then((_) => _selectDefaultProduct());
    } else {
      _selectDefaultProduct();
    }
  }

  void _selectDefaultProduct() {
    // Default select yearly or first available product
    if (products.isNotEmpty) {
      selectedProduct.value = products.firstWhere(
        (p) => p.id == IapService.yearlyId,
        orElse: () => products.first,
      );
    }
  }

  void selectProduct(ProductDetails product) {
    selectedProduct.value = product;
  }

  Future<void> buySelectedProduct() async {
    final product = selectedProduct.value;
    if (product == null) {
      Get.snackbar(
        'Selection Required',
        'Please select a subscription plan to continue.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
      return;
    }

    try {
      await _iapService.buyProduct(product);
    } catch (e) {
      Get.snackbar(
        'Transaction Error',
        'Something went wrong during the purchase.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> restorePurchases() async {
    try {
      await _iapService.restorePurchases();
    } catch (e) {
      Get.snackbar(
        'Restore Error',
        'Failed to contact the Store. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }
}
