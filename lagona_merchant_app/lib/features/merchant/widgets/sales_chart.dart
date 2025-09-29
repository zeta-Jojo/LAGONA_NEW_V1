import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';

class SalesChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const SalesChart({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyChart();
    }

    return CustomPaint(
      size: Size(double.infinity, 160.h),
      painter: SalesChartPainter(data),
    );
  }

  Widget _buildEmptyChart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 48.sp,
            color: AppTheme.neutral400,
          ),
          SizedBox(height: 12.h),
          Text(
            'No data available',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
          ),
        ],
      ),
    );
  }
}

class SalesChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;

  SalesChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = AppTheme.lagonaPrimaryOrange
      ..strokeWidth = 2.w
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    // Find max revenue for scaling
    double maxRevenue = 0;
    for (final point in data) {
      final revenue = (point['revenue'] as double);
      if (revenue > maxRevenue) {
        maxRevenue = revenue;
      }
    }

    if (maxRevenue == 0) return;

    final stepX = size.width / (data.length - 1);

    // Create line path
    for (int i = 0; i < data.length; i++) {
      final revenue = (data[i]['revenue'] as double);
      final x = i * stepX;
      final y = size.height - (revenue / maxRevenue) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    // Complete fill path
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Draw fill
    canvas.drawPath(fillPath, fillPaint);

    // Draw line
    canvas.drawPath(path, paint);

    // Draw points
    final pointPaint = Paint()
      ..color = AppTheme.lagonaPrimaryOrange
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final revenue = (data[i]['revenue'] as double);
      final x = i * stepX;
      final y = size.height - (revenue / maxRevenue) * size.height;

      canvas.drawCircle(Offset(x, y), 4.w, pointPaint);

      // Draw white inner circle
      canvas.drawCircle(
        Offset(x, y),
        2.w,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}