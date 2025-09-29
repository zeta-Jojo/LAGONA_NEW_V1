import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class RiderHistoryScreen extends ConsumerWidget {
  const RiderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Delivery History',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                TabBar(
                  labelColor: AppColors.riderAccent,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.riderAccent,
                  indicatorSize: TabBarIndicatorSize.label,
                  tabs: const [
                    Tab(text: 'Today'),
                    Tab(text: 'Past'),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildTodayHistory(context),
            _buildPastHistory(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayHistory(BuildContext context) {
    // Mock data for today's deliveries
    final todayDeliveries = [
      {
        'id': 'ORD-230',
        'restaurant': 'Chicken Express',
        'customer': 'Lisa Smith',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'time': '11:30 AM',
        'deliveryFee': '₱75.00',
        'address': '777 Apartment Bldg, West District',
      },
      {
        'id': 'ORD-225',
        'restaurant': 'Pizza Heaven',
        'customer': 'John Doe',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'time': '10:15 AM',
        'deliveryFee': '₱85.00',
        'address': '101 Residential Complex, North Area',
      },
      {
        'id': 'ORD-220',
        'restaurant': 'Burger Palace',
        'customer': 'Mark Wilson',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'time': '9:00 AM',
        'deliveryFee': '₱65.00',
        'address': '222 Condo Tower, Central District',
      },
      {
        'id': 'ORD-215',
        'restaurant': 'Sushi Express',
        'customer': 'Sarah Johnson',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'time': '8:30 AM',
        'deliveryFee': '₱90.00',
        'address': '333 Villa, East District',
      },
    ];

    if (todayDeliveries.isEmpty) {
      return _buildEmptyState(
        context, 
        'No deliveries today',
        'You haven\'t completed any deliveries today. Check available orders to start earning.',
        Icons.delivery_dining,
      );
    }

    return Column(
      children: [
        // Today's summary
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: _buildTodaySummaryCard(context),
        ),
        
        const SizedBox(height: AppDimensions.paddingL),
        
        // Orders list header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Deliveries',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${todayDeliveries.length} orders',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppDimensions.paddingM),
        
        // Orders list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
            itemCount: todayDeliveries.length,
            itemBuilder: (context, index) {
              return _buildDeliveryHistoryCard(context, todayDeliveries[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodaySummaryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.riderAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_today,
                  color: AppColors.riderAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today\'s Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'May 15, 2025',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTodayStat(
                context,
                'Orders',
                '4',
                Icons.receipt_long,
              ),
              _buildTodayStat(
                context,
                'Distance',
                '12.5 km',
                Icons.directions_bike,
              ),
              _buildTodayStat(
                context,
                'Earnings',
                '₱315.00',
                Icons.attach_money,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodayStat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.riderAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.riderAccent,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryHistoryCard(BuildContext context, Map<String, dynamic> delivery) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(AppDimensions.paddingM),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingM,
          0,
          AppDimensions.paddingM,
          AppDimensions.paddingM,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.merchantAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.restaurant,
            color: AppColors.merchantAccent,
            size: 22,
          ),
        ),
        title: Text(
          delivery['restaurant'] as String,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Order ${delivery['id']}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textLight,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              delivery['deliveryFee'] as String,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
            Text(
              delivery['time'] as String,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
        children: [
          const Divider(),
          const SizedBox(height: 12),
          
          // Customer details
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.customerAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person,
                  color: AppColors.customerAccent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textLight,
                    ),
                  ),
                  Text(
                    delivery['customer'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (delivery['statusColor'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Text(
                  delivery['status'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: delivery['statusColor'] as Color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Delivery address
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppColors.customerAccent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Address',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textLight,
                      ),
                    ),
                    Text(
                      delivery['address'] as String,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('View Details'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: AppColors.riderAccent,
                    side: BorderSide(color: AppColors.riderAccent),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.repeat),
                  label: const Text('Go Online'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: AppColors.success,
                    side: BorderSide(color: AppColors.success),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPastHistory(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date range selector
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              border: Border.all(color: AppColors.grey200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Date',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: AppColors.riderAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'May 1, 2025',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 24,
                  width: 1,
                  color: AppColors.grey200,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'End Date',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: AppColors.riderAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'May 14, 2025',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppDimensions.paddingL),
          
          // Date groups
          _buildDateGroup(
            context,
            date: 'May 14, 2025',
            dayOfWeek: 'Tuesday',
            deliveries: 12,
            earnings: '₱750.00',
          ),
          
          _buildPastDeliveryItem(
            context,
            restaurant: 'Pizza Heaven',
            orderId: 'ORD-210',
            time: '7:30 PM',
            earnings: '₱85.00',
          ),
          
          _buildPastDeliveryItem(
            context,
            restaurant: 'Burger Palace',
            orderId: 'ORD-209',
            time: '6:15 PM',
            earnings: '₱65.00',
          ),
          
          _buildPastDeliveryItem(
            context,
            restaurant: 'Sushi Express',
            orderId: 'ORD-208',
            time: '5:00 PM',
            earnings: '₱90.00',
            isLastInGroup: true,
          ),
          
          _buildDateGroup(
            context,
            date: 'May 13, 2025',
            dayOfWeek: 'Monday',
            deliveries: 10,
            earnings: '₱600.00',
          ),
          
          _buildPastDeliveryItem(
            context,
            restaurant: 'Thai Delight',
            orderId: 'ORD-200',
            time: '8:00 PM',
            earnings: '₱75.00',
          ),
          
          _buildPastDeliveryItem(
            context,
            restaurant: 'Italian Corner',
            orderId: 'ORD-199',
            time: '6:45 PM',
            earnings: '₱80.00',
            isLastInGroup: true,
          ),
          
          const SizedBox(height: AppDimensions.paddingM),
          
          // View more button
          Center(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                foregroundColor: AppColors.riderAccent,
                side: BorderSide(color: AppColors.riderAccent),
              ),
              child: const Text('View More History'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateGroup(
    BuildContext context, {
    required String date,
    required String dayOfWeek,
    required int deliveries,
    required String earnings,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.riderAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.riderAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today,
              color: AppColors.riderAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  dayOfWeek,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                earnings,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
              Text(
                '$deliveries deliveries',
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

  Widget _buildPastDeliveryItem(
    BuildContext context, {
    required String restaurant,
    required String orderId,
    required String time,
    required String earnings,
    bool isLastInGroup = false,
  }) {
    return Container(
      margin: EdgeInsets.only(
        left: AppDimensions.paddingL,
        bottom: isLastInGroup ? AppDimensions.paddingL : AppDimensions.paddingS,
      ),
      child: Row(
        children: [
          Container(
            width: 1,
            height: isLastInGroup ? 0 : 30,
            color: AppColors.grey300,
            margin: const EdgeInsets.only(left: 20, top: 4),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(left: 12),
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                border: Border.all(color: AppColors.grey200),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.merchantAccent.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.restaurant,
                      color: AppColors.merchantAccent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          restaurant,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Order $orderId • $time',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    earnings,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String title,
    String message,
    IconData icon,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.riderAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColors.riderAccent,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXL),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.riderAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('View Available Orders'),
            ),
          ],
        ),
      ),
    );
  }
}