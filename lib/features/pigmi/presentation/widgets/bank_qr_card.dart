import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/qr_matrix_view.dart';

/// Displays the Bank UPI QR code with support for amount-prefilled dynamic QR
/// (default when available) and toggling back to the static uploaded QR image.
class BankQrCard extends StatelessWidget {
  const BankQrCard({
    super.key,
    required this.qr,
    required this.amount,
    required this.usePrefilledQr,
    required this.onToggleMode,
  });

  final PigmiBankQrModel qr;
  final double? amount;
  final bool usePrefilledQr;
  final ValueChanged<bool> onToggleMode;

  @override
  Widget build(BuildContext context) {
    final bool hasStatic = qr.qrImageUrl != null && qr.qrImageUrl!.isNotEmpty;
    final bool hasMatrix = qr.qrMatrix != null && qr.qrMatrix!.isNotEmpty;
    final double displayAmount = (amount != null && amount! > 0)
        ? amount!
        : (qr.prefilledAmount ?? 0);
    final bool showAmount = displayAmount > 0;
    final bool isPrefilledActive = usePrefilledQr && hasMatrix;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        children: <Widget>[
          Text(
            qr.bankName.isNotEmpty ? qr.bankName : 'Bank UPI QR',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (showAmount) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              InrFormatter.format(displayAmount),
              style: const TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.success,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (hasStatic && hasMatrix) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                ChoiceChip(
                  label: const Text('Static QR'),
                  selected: !usePrefilledQr,
                  onSelected: (_) => onToggleMode(false),
                ),
                ChoiceChip(
                  label: const Text('Amount prefilled'),
                  selected: usePrefilledQr,
                  onSelected: (_) => onToggleMode(true),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (!isPrefilledActive && hasStatic)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.cardBorderColor),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  qr.qrImageUrl!,
                  height: 190,
                  width: 190,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => hasMatrix
                      ? QrMatrixView(matrix: qr.qrMatrix!, size: 190)
                      : const Icon(Icons.qr_code_2_rounded, size: 110),
                ),
              ),
            )
          else if (hasMatrix)
            QrMatrixView(
              matrix: qr.qrMatrix!,
              size: 190,
            )
          else ...<Widget>[
            Icon(
              Icons.qr_code_2_rounded,
              size: 88,
              color: context.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              'Bank UPI QR is not configured yet in Head Office settings.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: context.textSecondary),
            ),
          ],
          if (showAmount && (hasMatrix || hasStatic)) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              isPrefilledActive
                  ? 'Ask them to scan — ${InrFormatter.format(displayAmount)} fills in automatically.'
                  : 'Ask them to scan and enter ${InrFormatter.format(displayAmount)}.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: context.textSecondary),
            ),
          ],
          if (qr.upiId.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            SelectableText(
              'UPI ID: ${qr.upiId}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
