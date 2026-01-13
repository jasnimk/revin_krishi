import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/crop_summary_model.dart';

class CropCard extends StatelessWidget {
  final CropSummaryModel crop;
  final VoidCallback? onTap;

  const CropCard({
    super.key,
    required this.crop,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220.w,
        margin: EdgeInsets.only(right: 12.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120.h,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              image: crop.imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(crop.imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                if (crop.imageUrl == null)
                  Center(
                    child: Icon(
                      Icons.agriculture,
                      size: 60.sp,
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
                Positioned(
                  top: 8.h,
                  left: 8.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: crop.healthStatus == 'Excellent'
                          ? AppColors.primary
                          : AppColors.secondary,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          crop.healthStatus == 'Excellent'
                              ? Icons.check_circle
                              : Icons.warning,
                          size: 12.sp,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '${crop.healthStatus.toUpperCase()} HEALTH',
                          style: TextStyle(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(12.r)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${crop.name} (${crop.variety})',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  crop.growthStage,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textLight,
                  ),
                ),
                SizedBox(height: 8.h),
                LinearProgressIndicator(
                  value: crop.daysSincePlanting /
                      (crop.daysSincePlanting + crop.harvestInDays),
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    crop.healthStatus == 'Excellent'
                        ? AppColors.primary
                        : AppColors.secondary,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 14.sp,
                      color: AppColors.textLight,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Harvest in ${crop.harvestInDays} days',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
