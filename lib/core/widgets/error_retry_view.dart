import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';

/// Standardized error display with a retry button.
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.error,
    required this.onRetry,
    this.title = 'Something went wrong',
    this.compact = false,
  });

  final Object error;
  final VoidCallback onRetry;
  final String title;
  final bool compact;

  String get _message {
    if (error is AppException) return (error as AppException).userFriendlyMessage;
    if (error is DioException) return ApiErrorMapper.fromDio(error as DioException).userFriendlyMessage;
    return ApiErrorMapper.fromObject(error).userFriendlyMessage;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 30,
          vertical: compact ? 24 : 48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: compact ? 60 : 78,
              height: compact ? 60 : 78,
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border:
                    Border.all(color: AppColors.danger.withValues(alpha: 0.45)),
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: compact ? 28 : 36,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title == 'Something went wrong'
                  ? context.bi('Something went wrong', 'എന്തോ പിശക് സംഭവിച്ചു')
                  : title,
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium.copyWith(
                color: context.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _message,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: context.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20, color: AppColors.ink),
              label: Text(
                context.bi('Try Again', 'വീണ്ടും ശ്രമിക്കുക'),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentLime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                minimumSize: const Size(0, 56),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
