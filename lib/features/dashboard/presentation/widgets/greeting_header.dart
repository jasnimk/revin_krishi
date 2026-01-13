import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class GreetingHeader extends StatelessWidget {
  final String city;
  final String state;

  const GreetingHeader({
    super.key,
    required this.city,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getGreeting(),
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        SizedBox(height: 4.h),
        Row(
          children: [
            Icon(
              Icons.location_on,
              size: 16.sp,
              color: AppColors.primary,
            ),
            SizedBox(width: 4.w),
            Text(
              '$city, $state',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning, Farmer';
    if (hour < 17) return 'Good Afternoon, Farmer';
    return 'Good Evening, Farmer';
  }
}
