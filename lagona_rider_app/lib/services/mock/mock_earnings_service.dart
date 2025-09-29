import '../../models/earnings/earnings_model.dart';

class MockEarningsService {
  static EarningsModel? _todayEarnings;
  static WeeklyEarnings? _thisWeekEarnings;
  static MonthlyEarnings? _thisMonthEarnings;

  // Get today's earnings
  static EarningsModel getTodayEarnings() {
    if (_todayEarnings == null) {
      _generateTodayEarnings();
    }
    return _todayEarnings!;
  }

  // Get this week's earnings
  static WeeklyEarnings getThisWeekEarnings() {
    if (_thisWeekEarnings == null) {
      _generateWeeklyEarnings();
    }
    return _thisWeekEarnings!;
  }

  // Get this month's earnings
  static MonthlyEarnings getThisMonthEarnings() {
    if (_thisMonthEarnings == null) {
      _generateMonthlyEarnings();
    }
    return _thisMonthEarnings!;
  }

  static void _generateTodayEarnings() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final deliveries = [
      DeliveryEarning(
        orderId: 'ORD001',
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}001',
        deliveredAt: today.add(Duration(hours: 9, minutes: 45)),
        deliveryFee: 88.0,
        riderCommission: 15.84,
        distance: 2.3,
        deliveryTime: Duration(minutes: 28),
        pickupAddress: 'SM City Cebu',
        deliveryAddress: 'Ayala Center Cebu',
      ),
      DeliveryEarning(
        orderId: 'ORD002',
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}002',
        deliveredAt: today.add(Duration(hours: 11, minutes: 20)),
        deliveryFee: 102.0,
        riderCommission: 18.36,
        distance: 3.7,
        deliveryTime: Duration(minutes: 35),
        pickupAddress: 'Robinson\'s Galleria',
        deliveryAddress: 'IT Park',
      ),
      DeliveryEarning(
        orderId: 'ORD003',
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}003',
        deliveredAt: today.add(Duration(hours: 14, minutes: 15)),
        deliveryFee: 83.0,
        riderCommission: 14.94,
        distance: 1.8,
        deliveryTime: Duration(minutes: 22),
        pickupAddress: 'Colon Street',
        deliveryAddress: 'Capitol Site',
      ),
      DeliveryEarning(
        orderId: 'ORD004',
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}004',
        deliveredAt: today.add(Duration(hours: 16, minutes: 30)),
        deliveryFee: 107.0,
        riderCommission: 19.26,
        distance: 4.2,
        deliveryTime: Duration(minutes: 42),
        pickupAddress: 'Ayala Center',
        deliveryAddress: 'Banilad Town Centre',
      ),
    ];

    final totalDeliveryFees = deliveries.fold<double>(0.0, (sum, d) => sum + d.deliveryFee);
    final totalCommission = deliveries.fold<double>(0.0, (sum, d) => sum + d.riderCommission);
    final totalDistance = deliveries.fold<double>(0.0, (sum, d) => sum + d.distance);

    _todayEarnings = EarningsModel(
      id: 'EARN-${today.millisecondsSinceEpoch}',
      riderId: 'RIDER001',
      date: today,
      totalEarnings: totalCommission,
      totalDeliveryFees: totalDeliveryFees,
      riderCommission: totalCommission,
      totalDeliveries: deliveries.length,
      totalDistance: totalDistance,
      totalOnlineTime: Duration(hours: 8, minutes: 30),
      deliveries: deliveries,
    );
  }

  static void _generateWeeklyEarnings() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(Duration(days: 6));

    List<EarningsModel> dailyEarnings = [];

    // Generate earnings for each day of the week
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final isToday = date.day == today.day;
      final isFuture = date.isAfter(today);
      
      if (isFuture) {
        // No earnings for future dates
        continue;
      }

      List<DeliveryEarning> dayDeliveries = [];
      double dayTotalFees = 0.0;
      double dayTotalCommission = 0.0;
      double dayTotalDistance = 0.0;
      int deliveryCount = 0;

      if (isToday) {
        // Use today's earnings
        final todayData = getTodayEarnings();
        dayDeliveries = todayData.deliveries;
        dayTotalFees = todayData.totalDeliveryFees;
        dayTotalCommission = todayData.riderCommission;
        dayTotalDistance = todayData.totalDistance;
        deliveryCount = todayData.totalDeliveries;
      } else {
        // Generate mock data for previous days
        deliveryCount = 3 + (i % 4); // 3-6 deliveries per day
        
        for (int j = 0; j < deliveryCount; j++) {
          final distance = 1.5 + (j * 0.8) + (i * 0.3);
          final fee = 65.0 + (distance * 10.0);
          final commission = fee * 0.18;
          
          dayDeliveries.add(DeliveryEarning(
            orderId: 'ORD${date.day}${j}1',
            orderNumber: 'LGN-${date.millisecondsSinceEpoch.toString().substring(8)}${j}1',
            deliveredAt: date.add(Duration(hours: 9 + (j * 2), minutes: 15 + (j * 10))),
            deliveryFee: fee,
            riderCommission: commission,
            distance: distance,
            deliveryTime: Duration(minutes: 20 + (j * 5)),
            pickupAddress: 'Pickup Location ${j + 1}',
            deliveryAddress: 'Delivery Location ${j + 1}',
          ));
          
          dayTotalFees += fee;
          dayTotalCommission += commission;
          dayTotalDistance += distance;
        }
      }

      dailyEarnings.add(EarningsModel(
        id: 'EARN-${date.millisecondsSinceEpoch}',
        riderId: 'RIDER001',
        date: date,
        totalEarnings: dayTotalCommission,
        totalDeliveryFees: dayTotalFees,
        riderCommission: dayTotalCommission,
        totalDeliveries: deliveryCount,
        totalDistance: dayTotalDistance,
        totalOnlineTime: Duration(hours: 7 + (i % 3), minutes: 30),
        deliveries: dayDeliveries,
      ));
    }

    final weekTotalEarnings = dailyEarnings.fold<double>(0.0, (sum, day) => sum + day.totalEarnings);
    final weekTotalDeliveries = dailyEarnings.fold<int>(0, (sum, day) => sum + day.totalDeliveries);
    final weekTotalDistance = dailyEarnings.fold<double>(0.0, (sum, day) => sum + day.totalDistance);
    final weekTotalTime = dailyEarnings.fold<Duration>(
      Duration.zero,
      (sum, day) => sum + day.totalOnlineTime,
    );

    _thisWeekEarnings = WeeklyEarnings(
      weekStartDate: weekStart,
      weekEndDate: weekEnd,
      totalEarnings: weekTotalEarnings,
      totalDeliveries: weekTotalDeliveries,
      totalDistance: weekTotalDistance,
      totalOnlineTime: weekTotalTime,
      dailyEarnings: dailyEarnings,
    );
  }

  static void _generateMonthlyEarnings() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    
    List<WeeklyEarnings> weeklyEarnings = [];
    
    // Generate 4 weeks of data
    for (int week = 0; week < 4; week++) {
      final weekStart = monthStart.add(Duration(days: week * 7));
      final weekEnd = weekStart.add(Duration(days: 6));
      
      List<EarningsModel> weekDailyEarnings = [];
      
      for (int day = 0; day < 7; day++) {
        final date = weekStart.add(Duration(days: day));
        
        // Don't generate data for future dates
        if (date.isAfter(now)) break;
        
        final deliveryCount = 2 + (week * 2) + (day % 3);
        List<DeliveryEarning> dayDeliveries = [];
        double dayTotalFees = 0.0;
        double dayTotalCommission = 0.0;
        double dayTotalDistance = 0.0;
        
        for (int j = 0; j < deliveryCount; j++) {
          final distance = 1.2 + (j * 0.6) + (week * 0.2);
          final fee = 65.0 + (distance * 10.0);
          final commission = fee * 0.18;
          
          dayDeliveries.add(DeliveryEarning(
            orderId: 'ORD${week}${day}${j}',
            orderNumber: 'LGN-${date.millisecondsSinceEpoch.toString().substring(8)}${j}',
            deliveredAt: date.add(Duration(hours: 8 + j, minutes: 30)),
            deliveryFee: fee,
            riderCommission: commission,
            distance: distance,
            deliveryTime: Duration(minutes: 25 + (j * 3)),
            pickupAddress: 'Weekly Pickup ${j + 1}',
            deliveryAddress: 'Weekly Delivery ${j + 1}',
          ));
          
          dayTotalFees += fee;
          dayTotalCommission += commission;
          dayTotalDistance += distance;
        }
        
        weekDailyEarnings.add(EarningsModel(
          id: 'EARN-${date.millisecondsSinceEpoch}',
          riderId: 'RIDER001',
          date: date,
          totalEarnings: dayTotalCommission,
          totalDeliveryFees: dayTotalFees,
          riderCommission: dayTotalCommission,
          totalDeliveries: deliveryCount,
          totalDistance: dayTotalDistance,
          totalOnlineTime: Duration(hours: 6 + (day % 4), minutes: 45),
          deliveries: dayDeliveries,
        ));
      }
      
      final weekTotalEarnings = weekDailyEarnings.fold<double>(0.0, (sum, day) => sum + day.totalEarnings);
      final weekTotalDeliveries = weekDailyEarnings.fold<int>(0, (sum, day) => sum + day.totalDeliveries);
      final weekTotalDistance = weekDailyEarnings.fold<double>(0.0, (sum, day) => sum + day.totalDistance);
      final weekTotalTime = weekDailyEarnings.fold<Duration>(
        Duration.zero,
        (sum, day) => sum + day.totalOnlineTime,
      );
      
      weeklyEarnings.add(WeeklyEarnings(
        weekStartDate: weekStart,
        weekEndDate: weekEnd,
        totalEarnings: weekTotalEarnings,
        totalDeliveries: weekTotalDeliveries,
        totalDistance: weekTotalDistance,
        totalOnlineTime: weekTotalTime,
        dailyEarnings: weekDailyEarnings,
      ));
    }
    
    final monthTotalEarnings = weeklyEarnings.fold<double>(0.0, (sum, week) => sum + week.totalEarnings);
    final monthTotalDeliveries = weeklyEarnings.fold<int>(0, (sum, week) => sum + week.totalDeliveries);
    final monthTotalDistance = weeklyEarnings.fold<double>(0.0, (sum, week) => sum + week.totalDistance);
    final monthTotalTime = weeklyEarnings.fold<Duration>(
      Duration.zero,
      (sum, week) => sum + week.totalOnlineTime,
    );
    
    _thisMonthEarnings = MonthlyEarnings(
      month: now.month,
      year: now.year,
      totalEarnings: monthTotalEarnings,
      totalDeliveries: monthTotalDeliveries,
      totalDistance: monthTotalDistance,
      totalOnlineTime: monthTotalTime,
      weeklyEarnings: weeklyEarnings,
    );
  }

  // Get earnings summary for dashboard
  static Map<String, dynamic> getEarningsSummary() {
    final today = getTodayEarnings();
    final thisWeek = getThisWeekEarnings();
    final thisMonth = getThisMonthEarnings();

    return {
      'todayEarnings': today.totalEarnings,
      'todayDeliveries': today.totalDeliveries,
      'weeklyEarnings': thisWeek.totalEarnings,
      'weeklyDeliveries': thisWeek.totalDeliveries,
      'monthlyEarnings': thisMonth.totalEarnings,
      'monthlyDeliveries': thisMonth.totalDeliveries,
      'averageEarningsPerHour': today.averageEarningsPerHour,
      'totalOnlineTimeToday': today.totalOnlineTime,
    };
  }

  // Get chart data for earnings over time
  static List<Map<String, dynamic>> getWeeklyChartData() {
    final thisWeek = getThisWeekEarnings();
    
    return thisWeek.dailyEarnings.map((day) => {
      'day': _getDayName(day.date.weekday),
      'earnings': day.totalEarnings,
      'deliveries': day.totalDeliveries,
    }).toList();
  }

  static List<Map<String, dynamic>> getMonthlyChartData() {
    final thisMonth = getThisMonthEarnings();
    
    return thisMonth.weeklyEarnings.asMap().entries.map((entry) => {
      'week': 'Week ${entry.key + 1}',
      'earnings': entry.value.totalEarnings,
      'deliveries': entry.value.totalDeliveries,
    }).toList();
  }

  static String _getDayName(int weekday) {
    switch (weekday) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return '';
    }
  }
}