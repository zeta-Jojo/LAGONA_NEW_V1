import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/order/order_model.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onTap;
  final Function(OrderStatus)? onStatusUpdate;
  final bool showStatusActions;

  const OrderCard({
    super.key,
    required this.order,
    this.onAccept,
    this.onReject,
    this.onTap,
    this.onStatusUpdate,
    this.showStatusActions = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              offset: const Offset(0, 2),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with order ID and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8)}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),
            SizedBox(height: 12.h),

            // Customer information
            if (order.customer != null) ...[
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 16.sp,
                    color: AppTheme.neutral600,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      order.customer!.fullName,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.neutral700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (order.customer!.phoneNumber != null) ...[
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () => _callCustomer(order.customer!.phoneNumber!),
                      child: Icon(
                        Icons.phone,
                        size: 18.sp,
                        color: AppTheme.lagonaPrimaryOrange,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 8.h),
            ],

            // Order items summary
            if (order.items != null && order.items!.isNotEmpty) ...[
              Row(
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 16.sp,
                    color: AppTheme.neutral600,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      _getItemsSummary(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.neutral700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
            ],

            // Time and total amount
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16.sp,
                  color: AppTheme.neutral600,
                ),
                SizedBox(width: 8.w),
                Text(
                  _formatTime(order.createdAt),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppTheme.neutral600,
                  ),
                ),
                const Spacer(),
                Text(
                  '₱${order.totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
              ],
            ),

            // Action buttons for pending orders
            if (order.isPending && onAccept != null && onReject != null) ...[
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppTheme.error),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Reject',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppTheme.error,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Accept',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // Status action buttons for active orders
            if (showStatusActions && onStatusUpdate != null) ...[
              SizedBox(height: 16.h),
              _buildStatusActionButtons(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final color = _getStatusColor();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        order.statusDisplayText,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildStatusActionButtons() {
    switch (order.status) {
      case OrderStatus.confirmed:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => onStatusUpdate?.call(OrderStatus.preparing),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lagonaPrimaryOrange,
              padding: EdgeInsets.symmetric(vertical: 10.h),
            ),
            child: Text(
              'Start Preparing',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.white,
              ),
            ),
          ),
        );

      case OrderStatus.preparing:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => onStatusUpdate?.call(OrderStatus.ready),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.info,
              padding: EdgeInsets.symmetric(vertical: 10.h),
            ),
            child: Text(
              'Mark as Ready',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.white,
              ),
            ),
          ),
        );

      case OrderStatus.ready:
      case OrderStatus.pickedUp:
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Text(
            order.status == OrderStatus.ready
                ? 'Waiting for pickup...'
                : 'Out for delivery...',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Color _getStatusColor() {
    switch (order.status) {
      case OrderStatus.pending:
        return AppTheme.warning;
      case OrderStatus.confirmed:
      case OrderStatus.preparing:
        return AppTheme.info;
      case OrderStatus.ready:
        return AppTheme.lagonaPrimaryOrange;
      case OrderStatus.pickedUp:
        return AppTheme.lagonaPrimaryYellow;
      case OrderStatus.delivered:
        return AppTheme.success;
      case OrderStatus.cancelled:
        return AppTheme.error;
    }
  }

  String _getItemsSummary() {
    if (order.items == null || order.items!.isEmpty) {
      return 'No items';
    }

    if (order.items!.length == 1) {
      final item = order.items!.first;
      return '${item.quantity}x ${item.itemName ?? 'Item'}';
    }

    final totalItems = order.itemCount;
    final firstItem = order.items!.first;
    return '${firstItem.itemName ?? 'Item'} +${totalItems - firstItem.quantity} more';
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  static Future<void> _callCustomer(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}