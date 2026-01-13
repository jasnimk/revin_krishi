import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/advisory_model.dart';

class AdvisoryCard extends StatelessWidget {
  final AdvisoryModel advisory;

  const AdvisoryCard({
    super.key,
    required this.advisory,
  });

  @override
  Widget build(BuildContext context) {
    final isUrgent = advisory.severity == AdvisorySeverity.urgent;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.water_drop,
                size: 20.sp,
                color: isUrgent ? Colors.white : AppColors.primary,
              ),
              SizedBox(width: 8.w),
              Text(
                isUrgent ? 'URGENT ADVISORY' : 'ADVISORY',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: isUrgent ? Colors.white.withValues(alpha: 0.9) : AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            advisory.title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: isUrgent ? Colors.white : AppColors.text,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            advisory.description,
            style: TextStyle(
              fontSize: 13.sp,
              color: isUrgent ? Colors.white.withValues(alpha: 0.9) : AppColors.textLight,
              height: 1.4,
            ),
          ),
          if (isUrgent) ...[
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                elevation: 0,
                minimumSize: Size(double.infinity, 40.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Confirm Irrigation',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
