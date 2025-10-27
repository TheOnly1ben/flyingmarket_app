import 'constants.dart';

/// Form validation utilities for Flyingmarket app
class AppValidators {
  /// Validate email address
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    final email = value.trim();
    final emailRegExp = RegExp(AppConstants.emailPattern);

    if (!emailRegExp.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }

    return null;
  }

  /// Validate confirm password
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Validate name
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    final name = value.trim();

    if (name.length < 2) {
      return 'Name must be at least 2 characters';
    }

    if (name.length > AppConstants.maxNameLength) {
      return 'Name must be less than ${AppConstants.maxNameLength} characters';
    }

    return null;
  }

  /// Validate phone number
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Phone number is optional
    }

    final phone = value.trim();
    final phoneRegExp = RegExp(AppConstants.phonePattern);

    if (!phoneRegExp.hasMatch(phone)) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  /// Validate product name
  static String? validateProductName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Product name is required';
    }

    final name = value.trim();

    if (name.length < 2) {
      return 'Product name must be at least 2 characters';
    }

    if (name.length > AppConstants.maxProductNameLength) {
      return 'Product name must be less than ${AppConstants.maxProductNameLength} characters';
    }

    return null;
  }

  /// Validate price
  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required';
    }

    final price = value.trim();
    final priceRegExp = RegExp(AppConstants.pricePattern);

    if (!priceRegExp.hasMatch(price)) {
      return 'Please enter a valid price';
    }

    final numericPrice = double.tryParse(price);
    if (numericPrice == null || numericPrice <= 0) {
      return 'Price must be greater than 0';
    }

    return null;
  }

  /// Validate quantity
  static String? validateQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Quantity is required';
    }

    final quantity = int.tryParse(value.trim());
    if (quantity == null || quantity < 0) {
      return 'Please enter a valid quantity';
    }

    if (quantity > AppConstants.maxStockQuantity) {
      return 'Quantity cannot exceed ${AppConstants.maxStockQuantity}';
    }

    return null;
  }

  /// Validate positive quantity (for sales)
  static String? validatePositiveQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Quantity is required';
    }

    final quantity = int.tryParse(value.trim());
    if (quantity == null || quantity <= 0) {
      return 'Quantity must be greater than 0';
    }

    if (quantity > AppConstants.maxStockQuantity) {
      return 'Quantity cannot exceed ${AppConstants.maxStockQuantity}';
    }

    return null;
  }

  /// Validate reorder level
  static String? validateReorderLevel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Reorder level is required';
    }

    final level = int.tryParse(value.trim());
    if (level == null || level < 0) {
      return 'Please enter a valid reorder level';
    }

    if (level > 1000) {
      return 'Reorder level cannot exceed 1000';
    }

    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate description
  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Description is optional
    }

    if (value.trim().length > AppConstants.maxDescriptionLength) {
      return 'Description must be less than ${AppConstants.maxDescriptionLength} characters';
    }

    return null;
  }

  /// Validate shop selection
  static String? validateShopSelection(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a shop';
    }

    if (!AppConstants.shopBranches.contains(value)) {
      return 'Please select a valid shop';
    }

    return null;
  }

  /// Validate category selection
  static String? validateCategorySelection(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a category';
    }

    if (!AppConstants.productCategories.contains(value)) {
      return 'Please select a valid category';
    }

    return null;
  }

  /// Validate payment method selection
  static String? validatePaymentMethodSelection(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a payment method';
    }

    if (!AppConstants.paymentMethods.contains(value)) {
      return 'Please select a valid payment method';
    }

    return null;
  }

  /// Validate date (not in the future for arrival dates)
  static String? validateDate(DateTime? value) {
    if (value == null) {
      return 'Date is required';
    }

    final now = DateTime.now();
    if (value.isAfter(now)) {
      return 'Date cannot be in the future';
    }

    return null;
  }

  /// Check if quantity is available in stock
  static String? validateStockAvailability(
    int requestedQuantity,
    int availableStock,
  ) {
    if (requestedQuantity > availableStock) {
      return 'Insufficient stock. Available: $availableStock';
    }

    return null;
  }

  /// Validate search query
  static String? validateSearchQuery(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a search term';
    }

    if (value.trim().length < AppConstants.minSearchLength) {
      return 'Search term must be at least ${AppConstants.minSearchLength} characters';
    }

    return null;
  }
}
