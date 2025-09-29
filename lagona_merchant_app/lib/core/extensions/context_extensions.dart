import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension ContextExtensions on BuildContext {
  // Theme shortcuts
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  // Screen dimensions
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get screenPadding => MediaQuery.of(this).padding;
  EdgeInsets get viewInsets => MediaQuery.of(this).viewInsets;

  // Responsive dimensions using ScreenUtil
  double get sw => ScreenUtil().screenWidth;
  double get sh => ScreenUtil().screenHeight;
  
  // Navigation shortcuts
  NavigatorState get navigator => Navigator.of(this);
  
  void pop<T>([T? result]) => Navigator.of(this).pop(result);
  
  Future<T?> push<T>(Route<T> route) => Navigator.of(this).push(route);
  
  Future<T?> pushNamed<T>(String routeName, {Object? arguments}) =>
      Navigator.of(this).pushNamed(routeName, arguments: arguments);
  
  Future<T?> pushReplacementNamed<T>(String routeName, {Object? arguments}) =>
      Navigator.of(this).pushReplacementNamed(routeName, arguments: arguments);
  
  Future<T?> pushNamedAndRemoveUntil<T>(
    String newRouteName,
    bool Function(Route<dynamic>) predicate, {
    Object? arguments,
  }) => Navigator.of(this).pushNamedAndRemoveUntil(
        newRouteName,
        predicate,
        arguments: arguments,
      );

  // Show snackbar
  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
    Color? backgroundColor,
    Color? textColor,
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: textColor),
        ),
        duration: duration,
        backgroundColor: backgroundColor,
        action: action,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  // Show success snackbar
  void showSuccess(String message) {
    showSnackBar(
      message,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  // Show error snackbar
  void showError(String message) {
    showSnackBar(
      message,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  // Show warning snackbar
  void showWarning(String message) {
    showSnackBar(
      message,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
    );
  }

  // Show info snackbar
  void showInfo(String message) {
    showSnackBar(
      message,
      backgroundColor: colorScheme.primary,
      textColor: Colors.white,
    );
  }

  // Alias methods for compatibility
  void showSuccessSnackBar(String message) => showSuccess(message);
  void showErrorSnackBar(String message) => showError(message);
  void showWarningSnackBar(String message) => showWarning(message);

  // Keyboard handling
  void hideKeyboard() => FocusScope.of(this).unfocus();
  
  bool get isKeyboardOpen => MediaQuery.of(this).viewInsets.bottom > 0;

  // Device type detection
  bool get isMobile => screenWidth < 768;
  bool get isTablet => screenWidth >= 768 && screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;

  // Orientation
  bool get isPortrait => MediaQuery.of(this).orientation == Orientation.portrait;
  bool get isLandscape => MediaQuery.of(this).orientation == Orientation.landscape;

  // Safe area checks
  bool get hasTopNotch => MediaQuery.of(this).padding.top > 0;
  bool get hasBottomInset => MediaQuery.of(this).padding.bottom > 0;

  // Show loading dialog
  void showLoadingDialog({String message = 'Loading...'}) {
    showDialog(
      context: this,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(width: 16.w),
            Text(message),
          ],
        ),
      ),
    );
  }

  // Hide loading dialog
  void hideLoadingDialog() {
    if (navigator.canPop()) {
      pop();
    }
  }

  // Show confirmation dialog
  Future<bool?> showConfirmationDialog({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
  }) {
    return showDialog<bool>(
      context: this,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: confirmColor != null
                ? TextButton.styleFrom(foregroundColor: confirmColor)
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  // Show bottom sheet
  Future<T?> showBottomSheet<T>({
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: this,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16.r),
        ),
      ),
      builder: (context) => child,
    );
  }
}

// String extensions for formatting
extension StringExtensions on String {
  // Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  // Title case (capitalize each word)
  String get toTitleCase {
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  // Check if string is email
  bool get isEmail {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(this);
  }

  // Check if string is phone number
  bool get isPhoneNumber {
    String cleanNumber = replaceAll(RegExp(r'\D'), '');
    return cleanNumber.length == 11 && cleanNumber.startsWith('09') ||
           cleanNumber.length == 13 && cleanNumber.startsWith('639');
  }

  // Format currency
  String get toCurrency {
    double? amount = double.tryParse(this);
    if (amount == null) return this;
    return '₱${amount.toStringAsFixed(2)}';
  }

  // Format phone number
  String get formatPhoneNumber {
    String cleanNumber = replaceAll(RegExp(r'\D'), '');
    if (cleanNumber.length == 11 && cleanNumber.startsWith('09')) {
      return '${cleanNumber.substring(0, 4)}-${cleanNumber.substring(4, 7)}-${cleanNumber.substring(7)}';
    }
    return this;
  }
}

// Number extensions for formatting
extension NumberExtensions on num {
  // Format as currency
  String get toCurrency => '₱${toStringAsFixed(2)}';
  
  // Format as percentage
  String get toPercentage => '${(this * 100).toStringAsFixed(1)}%';
  
  // Format with commas
  String get toCommaSeparated {
    return toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );
  }
  
  // Format as currency with commas
  String get toCurrencyWithCommas => '₱${toStringAsFixed(2)}'.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match match) => '${match[1]},',
  );
}

// DateTime extensions for formatting
extension DateTimeExtensions on DateTime {
  // Format as display date
  String get toDisplayDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[month - 1]} $day, $year';
  }
  
  // Format as display time
  String get toDisplayTime {
    int hour12 = hour == 0 ? 12 : hour > 12 ? hour - 12 : hour;
    String period = hour < 12 ? 'AM' : 'PM';
    String minuteStr = minute.toString().padLeft(2, '0');
    return '$hour12:$minuteStr $period';
  }
  
  // Format as display date and time
  String get toDisplayDateTime => '$toDisplayDate $toDisplayTime';
  
  // Check if date is today
  bool get isToday {
    DateTime now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
  
  // Check if date is yesterday
  bool get isYesterday {
    DateTime yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }
  
  // Get relative time string
  String get toRelativeTime {
    DateTime now = DateTime.now();
    Duration difference = now.difference(this);
    
    if (difference.inDays > 0) {
      if (isYesterday) return 'Yesterday';
      if (difference.inDays < 7) return '${difference.inDays} days ago';
      if (difference.inDays < 30) return '${(difference.inDays / 7).floor()} weeks ago';
      if (difference.inDays < 365) return '${(difference.inDays / 30).floor()} months ago';
      return '${(difference.inDays / 365).floor()} years ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}