import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/constants/app_colors.dart';
import '../models/order/order_model.dart';

class InteractiveOrderCard extends StatefulWidget {
  final OrderModel order;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback? onTap;
  final VoidCallback? onNavigate;
  final VoidCallback? onPickup;
  final VoidCallback? onDeliver;
  final bool isCompact;

  const InteractiveOrderCard({
    super.key,
    required this.order,
    required this.onAccept,
    required this.onDecline,
    this.onTap,
    this.onNavigate,
    this.onPickup,
    this.onDeliver,
    this.isCompact = false,
  });

  @override
  State<InteractiveOrderCard> createState() => _InteractiveOrderCardState();
}

class _InteractiveOrderCardState extends State<InteractiveOrderCard>
    with TickerProviderStateMixin {
  late AnimationController _swipeController;
  late AnimationController _scaleController;
  late Animation<Offset> _swipeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;
  
  bool _isDragging = false;
  double _dragStartX = 0.0;
  
  @override
  void initState() {
    super.initState();
    
    _swipeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _swipeAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _swipeController,
      curve: Curves.easeOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
    
    _colorAnimation = ColorTween(
      begin: Colors.white,
      end: Colors.white,
    ).animate(_swipeController);
  }
  
  @override
  void dispose() {
    _swipeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }
  
  void _onPanStart(DragStartDetails details) {
    _isDragging = true;
    _dragStartX = details.globalPosition.dx;
    _scaleController.forward();
  }
  
  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    
    final deltaX = details.globalPosition.dx - _dragStartX;
    final screenWidth = MediaQuery.of(context).size.width;
    final progress = (deltaX / screenWidth).clamp(-1.0, 1.0);
    
    _swipeController.value = progress.abs();
    _swipeAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(progress * 0.3, 0),
    ).animate(_swipeController);
    
    // Update color based on swipe direction
    if (progress > 0.3) {
      // Swipe right - Accept (Green)
      _colorAnimation = ColorTween(
        begin: Colors.white,
        end: AppColors.success.withOpacity(0.1),
      ).animate(_swipeController);
    } else if (progress < -0.3) {
      // Swipe left - Decline (Red)
      _colorAnimation = ColorTween(
        begin: Colors.white,
        end: AppColors.error.withOpacity(0.1),
      ).animate(_swipeController);
    } else {
      _colorAnimation = ColorTween(
        begin: Colors.white,
        end: Colors.white,
      ).animate(_swipeController);
    }
    
    setState(() {});
  }
  
  void _onPanEnd(DragEndDetails details) {
    if (!_isDragging) return;
    
    _isDragging = false;
    _scaleController.reverse();
    
    final velocity = details.velocity.pixelsPerSecond.dx;
    final screenWidth = MediaQuery.of(context).size.width;
    final progress = _swipeController.value;
    
    if (progress > 0.3 || velocity > screenWidth * 0.5) {
      // Accept action
      _performAcceptAnimation();
    } else if (progress > 0.3 || velocity < -screenWidth * 0.5) {
      // Decline action  
      _performDeclineAnimation();
    } else {
      // Reset to original position
      _swipeController.reverse();
    }
  }
  
  void _performAcceptAnimation() {
    HapticFeedback.mediumImpact();
    
    _swipeController.animateTo(1.0).then((_) {
      widget.onAccept();
      _swipeController.reset();
    });
  }
  
  void _performDeclineAnimation() {
    HapticFeedback.lightImpact();
    
    _swipeController.animateTo(1.0).then((_) {
      widget.onDecline();
      _swipeController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: AnimatedBuilder(
        animation: Listenable.merge([_swipeController, _scaleController]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.translate(
              offset: _swipeAnimation.value,
              child: Container(
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: _colorAnimation.value,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10.r,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                  border: widget.order.isPriority 
                    ? Border.all(color: AppColors.warning, width: 2)
                    : null,
                ),
                child: widget.isCompact 
                  ? _buildCompactCard() 
                  : _buildFullCard(),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildCompactCard() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          // Priority indicator
          if (widget.order.isPriority)
            Container(
              width: 4.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          if (widget.order.isPriority) SizedBox(width: 12.w),
          
          // Customer info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.order.customerName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${widget.order.distance.toStringAsFixed(1)} km away',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Payment method
          _buildPaymentMethodChip(widget.order.paymentMethod),
          
          SizedBox(width: 12.w),
          
          // Earnings
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.riderPrimary,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'PHP ${widget.order.riderCommission.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFullCard() {
    return Column(
      children: [
        // Header with order number and earnings
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: widget.order.isPriority 
              ? AppColors.warning.withOpacity(0.1)
              : AppColors.riderPrimary.withOpacity(0.05),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16.r),
              topRight: Radius.circular(16.r),
            ),
          ),
          child: Row(
            children: [
              if (widget.order.isPriority) ...[
                Icon(
                  Icons.star,
                  color: AppColors.warning,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
              ],
              Text(
                widget.order.orderNumber,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.riderPrimary,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'PHP ${widget.order.riderCommission.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              // Customer Info
              Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: AppColors.riderPrimary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      color: AppColors.riderPrimary,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.order.customerName,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          widget.order.customerPhone,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildPaymentMethodChip(widget.order.paymentMethod),
                ],
              ),

              SizedBox(height: 16.h),

              // Locations
              _buildLocationRow(
                icon: Icons.store_outlined,
                iconColor: AppColors.info,
                title: 'Pickup',
                address: widget.order.pickupAddress,
              ),

              SizedBox(height: 12.h),

              _buildLocationRow(
                icon: Icons.location_on_outlined,
                iconColor: AppColors.success,
                title: 'Delivery',
                address: widget.order.deliveryAddress,
              ),

              SizedBox(height: 16.h),

              // Order details
              Row(
                children: [
                  _buildOrderDetail(
                    icon: Icons.straighten,
                    label: 'Distance',
                    value: '${widget.order.distance.toStringAsFixed(1)} km',
                  ),
                  SizedBox(width: 20.w),
                  _buildOrderDetail(
                    icon: Icons.payments_outlined,
                    label: 'Delivery Fee',
                    value: 'PHP ${widget.order.deliveryFee.toStringAsFixed(0)}',
                  ),
                  SizedBox(width: 20.w),
                  _buildOrderDetail(
                    icon: Icons.schedule,
                    label: 'Posted',
                    value: _getTimeAgo(widget.order.createdAt),
                  ),
                ],
              ),

              if (widget.order.specialInstructions != null) ...[
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColors.info.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          widget.order.specialInstructions!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.info,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 20.h),

              // Dynamic action buttons based on order status
              _buildActionButtons(),
              
              // Swipe hint (only for pending orders)
              if (!_isDragging && widget.order.status == OrderStatus.pending) ...[
                SizedBox(height: 12.h),
                Text(
                  '👈 Swipe left to decline • Swipe right to accept 👉',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.textLight,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // Build action buttons based on order status following FLOW.md workflow
  Widget _buildActionButtons() {
    switch (widget.order.status) {
      case OrderStatus.pending:
        // Show Accept/Decline buttons
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onDecline,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.error),
                  foregroundColor: AppColors.error,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Decline',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: widget.onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.riderPrimary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check, size: 18.sp),
                    SizedBox(width: 6.w),
                    Text(
                      'Accept Order',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case OrderStatus.accepted:
      case OrderStatus.waitingForMerchant:
      case OrderStatus.merchantPreparing:
        // Waiting states - show status only with appropriate message
        String waitingMessage = 'Waiting for merchant to prepare';
        if (widget.order.status == OrderStatus.merchantPreparing) {
          waitingMessage = 'Merchant is preparing your order';
        }
        
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.warning),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                waitingMessage,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        );

      case OrderStatus.readyForPickup:
        // Ready for pickup - show navigate to pickup button
        return ElevatedButton(
          onPressed: widget.onNavigate,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success.withValues(alpha: 0.8),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_shipping, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Go to Pickup Location',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case OrderStatus.enRoute:
        // Going to pickup location - show navigate button
        return ElevatedButton(
          onPressed: widget.onNavigate,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.info,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.navigation, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Navigate to Pickup',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case OrderStatus.pickedUp:
        // Ready for pickup (merchant clicked "rider out") - show pickup button with camera
        return ElevatedButton(
          onPressed: widget.onPickup,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.camera_alt, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Pickup & Take Photo',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case OrderStatus.delivering:
        // Currently delivering - show complete delivery button
        return ElevatedButton(
          onPressed: widget.onDeliver,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.riderPrimary,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_turned_in, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Complete Delivery',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case OrderStatus.delivered:
        // Order completed - show completed status
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Delivery Completed • PHP ${widget.order.riderCommission.toStringAsFixed(0)} Earned',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String address,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32.w,
          height: 32.h,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 16.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: iconColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                address,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderDetail({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            size: 16.sp,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodChip(PaymentMethod paymentMethod) {
    Color chipColor;
    IconData chipIcon;
    
    switch (paymentMethod) {
      case PaymentMethod.cash:
        chipColor = AppColors.success;
        chipIcon = Icons.money;
        break;
      case PaymentMethod.gcash:
        chipColor = AppColors.info;
        chipIcon = Icons.account_balance_wallet;
        break;
      case PaymentMethod.card:
        chipColor = AppColors.warning;
        chipIcon = Icons.credit_card;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            chipIcon,
            size: 12.sp,
            color: chipColor,
          ),
          SizedBox(width: 4.w),
          Text(
            paymentMethod.displayName,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: chipColor,
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}