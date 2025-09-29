import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/location/location_provider.dart';
import '../../services/location/location_service.dart';

class LocationPermissionWidget extends ConsumerWidget {
  final Widget child;
  final bool showAsOverlay;
  final String? customMessage;
  final VoidCallback? onLocationGranted;

  const LocationPermissionWidget({
    super.key,
    required this.child,
    this.showAsOverlay = false,
    this.customMessage,
    this.onLocationGranted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationUiState = ref.watch(locationUiStateProvider);
    
    if (locationUiState.isGranted) {
      // Call callback when location is granted
      if (onLocationGranted != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onLocationGranted!();
        });
      }
      return child;
    }

    if (showAsOverlay) {
      return Stack(
        children: [
          child,
          _buildLocationOverlay(context, ref, locationUiState),
        ],
      );
    }

    return _buildLocationPrompt(context, ref, locationUiState);
  }

  Widget _buildLocationOverlay(BuildContext context, WidgetRef ref, LocationUiState locationUiState) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 24.w),
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: _buildLocationPromptContent(context, ref, locationUiState),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationPrompt(BuildContext context, WidgetRef ref, LocationUiState locationUiState) {
    return Container(
      padding: EdgeInsets.all(24.w),
      child: _buildLocationPromptContent(context, ref, locationUiState),
    );
  }

  Widget _buildLocationPromptContent(BuildContext context, WidgetRef ref, LocationUiState locationUiState) {
    IconData icon;
    String title;
    String message;
    String primaryButtonText;
    VoidCallback primaryAction;
    Color primaryColor;

    switch (locationUiState.status) {
      case LocationServiceStatus.loading:
        icon = Icons.gps_not_fixed;
        title = 'Getting Location...';
        message = 'Please wait while we determine your current location.';
        primaryButtonText = 'Refresh';
        primaryAction = () => ref.read(locationActionsProvider).getCurrentLocation();
        primaryColor = AppColors.info;
        break;

      case LocationServiceStatus.denied:
        icon = Icons.location_off;
        title = 'Location Permission Required';
        message = customMessage ?? 
            'This app needs location access to show nearby orders and provide accurate delivery tracking. Please grant location permission in your device settings.';
        primaryButtonText = 'Open Settings';
        primaryAction = () => ref.read(locationActionsProvider).openAppSettings();
        primaryColor = AppColors.error;
        break;

      case LocationServiceStatus.disabled:
        icon = Icons.location_disabled;
        title = 'Location Services Disabled';
        message = 'Location services are turned off. Please enable location services to continue.';
        primaryButtonText = 'Enable Location';
        primaryAction = () => ref.read(locationActionsProvider).openLocationSettings();
        primaryColor = AppColors.warning;
        break;

      case LocationServiceStatus.error:
        icon = Icons.error;
        title = 'Location Error';
        message = locationUiState.error ?? 'Unable to get your location. Please check your GPS connection and try again.';
        primaryButtonText = 'Retry';
        primaryAction = () => ref.read(locationActionsProvider).restartLocationService();
        primaryColor = AppColors.error;
        break;

      default:
        icon = Icons.location_on;
        title = 'Location Access';
        message = 'Getting your location...';
        primaryButtonText = 'Continue';
        primaryAction = () {};
        primaryColor = AppColors.riderPrimary;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icon
        Container(
          width: 80.w,
          height: 80.h,
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 40.sp,
            color: primaryColor,
          ),
        ),
        
        SizedBox(height: 20.h),
        
        // Title
        Text(
          title,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        
        SizedBox(height: 12.h),
        
        // Message
        Text(
          message,
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        
        if (locationUiState.hasError && locationUiState.error != null) ...[
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: Text(
              locationUiState.error!,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.error,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        
        SizedBox(height: 24.h),
        
        // Action Buttons
        Row(
          children: [
            if (showAsOverlay) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: BorderSide(color: AppColors.grey300),
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text('Cancel'),
                ),
              ),
              SizedBox(width: 12.w),
            ],
            Expanded(
              child: ElevatedButton(
                onPressed: locationUiState.isLoading ? null : primaryAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: locationUiState.isLoading
                    ? SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(
                        primaryButtonText,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
        
        // Additional help text for critical errors
        if (locationUiState.status == LocationServiceStatus.denied) ...[
          SizedBox(height: 16.h),
          Text(
            'If permission was denied, you may need to:\n1. Go to Settings > Apps > LAGONA Rider\n2. Tap Permissions > Location\n3. Select "Allow all the time" or "Allow only while using app"',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
            textAlign: TextAlign.left,
          ),
        ],
      ],
    );
  }
}

// Convenience widget for showing location permission as a dialog
class LocationPermissionDialog extends ConsumerWidget {
  final String? customMessage;
  
  const LocationPermissionDialog({
    super.key,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: LocationPermissionWidget(
        showAsOverlay: false,
        customMessage: customMessage,
        onLocationGranted: () => Navigator.of(context).pop(true),
        child: Container(), // Not used in dialog mode
      ),
    );
  }
  
  // Static method to show the dialog
  static Future<bool?> show(BuildContext context, {String? customMessage}) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => LocationPermissionDialog(customMessage: customMessage),
    );
  }
}

// Widget that automatically shows permission prompt when location is not available
class LocationGuard extends ConsumerWidget {
  final Widget child;
  final String? customMessage;
  final bool autoPrompt;

  const LocationGuard({
    super.key,
    required this.child,
    this.customMessage,
    this.autoPrompt = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasLocation = ref.watch(hasLocationProvider);
    
    if (!hasLocation && autoPrompt) {
      return LocationPermissionWidget(
        customMessage: customMessage,
        child: child,
      );
    }
    
    return child;
  }
}