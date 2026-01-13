import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum SnackbarType { success, error, info, warning }

class CustomSnackbar {
  static String? _lastMessage;
  static DateTime? _lastShownTime;
  static const _duplicateThreshold = Duration(milliseconds: 500);

  static void show(
    BuildContext context, {
    String? title,
    String? message,
    SnackbarType type = SnackbarType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final String displayTitle = title ?? '';
    final String displayMessage = message ?? title ?? '';

    if (displayTitle.isEmpty && displayMessage.isEmpty) return;

    final bool isSingleLine = displayTitle.isEmpty || displayMessage.isEmpty;

    // Only apply duplicate suppression for non-error messages
    final now = DateTime.now();
    if (type != SnackbarType.error &&
        _lastMessage == displayMessage &&
        _lastShownTime != null &&
        now.difference(_lastShownTime!) < _duplicateThreshold) {
      return;
    }

    _lastMessage = displayMessage;
    _lastShownTime = now;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _backgroundColor(type),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        duration: duration,
        content: Row(
          crossAxisAlignment:
              isSingleLine ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            _icon(type),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: isSingleLine
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  if (displayTitle.isNotEmpty && message != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: 2.h),
                      child: Text(
                        displayTitle,
                        textAlign: isSingleLine ? TextAlign.center : TextAlign.start,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (displayMessage.isNotEmpty)
                    Text(
                      displayMessage,
                      textAlign: isSingleLine ? TextAlign.center : TextAlign.start,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
              child: Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Icon(
                  Icons.close,
                  size: 18.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _icon(SnackbarType type) {
    final color = _solidColor(type);

    return Container(
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.2),
      ),
      child: Icon(
        _iconData(type),
        size: 18.sp,
        color: Colors.white,
      ),
    );
  }

  static IconData _iconData(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return Icons.check;
      case SnackbarType.error:
        return Icons.error_outline;
      case SnackbarType.warning:
        return Icons.warning_amber_rounded;
      case SnackbarType.info:
        return Icons.info_outline;
    }
  }

  static Color _solidColor(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return const Color(0xFF10B981);
      case SnackbarType.error:
        return const Color(0xFFEF4444);
      case SnackbarType.warning:
        return const Color(0xFFF59E0B);
      case SnackbarType.info:
        return const Color(0xFF3B82F6);
    }
  }

  static Color _backgroundColor(SnackbarType type) {
    return _solidColor(type);
  }

  // Shortcuts
  static void success(BuildContext context, String message, {String? title}) {
    show(
      context,
      title: title ?? 'Success',
      message: message,
      type: SnackbarType.success,
    );
  }

  static void error(BuildContext context, String message, {String? title}) {
    show(
      context,
      title: title ?? 'Error',
      message: message,
      type: SnackbarType.error,
    );
  }

  static void warning(BuildContext context, String message, {String? title}) {
    show(
      context,
      title: title ?? 'Warning',
      message: message,
      type: SnackbarType.warning,
    );
  }

  static void info(BuildContext context, String message, {String? title}) {
    show(
      context,
      title: title,
      message: message,
      type: SnackbarType.info,
    );
  }

  static void comingSoon(BuildContext context) {
    info(
      context,
      'Will be implemented soon',
      title: 'Coming Soon',
    );
  }
}
