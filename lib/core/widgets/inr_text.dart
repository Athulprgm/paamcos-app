import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';

/// Reusable currency `Text` that always renders `₹` with `en_IN` grouping and
/// `FontFeature.tabularFigures()` so digits align vertically.
class InrText extends StatelessWidget {
  const InrText(
    this.value, {
    super.key,
    this.style,
    this.compact = false,
    this.whole = false,
    this.color,
    this.textAlign,
    this.maxLines,
  });

  /// The raw amount.
  final double value;

  /// Base style (defaults to `AppTypography.amount()`).
  final TextStyle? style;

  /// `₹1.25L` / `₹2.30Cr` shorthand instead of the full value.
  final bool compact;

  /// Drop the decimals (`₹1,25,000` instead of `₹1,25,000.00`).
  final bool whole;

  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;

  String get _text {
    if (compact) return InrFormatter.compact(value);
    if (whole) return InrFormatter.formatWhole(value);
    return InrFormatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle base = style ??
        (compact ? AppTypography.amountCompact() : AppTypography.amount());

    return Text(
      _text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
      style: base.copyWith(
        color: color ?? base.color,
        fontFeatures: AppTypography.tabularFigures,
      ),
    );
  }
}
