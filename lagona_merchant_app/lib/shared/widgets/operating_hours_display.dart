import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lagona_merchant_app/core/theme/app_theme.dart';
import 'package:lagona_merchant_app/models/merchant/merchant_model.dart';

class OperatingHoursDisplay extends StatelessWidget {
  final MerchantModel merchant;
  final bool showFullSchedule;
  final VoidCallback? onTap;

  const OperatingHoursDisplay({
    Key? key,
    required this.merchant,
    this.showFullSchedule = false,
    this.onTap,
  }) : super(key: key);

  String _formatTime(String time24) {
    // Convert 24-hour format to 12-hour format for display
    final timeParts = time24.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = timeParts[1];

    String period = 'AM';
    int displayHour = hour;

    if (hour == 0) {
      displayHour = 12;
    } else if (hour == 12) {
      period = 'PM';
    } else if (hour > 12) {
      displayHour = hour - 12;
      period = 'PM';
    }

    return '$displayHour:$minute $period';
  }

  Map<String, dynamic> _getOperatingStatus() {
    if (merchant.operatingHours == null) {
      return {
        'isOpen': false,
        'statusText': 'Hours not set',
        'statusColor': AppTheme.neutral600,
        'nextOpenTime': null,
      };
    }

    final now = DateTime.now();
    final currentDay = _getDayName(now.weekday);
    final currentTimeMinutes = now.hour * 60 + now.minute;

    final todayHours = merchant.operatingHours![currentDay];

    if (todayHours == null || todayHours['is_closed'] == true) {
      // Find next open day
      String? nextOpenDay;
      String? nextOpenTime;

      for (int i = 1; i <= 7; i++) {
        final nextDate = now.add(Duration(days: i));
        final nextDayName = _getDayName(nextDate.weekday);
        final nextDayHours = merchant.operatingHours![nextDayName];

        if (nextDayHours != null && nextDayHours['is_closed'] != true) {
          nextOpenDay = i == 1 ? 'Tomorrow' : _getDisplayDayName(nextDate.weekday);
          nextOpenTime = _formatTime(nextDayHours['open_time'] ?? '09:00');
          break;
        }
      }

      return {
        'isOpen': false,
        'statusText': 'Closed',
        'statusColor': AppTheme.error,
        'nextOpenTime': nextOpenTime != null ? 'Opens $nextOpenDay at $nextOpenTime' : null,
      };
    }

    // Parse open and close times
    final openTime = todayHours['open_time'] ?? '09:00';
    final closeTime = todayHours['close_time'] ?? '21:00';

    final openTimeParts = openTime.split(':');
    final closeTimeParts = closeTime.split(':');

    final openTimeMinutes = int.parse(openTimeParts[0]) * 60 + int.parse(openTimeParts[1]);
    final closeTimeMinutes = int.parse(closeTimeParts[0]) * 60 + int.parse(closeTimeParts[1]);

    if (currentTimeMinutes >= openTimeMinutes && currentTimeMinutes < closeTimeMinutes) {
      return {
        'isOpen': true,
        'statusText': 'Open until ${_formatTime(closeTime)}',
        'statusColor': AppTheme.success,
        'nextOpenTime': null,
      };
    } else if (currentTimeMinutes < openTimeMinutes) {
      return {
        'isOpen': false,
        'statusText': 'Opens at ${_formatTime(openTime)}',
        'statusColor': AppTheme.warning,
        'nextOpenTime': null,
      };
    } else {
      // After closing time, find next open day
      String? nextOpenDay = 'Tomorrow';
      String? nextOpenTime;

      final tomorrowDayName = _getDayName((now.weekday % 7) + 1);
      final tomorrowHours = merchant.operatingHours![tomorrowDayName];

      if (tomorrowHours != null && tomorrowHours['is_closed'] != true) {
        nextOpenTime = _formatTime(tomorrowHours['open_time'] ?? '09:00');
      }

      return {
        'isOpen': false,
        'statusText': 'Closed',
        'statusColor': AppTheme.error,
        'nextOpenTime': nextOpenTime != null ? 'Opens $nextOpenDay at $nextOpenTime' : null,
      };
    }
  }

  String _getDayName(int weekday) {
    const days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    return days[weekday - 1];
  }

  String _getDisplayDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final status = _getOperatingStatus();

    if (showFullSchedule) {
      return _buildFullSchedule(status);
    } else {
      return _buildCompactView(status);
    }
  }

  Widget _buildCompactView(Map<String, dynamic> status) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: AppTheme.neutral200,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: status['isOpen']
                    ? AppTheme.success.withOpacity(0.1)
                    : AppTheme.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.access_time,
                color: status['statusColor'],
                size: 24.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: status['statusColor'],
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        status['statusText'],
                        style: TextStyle(
                          color: AppTheme.lagonaDeepBlack,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (status['nextOpenTime'] != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      status['nextOpenTime'],
                      style: TextStyle(
                        color: AppTheme.neutral600,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: AppTheme.neutral600,
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullSchedule(Map<String, dynamic> status) {
    final days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];

    final dayLabels = {
      'monday': 'Monday',
      'tuesday': 'Tuesday',
      'wednesday': 'Wednesday',
      'thursday': 'Thursday',
      'friday': 'Friday',
      'saturday': 'Saturday',
      'sunday': 'Sunday',
    };

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppTheme.neutral200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current Status Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Operating Hours',
                style: TextStyle(
                  color: AppTheme.lagonaDeepBlack,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: status['statusColor'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        color: status['statusColor'],
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      status['isOpen'] ? 'Open' : 'Closed',
                      style: TextStyle(
                        color: status['statusColor'],
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Weekly Schedule
          if (merchant.operatingHours != null) ...[
            ...days.map((day) {
              final dayData = merchant.operatingHours![day];
              final isToday = _getDayName(DateTime.now().weekday) == day;
              final isClosed = dayData == null || dayData['is_closed'] == true;

              return Container(
                margin: EdgeInsets.only(bottom: 8.h),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isToday
                      ? AppTheme.lagonaPrimaryOrange.withOpacity(0.05)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (isToday)
                          Container(
                            width: 4.w,
                            height: 20.h,
                            margin: EdgeInsets.only(right: 8.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lagonaPrimaryOrange,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                        Text(
                          dayLabels[day]!,
                          style: TextStyle(
                            color: isToday
                                ? AppTheme.lagonaPrimaryOrange
                                : AppTheme.neutral600,
                            fontSize: 14.sp,
                            fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      isClosed
                          ? 'Closed'
                          : '${_formatTime(dayData['open_time'] ?? '09:00')} - ${_formatTime(dayData['close_time'] ?? '21:00')}',
                      style: TextStyle(
                        color: isClosed
                            ? AppTheme.neutral600
                            : AppTheme.lagonaDeepBlack,
                        fontSize: 14.sp,
                        fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                        fontStyle: isClosed ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ] else ...[
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: Text(
                  'Operating hours not set',
                  style: TextStyle(
                    color: AppTheme.neutral600,
                    fontSize: 14.sp,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          ],

          // Next Opening Time (if closed)
          if (status['nextOpenTime'] != null) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppTheme.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: AppTheme.warning.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule,
                    color: AppTheme.warning,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      status['nextOpenTime'],
                      style: TextStyle(
                        color: AppTheme.warning,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}