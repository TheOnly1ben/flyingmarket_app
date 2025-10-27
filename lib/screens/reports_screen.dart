import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/report_providers.dart';
import '../providers/app_providers.dart';
import '../services/pdf_service.dart';
import '../models/business_models.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedShopId;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1); // Start of current month
    _endDate = now;
  }

  @override
  Widget build(BuildContext context) {
    final reportData = ref.watch(reportProvider);
    final shops = ref.watch(shopsProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go(
              currentUser?.role.name == 'admin' ? '/admin' : '/worker',
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref
                  .read(reportProvider.notifier)
                  .generateReport(
                    startDate: _startDate,
                    endDate: _endDate,
                    shopId: _selectedShopId,
                  );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.filter_list, color: Color(0xFF1976D2)),
                    const SizedBox(width: 8),
                    const Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Date Range
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date Range',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _startDate != null
                                        ? DateFormat(
                                            'MMM dd, yyyy',
                                          ).format(_startDate!)
                                        : 'Start Date',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () => _selectStartDate(context),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _endDate != null
                                        ? DateFormat(
                                            'MMM dd, yyyy',
                                          ).format(_endDate!)
                                        : 'End Date',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () => _selectEndDate(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Shop Filter (only for admin)
                    if (currentUser?.role == UserRole.admin) ...[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Shop',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedShopId,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              hint: const Text('All Shops'),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('All Shops'),
                                ),
                                ...shops.map(
                                  (shop) => DropdownMenuItem(
                                    value: shop.id,
                                    child: Text(shop.name),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedShopId = value;
                                });
                                _refreshReport();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],

                    // Actions
                    Column(
                      children: [
                        const Text(
                          'Actions',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('Refresh'),
                              onPressed: _refreshReport,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1976D2),
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: _isGeneratingPdf
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : const Icon(Icons.download, size: 16),
                              label: const Text('Export PDF'),
                              onPressed: _isGeneratingPdf ? null : _exportPdf,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFD700),
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Report Content
          Expanded(
            child: reportData.when(
              data: (data) => _buildReportContent(data),
              loading: () => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating report...'),
                  ],
                ),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshReport,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportContent(ReportData data) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          _buildSummaryCards(data, currencyFormat),
          const SizedBox(height: 24),

          // Charts Section
          Row(
            children: [
              // Sales by Shop Chart
              Expanded(child: _buildSalesByShopChart(data)),
              const SizedBox(width: 16),

              // Top Products Chart
              Expanded(child: _buildTopProductsChart(data)),
            ],
          ),
          const SizedBox(height: 24),

          // Shop Performance Table
          _buildShopPerformanceTable(data, currencyFormat),
          const SizedBox(height: 24),

          // Low Stock Alerts
          _buildLowStockAlerts(data),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ReportData data, NumberFormat currencyFormat) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Total Sales',
            currencyFormat.format(data.totalSales),
            Icons.attach_money,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Items Sold',
            '${data.totalItems}',
            Icons.shopping_cart,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Low Stock Items',
            '${data.lowStockCount}',
            Icons.warning,
            data.lowStockCount > 0 ? Colors.orange : Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Active Shops',
            '${data.shopPerformance.length}',
            Icons.store,
            Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesByShopChart(ReportData data) {
    if (data.shopPerformance.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('No sales data available')),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sales by Shop',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY:
                      data.shopPerformance
                          .map((e) => e.totalSales)
                          .reduce((a, b) => a > b ? a : b) *
                      1.2,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 &&
                              index < data.shopPerformance.length) {
                            return Text(
                              data.shopPerformance[index].shop.name,
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 40,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '\$${value.toInt()}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: data.shopPerformance.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.totalSales,
                          color: const Color(0xFF1976D2),
                          width: 20,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProductsChart(ReportData data) {
    if (data.topProducts.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('No product data available')),
        ),
      );
    }

    final topProducts = data.topProducts.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Products (Quantity)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: topProducts.asMap().entries.map((entry) {
                    final colors = [
                      const Color(0xFF1976D2),
                      const Color(0xFFFFD700),
                      const Color(0xFF4CAF50),
                      const Color(0xFFFF9800),
                      const Color(0xFF9C27B0),
                    ];

                    return PieChartSectionData(
                      value: entry.value.totalQuantitySold.toDouble(),
                      title: '${entry.value.totalQuantitySold}',
                      color: colors[entry.key % colors.length],
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...topProducts.asMap().entries.map((entry) {
              final colors = [
                const Color(0xFF1976D2),
                const Color(0xFFFFD700),
                const Color(0xFF4CAF50),
                const Color(0xFFFF9800),
                const Color(0xFF9C27B0),
              ];

              return Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    color: colors[entry.key % colors.length],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value.product.name,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildShopPerformanceTable(
    ReportData data,
    NumberFormat currencyFormat,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shop Performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Shop')),
                  DataColumn(label: Text('Location')),
                  DataColumn(label: Text('Sales')),
                  DataColumn(label: Text('Items')),
                  DataColumn(label: Text('Low Stock')),
                  DataColumn(label: Text('Top Product')),
                ],
                rows: data.shopPerformance.map((performance) {
                  return DataRow(
                    cells: [
                      DataCell(Text(performance.shop.name)),
                      DataCell(Text(performance.shop.location)),
                      DataCell(
                        Text(currencyFormat.format(performance.totalSales)),
                      ),
                      DataCell(Text('${performance.totalItems}')),
                      DataCell(
                        Text(
                          '${performance.lowStockCount}',
                          style: TextStyle(
                            color: performance.lowStockCount > 0
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          performance.topProducts.isNotEmpty
                              ? performance.topProducts.first.product.name
                              : 'N/A',
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockAlerts(ReportData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning,
                  color: data.lowStockCount > 0 ? Colors.red : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Low Stock Alert (${data.lowStockCount} items)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: data.lowStockCount > 0 ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (data.lowStockItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 12),
                    Text(
                      'All products are well-stocked!',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.lowStockItems.length,
                itemBuilder: (context, index) {
                  final stock = data.lowStockItems[index];
                  final product = ref
                      .read(dataServiceProvider)
                      .getProductById(stock.productId);
                  final shop = ref
                      .read(dataServiceProvider)
                      .getShopById(stock.shopId);

                  return ListTile(
                    leading: const Icon(Icons.warning, color: Colors.red),
                    title: Text(product?.name ?? 'Unknown Product'),
                    subtitle: Text(shop?.name ?? 'Unknown Shop'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${stock.quantity} left',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _refreshReport() {
    ref
        .read(reportProvider.notifier)
        .generateReport(
          startDate: _startDate,
          endDate: _endDate,
          shopId: _selectedShopId,
        );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
      _refreshReport();
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
      _refreshReport();
    }
  }

  Future<void> _exportPdf() async {
    final reportData = ref.read(reportProvider).value;
    if (reportData == null) return;

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      final shopName = _selectedShopId != null
          ? ref.read(dataServiceProvider).getShopById(_selectedShopId!)?.name
          : null;

      final pdfBytes = await PdfService.generateReport(
        reportData,
        shopName: shopName,
      );
      final filename =
          'flyingmarket_report_${DateFormat('yyyy_MM_dd').format(DateTime.now())}.pdf';
      final filePath = await PdfService.savePdfToFile(pdfBytes, filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report exported successfully to $filePath'),
            backgroundColor: Colors.green,
            action: SnackBarAction(label: 'OK', onPressed: () {}),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }
}
