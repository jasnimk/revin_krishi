import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/task_model.dart';

class TaskItem extends StatelessWidget {
  final TaskModel task;

  const TaskItem({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              _getIconData(task.iconCode),
              size: 24.sp,
              color: AppColors.secondary,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${task.description} • ${task.dueTime}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 20.sp,
            color: AppColors.textLight,
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String code) {
    switch (code) {
      case 'bug_report':
        return Icons.bug_report;
      case 'grass':
        return Icons.grass;
      case 'science':
        return Icons.science;
      case 'content_cut':
        return Icons.content_cut;
      default:
        return Icons.check_circle;
    }
  }
}
