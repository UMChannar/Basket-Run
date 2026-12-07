import 'package:basket_run/core/theme/app_colors.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum _SnackTone { success, error, info }

abstract final class AppSnackBar {
  static void showSuccess(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) => _show(
    context,
    message: message,
    tone: _SnackTone.success,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void showError(BuildContext context, String message) =>
      _show(context, message: message, tone: _SnackTone.error);

  static void showInfo(BuildContext context, String message) =>
      _show(context, message: message, tone: _SnackTone.info);

  static void _show(
    BuildContext context, {
    required String message,
    required _SnackTone tone,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (icon, accent) = switch (tone) {
      _SnackTone.success => (Icons.check_circle_rounded, AppColors.darkPrimary),
      _SnackTone.error => (Icons.error_rounded, AppColors.darkError),
      _SnackTone.info => (Icons.info_rounded, AppColors.darkAccent),
    };

    final bg = isDark ? const Color(0xFF223128) : AppColors.lightInk;
    const fg = Color(0xFFF4FAF6);

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          persist: false,
          backgroundColor: bg,
          elevation: 6,
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: accent.withValues(alpha: 0.35)),
          ),
          duration: Duration(milliseconds: actionLabel != null ? 2100 : 1500),
          content: Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: fg, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: accent,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
