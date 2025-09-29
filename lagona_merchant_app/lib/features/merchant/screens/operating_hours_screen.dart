import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lagona_merchant_app/core/extensions/context_extensions.dart';
import 'package:lagona_merchant_app/core/theme/app_theme.dart';
import 'package:lagona_merchant_app/models/merchant/merchant_model.dart';
import 'package:lagona_merchant_app/providers/auth/auth_provider.dart';
import 'package:lagona_merchant_app/providers/merchant/merchant_provider.dart';
import 'package:lagona_merchant_app/services/merchant/merchant_service.dart';
import 'package:lagona_merchant_app/shared/widgets/lagona_button.dart';

class OperatingHoursScreen extends ConsumerStatefulWidget {
  const OperatingHoursScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OperatingHoursScreen> createState() => _OperatingHoursScreenState();
}

class _OperatingHoursScreenState extends ConsumerState<OperatingHoursScreen> {
  final MerchantService _merchantService = MerchantService();
  bool _isLoading = false;
  late Map<String, dynamic> _operatingHours;

  final List<String> _days = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  final Map<String, String> _dayLabels = {
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',
  };

  @override
  void initState() {
    super.initState();
    _initializeOperatingHours();
  }

  void _initializeOperatingHours() {
    final currentMerchant = ref.read(merchantProvider);

    if (currentMerchant?.operatingHours != null) {
      _operatingHours = Map<String, dynamic>.from(currentMerchant!.operatingHours!);
    } else {
      // Initialize with default hours
      _operatingHours = {};
      for (String day in _days) {
        _operatingHours[day] = {
          'open_time': '09:00',
          'close_time': '21:00',
          'is_closed': false,
        };
      }
    }
  }

  Future<void> _selectTime(String day, bool isOpenTime) async {
    final currentTime = isOpenTime
        ? _operatingHours[day]['open_time'] ?? '09:00'
        : _operatingHours[day]['close_time'] ?? '21:00';

    // Parse current time
    final timeParts = currentTime.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.lagonaPrimaryOrange,
              secondary: AppTheme.lagonaPrimaryYellow,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppTheme.lagonaPureWhite,
              hourMinuteTextColor: AppTheme.lagonaDeepBlack,
              dayPeriodTextColor: AppTheme.lagonaDeepBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        final formattedTime = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
        if (isOpenTime) {
          _operatingHours[day]['open_time'] = formattedTime;
        } else {
          _operatingHours[day]['close_time'] = formattedTime;
        }
      });
    }
  }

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

  Future<void> _saveOperatingHours() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final currentMerchant = ref.read(merchantProvider);
      if (currentMerchant == null) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Merchant information not found')),
      );
        return;
      }

      final updatedMerchant = currentMerchant.copyWith(
        operatingHours: _operatingHours,
      );

      final updatedMerchantResult = await _merchantService.updateMerchant(updatedMerchant);

      if (updatedMerchantResult != null) {
        // Note: Need to update merchant provider properly
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Operating hours updated successfully')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update operating hours')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleDayStatus(String day) {
    setState(() {
      _operatingHours[day]['is_closed'] = !(_operatingHours[day]['is_closed'] ?? false);
    });
  }

  void _applyToAllDays(String sourceDay) {
    final sourceHours = _operatingHours[sourceDay];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lagonaPureWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Apply to All Days',
            style: TextStyle(
              color: AppTheme.lagonaDeepBlack,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Apply ${_dayLabels[sourceDay]}\'s hours to all days?',
            style: TextStyle(
              color: AppTheme.neutral600,
              fontSize: 14.sp,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppTheme.neutral600),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  for (String day in _days) {
                    _operatingHours[day] = Map<String, dynamic>.from(sourceHours);
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Hours applied to all days')),
                );
              },
              child: Text(
                'Apply',
                style: TextStyle(color: AppTheme.lagonaPrimaryOrange),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutral100,
      appBar: AppBar(
        backgroundColor: AppTheme.neutral100,
        elevation: 0,
        title: Text(
          'Operating Hours',
          style: TextStyle(
            color: AppTheme.lagonaDeepBlack,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.lagonaDeepBlack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: _days.length,
              itemBuilder: (context, index) {
                final day = _days[index];
                final dayData = _operatingHours[day];
                final isClosed = dayData['is_closed'] ?? false;

                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                _dayLabels[day]!,
                                style: TextStyle(
                                  color: AppTheme.lagonaDeepBlack,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (index == 0) ...[
                                SizedBox(width: 8.w),
                                GestureDetector(
                                  onTap: () => _applyToAllDays(day),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.lagonaPrimaryOrange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Text(
                                      'Apply to all',
                                      style: TextStyle(
                                        color: AppTheme.lagonaPrimaryOrange,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Switch(
                            value: !isClosed,
                            onChanged: (value) => _toggleDayStatus(day),
                            activeColor: AppTheme.lagonaPrimaryOrange,
                            inactiveTrackColor: AppTheme.neutral200,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      if (isClosed)
                        Center(
                          child: Text(
                            'Closed',
                            style: TextStyle(
                              color: AppTheme.neutral600,
                              fontSize: 14.sp,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _selectTime(day, true),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.neutral100,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: AppTheme.neutral200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Opens',
                                            style: TextStyle(
                                              color: AppTheme.neutral600,
                                              fontSize: 10.sp,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            _formatTime(dayData['open_time'] ?? '09:00'),
                                            style: TextStyle(
                                              color: AppTheme.lagonaDeepBlack,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Icon(
                                        Icons.access_time,
                                        color: AppTheme.lagonaPrimaryOrange,
                                        size: 20.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _selectTime(day, false),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.neutral100,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: AppTheme.neutral200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Closes',
                                            style: TextStyle(
                                              color: AppTheme.neutral600,
                                              fontSize: 10.sp,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            _formatTime(dayData['close_time'] ?? '21:00'),
                                            style: TextStyle(
                                              color: AppTheme.lagonaDeepBlack,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Icon(
                                        Icons.access_time,
                                        color: AppTheme.lagonaPrimaryOrange,
                                        size: 20.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppTheme.lagonaPureWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: LagonaButton(
              text: _isLoading ? 'Saving...' : 'Save Changes',
              onPressed: _isLoading ? null : _saveOperatingHours,
              isLoading: _isLoading,
              variant: ButtonVariant.primary,
              width: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}