import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/forecast_model.dart';

class AgriculturalAlertsSection extends StatelessWidget {
  final List<AgriculturalAlert> alerts;

  const AgriculturalAlertsSection({
    super.key,
    required this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            'Agricultural Outlook',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.5,
            ),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return _AlertCard(alert: alert);
            },
          ),
        ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  final AgriculturalAlert alert;

  const _AlertCard({required this.alert});

  Color get _backgroundColor {
    switch (alert.type) {
      case 'frost':
        return const Color(0xFFE3F2FD);
      case 'heat':
        return const Color(0xFFFFEBEE);
      case 'rain':
        return const Color(0xFFE1F5FE);
      case 'drought':
        return const Color(0xFFFFF3E0);
      case 'favorable':
        return const Color(0xFFE8F5E9);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color get _priorityColor {
    return alert.priority == AlertPriority.high
        ? const Color(0xFFEF5350)
        : const Color(0xFF66BB6A);
  }

  IconData get _icon {
    switch (alert.type) {
      case 'frost':
        return Icons.ac_unit;
      case 'heat':
        return Icons.wb_sunny;
      case 'rain':
        return Icons.water_drop;
      case 'drought':
        return Icons.water_drop_outlined;
      case 'favorable':
        return Icons.check_circle_outline;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                _icon,
                size: 24.sp,
                color: _priorityColor,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  alert.title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: _priorityColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Text(
              alert.priority == AlertPriority.high ? 'ACTION NEEDED' : 'GOOD CONDITIONS',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
