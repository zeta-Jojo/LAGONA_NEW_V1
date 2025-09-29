import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import 'dart:math' as math;

class MerchantAnalyticsScreen extends ConsumerStatefulWidget {
  const MerchantAnalyticsScreen({super.key});

  @override
  ConsumerState<MerchantAnalyticsScreen> createState() => _MerchantAnalyticsScreenState();
}

class _MerchantAnalyticsScreenState extends ConsumerState<MerchantAnalyticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'Weekly'; // Default period
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Business Analytics',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingM),
                
                // Period selector
                _buildPeriodSelector(),
                
                const SizedBox(height: AppDimensions.paddingL),
                
                // Analytics summary
                _buildAnalyticsSummary(),
                
                const SizedBox(height: AppDimensions.paddingL),
                
                // Tabs
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.merchantAccent,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.merchantAccent,
                  tabs: const [
                    Tab(text: 'Sales'),
                    Tab(text: 'Products'),
                    Tab(text: 'Customers'),
                  ],
                ),
              ],
            ),
          ),
          
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSalesTab(),
                _buildProductsTab(),
                _buildCustomersTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: AppColors.merchantAccent,
          ),
          const SizedBox(width: 8),
          Text(
            _selectedPeriod == 'Custom' ? 'May 1 - May 15, 2025' : '$_selectedPeriod Report',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.arrow_drop_down),
            onSelected: (String value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (BuildContext context) {
              return ['Daily', 'Weekly', 'Monthly', 'Custom'].map((String period) {
                return PopupMenuItem<String>(
                  value: period,
                  child: Text(period),
                );
              }).toList();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSummary() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.merchantAccent,
            AppColors.merchantAccent.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.merchantAccent.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _selectedPeriod == 'Daily' ? 'Today\'s Performance' :
            _selectedPeriod == 'Weekly' ? 'This Week\'s Performance' :
            _selectedPeriod == 'Monthly' ? 'This Month\'s Performance' : 'Custom Period Performance',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryStat(
                context,
                _selectedPeriod == 'Daily' ? '25' :
                _selectedPeriod == 'Weekly' ? '168' :
                _selectedPeriod == 'Monthly' ? '720' : '350',
                'Orders',
                Icons.receipt_long,
              ),
              _buildSummaryStat(
                context,
                _selectedPeriod == 'Daily' ? '₱2,850' :
                _selectedPeriod == 'Weekly' ? '₱18,450' :
                _selectedPeriod == 'Monthly' ? '₱78,500' : '₱42,000',
                'Revenue',
                Icons.attach_money,
              ),
              _buildSummaryStat(
                context,
                _selectedPeriod == 'Daily' ? '12' :
                _selectedPeriod == 'Weekly' ? '45' :
                _selectedPeriod == 'Monthly' ? '160' : '85',
                'Customers',
                Icons.people,
              ),
            ],
          ),
          
          const SizedBox(height: AppDimensions.paddingM),
          const Divider(color: Colors.white24),
          const SizedBox(height: AppDimensions.paddingM),
          
          // Growth metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildGrowthStat(context, '+12%', 'Orders', true),
              _buildGrowthStat(context, '+8%', 'Revenue', true),
              _buildGrowthStat(context, '-3%', 'Avg. Order', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildGrowthStat(
    BuildContext context,
    String value,
    String label,
    bool isPositive,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              isPositive ? Icons.arrow_upward : Icons.arrow_downward,
              color: isPositive ? Colors.green : Colors.red,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildSalesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sales trend chart
          _buildSectionHeader(context, 'Sales Trend'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildSalesChart(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Sales by time of day
          _buildSectionHeader(context, 'Sales by Time of Day'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildTimeOfDayChart(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Payment methods
          _buildSectionHeader(context, 'Payment Methods'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildPaymentMethodsChart(),
        ],
      ),
    );
  }

  Widget _buildProductsTab() {
    // Mock top-selling products
    final topProducts = [
      {
        'name': 'Cheeseburger Deluxe',
        'quantity': 32,
        'revenue': '₱4,800.00',
        'growth': '+15%',
        'isPositive': true,
      },
      {
        'name': 'Pepperoni Pizza',
        'quantity': 28,
        'revenue': '₱7,840.00',
        'growth': '+8%',
        'isPositive': true,
      },
      {
        'name': 'Chicken Wings',
        'quantity': 24,
        'revenue': '₱5,280.00',
        'growth': '+5%',
        'isPositive': true,
      },
      {
        'name': 'Caesar Salad',
        'quantity': 18,
        'revenue': '₱3,240.00',
        'growth': '-3%',
        'isPositive': false,
      },
      {
        'name': 'Chocolate Cake',
        'quantity': 15,
        'revenue': '₱2,250.00',
        'growth': '+12%',
        'isPositive': true,
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product category distribution
          _buildSectionHeader(context, 'Product Categories'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildCategoryDistributionChart(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Top selling products
          _buildSectionHeader(context, 'Top Selling Products'),
          const SizedBox(height: AppDimensions.paddingM),
          ...topProducts.map((product) => _buildProductListItem(context, product)).toList(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Inventory status
          _buildSectionHeader(context, 'Inventory Status'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildInventoryStatusCard(),
        ],
      ),
    );
  }

  Widget _buildCustomersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer growth
          _buildSectionHeader(context, 'Customer Growth'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildCustomerGrowthChart(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Customer retention
          _buildSectionHeader(context, 'Customer Retention'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildRetentionMetricsCard(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Top customers
          _buildSectionHeader(context, 'Top Customers'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildTopCustomersTable(),
          const SizedBox(height: AppDimensions.paddingL),
          
          // Ratings and reviews
          _buildSectionHeader(context, 'Ratings & Reviews'),
          const SizedBox(height: AppDimensions.paddingM),
          _buildRatingsCard(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSalesChart() {
    // Mock data for sales chart
    final salesData = [
      {'day': 'Mon', 'sales': 2800.0},
      {'day': 'Tue', 'sales': 3200.0},
      {'day': 'Wed', 'sales': 2500.0},
      {'day': 'Thu', 'sales': 3800.0},
      {'day': 'Fri', 'sales': 4200.0},
      {'day': 'Sat', 'sales': 5500.0},
      {'day': 'Sun', 'sales': 3600.0},
    ];
    
    return Container(
      height: 220,
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Chart
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: salesData.map((day) {
                // Calculate bar height percentage (max is 6000)
                final heightPercent = (day['sales'] as double) / 6000;
                
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Value label
                    Text(
                      '₱${(day['sales'] as double).toInt()}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Bar
                    Container(
                      width: 30,
                      height: 150 * heightPercent,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.merchantAccent,
                            AppColors.merchantAccent.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Day label
                    Text(
                      day['day'] as String,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.merchantAccent,
                      AppColors.merchantAccent.withOpacity(0.6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Daily Sales (₱)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeOfDayChart() {
    // Mock data for time of day sales
    final timeData = [
      {'time': 'Morning', 'percentage': 25},
      {'time': 'Noon', 'percentage': 15},
      {'time': 'Afternoon', 'percentage': 20},
      {'time': 'Evening', 'percentage': 40},
    ];
    
    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          // Pie chart (simple representation)
          SizedBox(
            width: 150,
            height: 150,
            child: CustomPaint(
              painter: PieChartPainter(timeData),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Legend
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: timeData.map((item) {
                final colors = {
                  'Morning': AppColors.info,
                  'Noon': AppColors.primaryYellow,
                  'Afternoon': AppColors.primaryOrange,
                  'Evening': AppColors.merchantAccent,
                };
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colors[item['time']] ?? AppColors.grey400,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${item['time']}: ${item['percentage']}%',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsChart() {
    // Mock data for payment methods
    final paymentData = [
      {'method': 'GCash', 'percentage': 65},
      {'method': 'Cash on Delivery', 'percentage': 25},
      {'method': 'Credit Card', 'percentage': 10},
    ];
    
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Payment method bars
          ...paymentData.map((payment) {
            final percentage = payment['percentage'] as int;
            final Color color = payment['method'] == 'GCash'
                ? AppColors.success
                : payment['method'] == 'Cash on Delivery'
                    ? AppColors.warning
                    : AppColors.info;
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        payment['method'] as String,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Progress bar
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.grey200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.7 * percentage / 100,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 8),
          
          // Payment methods trend
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'GCash payments increased by 12% compared to last period',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDistributionChart() {
    // Mock data for category distribution
    final categoryData = [
      {'category': 'Main Course', 'percentage': 45},
      {'category': 'Appetizers', 'percentage': 20},
      {'category': 'Desserts', 'percentage': 15},
      {'category': 'Beverages', 'percentage': 20},
    ];
    
    final colors = [
      AppColors.merchantAccent,
      AppColors.primaryOrange,
      AppColors.success,
      AppColors.info,
    ];
    
    return Container(
      height: 220,
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          // Donut chart (simple representation)
          SizedBox(
            width: 150,
            height: 150,
            child: CustomPaint(
              painter: DonutChartPainter(categoryData, colors),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Legend
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(categoryData.length, (index) {
                final item = categoryData[index];
                final color = colors[index % colors.length];
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item['category'] as String,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        '${item['percentage']}%',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductListItem(BuildContext context, Map<String, dynamic> product) {
    final isPositive = product['isPositive'] as bool;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          // Product icon/image placeholder
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.merchantAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant_menu,
              color: AppColors.merchantAccent,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          
          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'] as String,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${product['quantity']} sold',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Revenue and growth
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                product['revenue'] as String,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.merchantAccent,
                ),
              ),
              Row(
                children: [
                  Icon(
                    isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isPositive ? AppColors.success : AppColors.error,
                    size: 14,
                  ),
                  Text(
                    product['growth'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isPositive ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryStatusCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Inventory summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInventoryStat(context, '45', 'In Stock', AppColors.success),
              _buildInventoryStat(context, '8', 'Low Stock', AppColors.warning),
              _buildInventoryStat(context, '3', 'Out of Stock', AppColors.error),
            ],
          ),
          
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          
          // Alert for low stock items
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              border: Border.all(color: AppColors.warning.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber,
                  color: AppColors.warning,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Low Stock Alert',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '8 items are running low. Consider restocking soon.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryStat(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Center(
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerGrowthChart() {
    // Mock data for customer growth
    final customerData = [
      {'month': 'Jan', 'customers': 80},
      {'month': 'Feb', 'customers': 120},
      {'month': 'Mar', 'customers': 150},
      {'month': 'Apr', 'customers': 200},
      {'month': 'May', 'customers': 230},
    ];
    
    return Container(
      height: 220,
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Chart
          Expanded(
            child: CustomPaint(
              size: Size(double.infinity, 150),
              painter: LineChartPainter(customerData),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Month labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: customerData.map((data) {
              return Text(
                data['month'] as String,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 16),
          
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.customerAccent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Total Active Customers',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRetentionMetricsCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Retention metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildRetentionStat(context, '75%', 'Customer Retention', AppColors.success),
              _buildRetentionStat(context, '25%', 'New Customers', AppColors.info),
            ],
          ),
          
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          
          // Returning customer frequency
          Text(
            'Returning Customer Frequency',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          
          // Frequency bars
          Row(
            children: [
              Expanded(
                child: _buildFrequencyBar(context, 'Weekly', 35, AppColors.success),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFrequencyBar(context, 'Monthly', 40, AppColors.info),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFrequencyBar(context, 'Quarterly', 25, AppColors.warning),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRetentionStat(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Center(
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFrequencyBar(
    BuildContext context,
    String label,
    int percentage,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.grey200,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 100 * percentage / 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$percentage%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTopCustomersTable() {
    // Mock top customers data
    final topCustomers = [
      {
        'name': 'John Smith',
        'orders': 28,
        'total': '₱4,850',
        'lastOrder': '2 days ago',
      },
      {
        'name': 'Sarah Johnson',
        'orders': 24,
        'total': '₱4,120',
        'lastOrder': '1 week ago',
      },
      {
        'name': 'Mike Williams',
        'orders': 22,
        'total': '₱3,780',
        'lastOrder': '3 days ago',
      },
      {
        'name': 'Emily Davis',
        'orders': 18,
        'total': '₱3,150',
        'lastOrder': '5 days ago',
      },
      {
        'name': 'Robert Miller',
        'orders': 15,
        'total': '₱2,650',
        'lastOrder': 'Today',
      },
    ];
    
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Table header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Customer',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Orders',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Total Spent',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Last Order',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(),
          
          // Table rows
          ...topCustomers.map((customer) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.customerAccent.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              (customer['name'] as String).substring(0, 1),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.customerAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            customer['name'] as String,
                            style: Theme.of(context).textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${customer['orders']}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      customer['total'] as String,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.merchantAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      customer['lastOrder'] as String,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 16),
          
          // View all button
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.merchantAccent,
              side: BorderSide(color: AppColors.merchantAccent),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('View All Customers'),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          // Overall rating
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.warning.withOpacity(0.5), width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '4.7',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.warning,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < 4 ? Icons.star : Icons.star_half,
                          color: AppColors.warning,
                          size: 12,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Rating',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Based on 125 customer reviews',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Food Quality:',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              Icons.star,
                              color: AppColors.warning,
                              size: 14,
                            );
                          }),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Delivery Time:',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < 4 ? Icons.star : Icons.star_border,
                              color: AppColors.warning,
                              size: 14,
                            );
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          
          // Recent reviews
          Text(
            'Recent Reviews',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          _buildReviewItem(
            context,
            name: 'Sarah J.',
            rating: 5,
            comment: 'Delicious food and fast delivery! Will definitely order again.',
            date: '2 days ago',
          ),
          
          const Divider(),
          
          _buildReviewItem(
            context,
            name: 'Mike W.',
            rating: 4,
            comment: 'Great food but delivery was a bit late.',
            date: '3 days ago',
          ),
          
          const SizedBox(height: 16),
          
          // View all button
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.merchantAccent,
              side: BorderSide(color: AppColors.merchantAccent),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('View All Reviews'),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(
    BuildContext context, {
    required String name,
    required int rating,
    required String comment,
    required String date,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.customerAccent.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.substring(0, 1),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.customerAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: AppColors.warning,
                    size: 16,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}

// Simple pie chart painter
class PieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  
  PieChartPainter(this.data);
  
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    // Define colors for time periods
    final colors = [
      AppColors.info,
      AppColors.primaryYellow,
      AppColors.primaryOrange,
      AppColors.merchantAccent,
    ];
    
    double startAngle = 0;
    
    for (int i = 0; i < data.length; i++) {
      final percentage = data[i]['percentage'] as int;
      final sweepAngle = 2 * math.pi * percentage / 100;
      
      paint.color = colors[i % colors.length];
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      
      startAngle += sweepAngle;
    }
    
    // Draw center circle for donut effect
    paint.color = Colors.white;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.3,
      paint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// Donut chart painter
class DonutChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final List<Color> colors;
  
  DonutChartPainter(this.data, this.colors);
  
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    double startAngle = 0;
    
    for (int i = 0; i < data.length; i++) {
      final percentage = data[i]['percentage'] as int;
      final sweepAngle = 2 * math.pi * percentage / 100;
      
      paint.color = colors[i % colors.length];
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      
      startAngle += sweepAngle;
    }
    
    // Draw center circle for donut effect
    paint.color = Colors.white;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.3,
      paint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// Line chart painter
class LineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  
  LineChartPainter(this.data);
  
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.customerAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    
    final fillPaint = Paint()
      ..color = AppColors.customerAccent.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    
    final pointPaint = Paint()
      ..color = AppColors.customerAccent
      ..style = PaintingStyle.fill;
    
    final gridPaint = Paint()
      ..color = AppColors.grey200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    // Draw grid lines
    for (int i = 1; i <= 4; i++) {
      final y = size.height - (size.height * i / 5);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }
    
    // Find min and max values for scaling
    int maxValue = 0;
    for (final point in data) {
      final value = point['customers'] as int;
      if (value > maxValue) {
        maxValue = value;
      }
    }
    
    // Add 20% padding to max value
    maxValue = (maxValue * 1.2).toInt();
    
    // Create path for line chart
    final path = Path();
    final fillPath = Path();
    
    for (int i = 0; i < data.length; i++) {
      final value = data[i]['customers'] as int;
      final x = i * (size.width / (data.length - 1));
      final y = size.height - (size.height * value / maxValue);
      
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
      
      // Draw point
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }
    
    // Complete fill path
    fillPath.lineTo(size.width, size.height);
    fillPath.close();
    
    // Draw fill and line
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}