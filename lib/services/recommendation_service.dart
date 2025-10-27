import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business_models.dart';

class RecommendationService {
  static bool _developmentMode = false;

  static void setDevelopmentMode(bool enabled) {
    _developmentMode = enabled;
  }

  // Get frequently bought together recommendations
  Future<List<ProductRecommendation>> getFrequentlyBoughtTogether(
    String productId,
  ) async {
    if (_developmentMode) {
      return _getMockFrequentlyBoughtTogether(productId);
    }

    try {
      // In a real implementation, this would analyze purchase patterns
      // For now, return mock recommendations
      return _getMockFrequentlyBoughtTogether(productId);
    } catch (e) {
      throw Exception('Failed to get recommendations: $e');
    }
  }

  // Get restocking recommendations based on sales trends
  Future<List<RestockRecommendation>> getRestockRecommendations({
    String? shopId,
  }) async {
    if (_developmentMode) {
      return _getMockRestockRecommendations();
    }

    try {
      // In a real implementation, this would analyze:
      // - Sales velocity
      // - Seasonal trends
      // - Current stock levels
      // - Lead times
      return _getMockRestockRecommendations();
    } catch (e) {
      throw Exception('Failed to get restock recommendations: $e');
    }
  }

  // Get customer-specific product recommendations
  Future<List<ProductRecommendation>> getCustomerRecommendations(
    String customerId,
  ) async {
    if (_developmentMode) {
      return _getMockCustomerRecommendations(customerId);
    }

    try {
      // In a real implementation, this would analyze:
      // - Customer purchase history
      // - Similar customer preferences
      // - Product categories they buy
      // - Price range preferences
      return _getMockCustomerRecommendations(customerId);
    } catch (e) {
      throw Exception('Failed to get customer recommendations: $e');
    }
  }

  // Get smart insights for business optimization
  Future<List<SmartInsight>> getSmartInsights() async {
    if (_developmentMode) {
      return _getMockSmartInsights();
    }

    try {
      // In a real implementation, this would analyze:
      // - Sales patterns
      // - Inventory optimization
      // - Customer behavior
      // - Market trends
      return _getMockSmartInsights();
    } catch (e) {
      throw Exception('Failed to get smart insights: $e');
    }
  }

  // Get trending products
  Future<List<TrendingProduct>> getTrendingProducts() async {
    if (_developmentMode) {
      return _getMockTrendingProducts();
    }

    try {
      // In a real implementation, this would analyze:
      // - Recent sales velocity
      // - Search patterns
      // - Market data
      return _getMockTrendingProducts();
    } catch (e) {
      throw Exception('Failed to get trending products: $e');
    }
  }

  // Mock data methods
  List<ProductRecommendation> _getMockFrequentlyBoughtTogether(
    String productId,
  ) {
    final recommendations = {
      'phone': [
        ProductRecommendation(
          productId: 'case1',
          productName: 'Premium Phone Case',
          confidence: 0.85,
          reason: 'Customers who buy phones often purchase cases',
          category: ProductCategory.phoneCase,
          estimatedPrice: 25000,
        ),
        ProductRecommendation(
          productId: 'protector1',
          productName: 'Tempered Glass Screen Protector',
          confidence: 0.78,
          reason: 'Screen protection is commonly bought with new phones',
          category: ProductCategory.screenProtector,
          estimatedPrice: 15000,
        ),
        ProductRecommendation(
          productId: 'charger1',
          productName: 'Fast Charging Cable',
          confidence: 0.72,
          reason: 'Extra charging cables are popular add-ons',
          category: ProductCategory.charger,
          estimatedPrice: 18000,
        ),
      ],
      'headphones': [
        ProductRecommendation(
          productId: 'case2',
          productName: 'Headphone Carrying Case',
          confidence: 0.68,
          reason:
              'Protection cases for headphones are frequently purchased together',
          category: ProductCategory.accessory,
          estimatedPrice: 12000,
        ),
        ProductRecommendation(
          productId: 'adapter1',
          productName: 'Audio Adapter',
          confidence: 0.55,
          reason: 'Compatibility adapters are often needed',
          category: ProductCategory.cable,
          estimatedPrice: 8000,
        ),
      ],
    };

    return recommendations['phone'] ?? [];
  }

  List<RestockRecommendation> _getMockRestockRecommendations() {
    return [
      RestockRecommendation(
        productId: 'phone1',
        productName: 'Samsung Galaxy A54',
        currentStock: 5,
        recommendedQuantity: 20,
        urgency: RestockUrgency.high,
        reason: 'High sales velocity - selling 3 units per day',
        estimatedDaysUntilStockout: 2,
        shopId: 'tarangire',
      ),
      RestockRecommendation(
        productId: 'charger2',
        productName: 'iPhone Fast Charger',
        currentStock: 8,
        recommendedQuantity: 25,
        urgency: RestockUrgency.medium,
        reason: 'Seasonal demand increase expected',
        estimatedDaysUntilStockout: 6,
        shopId: 'serengeti',
      ),
      RestockRecommendation(
        productId: 'headphones1',
        productName: 'Wireless Earbuds',
        currentStock: 3,
        recommendedQuantity: 15,
        urgency: RestockUrgency.high,
        reason: 'Popular item with increasing trend',
        estimatedDaysUntilStockout: 1,
        shopId: 'kilimanjaro',
      ),
    ];
  }

  List<ProductRecommendation> _getMockCustomerRecommendations(
    String customerId,
  ) {
    return [
      ProductRecommendation(
        productId: 'watch1',
        productName: 'Smart Watch',
        confidence: 0.82,
        reason: 'Based on your tech preferences and purchase history',
        category: ProductCategory.watch,
        estimatedPrice: 150000,
      ),
      ProductRecommendation(
        productId: 'powerbank1',
        productName: 'Portable Power Bank',
        confidence: 0.75,
        reason: 'Complements your mobile device usage patterns',
        category: ProductCategory.powerBank,
        estimatedPrice: 35000,
      ),
      ProductRecommendation(
        productId: 'bluetooth1',
        productName: 'Bluetooth Speaker',
        confidence: 0.69,
        reason: 'Similar customers also purchased audio accessories',
        category: ProductCategory.accessory,
        estimatedPrice: 45000,
      ),
    ];
  }

  List<SmartInsight> _getMockSmartInsights() {
    return [
      SmartInsight(
        title: 'Peak Sales Hours',
        insight:
            'Most sales occur between 2PM-6PM. Consider staffing optimization.',
        impact: InsightImpact.medium,
        category: InsightCategory.operations,
        actionable: true,
        icon: 'schedule',
      ),
      SmartInsight(
        title: 'Cross-Selling Opportunity',
        insight: 'Phone case sales increase by 65% when displayed near phones.',
        impact: InsightImpact.high,
        category: InsightCategory.sales,
        actionable: true,
        icon: 'trending_up',
      ),
      SmartInsight(
        title: 'Inventory Optimization',
        insight:
            'Reduce Samsung charger stock by 30% and increase iPhone accessories.',
        impact: InsightImpact.high,
        category: InsightCategory.inventory,
        actionable: true,
        icon: 'inventory',
      ),
      SmartInsight(
        title: 'Customer Retention',
        insight: 'Loyalty program members spend 45% more per visit.',
        impact: InsightImpact.medium,
        category: InsightCategory.customer,
        actionable: false,
        icon: 'star',
      ),
      SmartInsight(
        title: 'Market Trend',
        insight: 'Wireless accessories demand up 23% this quarter.',
        impact: InsightImpact.medium,
        category: InsightCategory.market,
        actionable: true,
        icon: 'analytics',
      ),
    ];
  }

  List<TrendingProduct> _getMockTrendingProducts() {
    return [
      TrendingProduct(
        productId: 'wireless1',
        productName: 'Wireless Charging Pad',
        trendScore: 0.89,
        salesGrowth: 34.5,
        category: ProductCategory.charger,
        reason: 'Increasing adoption of wireless charging',
      ),
      TrendingProduct(
        productId: 'earbuds1',
        productName: 'True Wireless Earbuds',
        trendScore: 0.85,
        salesGrowth: 28.3,
        category: ProductCategory.headphones,
        reason: 'Growing preference for wireless audio',
      ),
      TrendingProduct(
        productId: 'smartwatch1',
        productName: 'Fitness Smart Watch',
        trendScore: 0.78,
        salesGrowth: 22.1,
        category: ProductCategory.watch,
        reason: 'Health consciousness trend driving demand',
      ),
    ];
  }
}

// Data models for recommendations
class ProductRecommendation {
  final String productId;
  final String productName;
  final double confidence;
  final String reason;
  final ProductCategory category;
  final double estimatedPrice;

  const ProductRecommendation({
    required this.productId,
    required this.productName,
    required this.confidence,
    required this.reason,
    required this.category,
    required this.estimatedPrice,
  });
}

class RestockRecommendation {
  final String productId;
  final String productName;
  final int currentStock;
  final int recommendedQuantity;
  final RestockUrgency urgency;
  final String reason;
  final int estimatedDaysUntilStockout;
  final String shopId;

  const RestockRecommendation({
    required this.productId,
    required this.productName,
    required this.currentStock,
    required this.recommendedQuantity,
    required this.urgency,
    required this.reason,
    required this.estimatedDaysUntilStockout,
    required this.shopId,
  });
}

enum RestockUrgency { low, medium, high, critical }

class SmartInsight {
  final String title;
  final String insight;
  final InsightImpact impact;
  final InsightCategory category;
  final bool actionable;
  final String icon;

  const SmartInsight({
    required this.title,
    required this.insight,
    required this.impact,
    required this.category,
    required this.actionable,
    required this.icon,
  });
}

enum InsightImpact { low, medium, high }

enum InsightCategory { sales, inventory, customer, operations, market }

class TrendingProduct {
  final String productId;
  final String productName;
  final double trendScore;
  final double salesGrowth;
  final ProductCategory category;
  final String reason;

  const TrendingProduct({
    required this.productId,
    required this.productName,
    required this.trendScore,
    required this.salesGrowth,
    required this.category,
    required this.reason,
  });
}

// Providers
final recommendationServiceProvider = Provider<RecommendationService>((ref) {
  final service = RecommendationService();
  RecommendationService.setDevelopmentMode(true); // Enable for development
  return service;
});

final frequentlyBoughtTogetherProvider =
    FutureProvider.family<List<ProductRecommendation>, String>((
      ref,
      productId,
    ) {
      final service = ref.watch(recommendationServiceProvider);
      return service.getFrequentlyBoughtTogether(productId);
    });

final restockRecommendationsProvider =
    FutureProvider<List<RestockRecommendation>>((ref) {
      final service = ref.watch(recommendationServiceProvider);
      return service.getRestockRecommendations();
    });

final smartInsightsProvider = FutureProvider<List<SmartInsight>>((ref) {
  final service = ref.watch(recommendationServiceProvider);
  return service.getSmartInsights();
});

final trendingProductsProvider = FutureProvider<List<TrendingProduct>>((ref) {
  final service = ref.watch(recommendationServiceProvider);
  return service.getTrendingProducts();
});

final customerRecommendationsProvider =
    FutureProvider.family<List<ProductRecommendation>, String>((
      ref,
      customerId,
    ) {
      final service = ref.watch(recommendationServiceProvider);
      return service.getCustomerRecommendations(customerId);
    });
