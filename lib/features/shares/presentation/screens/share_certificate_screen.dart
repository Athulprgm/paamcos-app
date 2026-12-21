import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class ShareCertificateScreen extends ConsumerStatefulWidget {
  const ShareCertificateScreen({super.key, required this.transactionId});

  final int transactionId;

  @override
  ConsumerState<ShareCertificateScreen> createState() =>
      _ShareCertificateScreenState();
}

class _ShareCertificateScreenState
    extends ConsumerState<ShareCertificateScreen> {
  int _selectedViewIndex = 0; // 0 = Banner Template, 1 = Card View

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ShareCertificateModel> certAsync =
        ref.watch(shareCertificateProvider(widget.transactionId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(
            RouteNames.shareTransaction(widget.transactionId),
          ),
        ),
        title: Text(
          'Digital Share Certificate',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ),
      body: certAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load certificate',
          error: err,
          onRetry: () =>
              ref.refresh(shareCertificateProvider(widget.transactionId)),
        ),
        data: (ShareCertificateModel cert) {
          final String issueDate = cert.issuedAt != null
              ? DateFormat('dd MMM yyyy').format(cert.issuedAt!.toLocal())
              : '—';

          return ResponsiveLayout.constrainWidth(
            context,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Segmented Toggle Switch
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade900
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _SegmentTab(
                          label: 'Official Banner',
                          icon: Icons.picture_in_picture_alt_rounded,
                          isSelected: _selectedViewIndex == 0,
                          onTap: () => setState(() => _selectedViewIndex = 0),
                        ),
                        const SizedBox(width: 4),
                        _SegmentTab(
                          label: 'Mobile View',
                          icon: Icons.badge_outlined,
                          isSelected: _selectedViewIndex == 1,
                          onTap: () => setState(() => _selectedViewIndex = 1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Main Content View
                if (_selectedViewIndex == 0)
                  PristineBannerCertificateView(
                    cert: cert,
                    issueDate: issueDate,
                  )
                else
                  DigitalShareCertificateCard(
                    cert: cert,
                    issueDate: issueDate,
                  ),

                const SizedBox(height: 20),

                // Actions
                if (cert.printableUrl != null &&
                    cert.printableUrl!.isNotEmpty) ...<Widget>[
                  ElevatedButton.icon(
                    onPressed: () =>
                        UrlLauncherHelper.openExternal(cert.printableUrl!),
                    icon: const Icon(Icons.print_rounded),
                    label: const Text('Open Printable Certificate (PDF)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF09582A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF09582A) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.grey.shade600,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Certificate rendered overlaying dynamic fields directly on top of the
/// official `assets/images/share_certificate_template.jpg` template image.
class PristineBannerCertificateView extends StatelessWidget {
  const PristineBannerCertificateView({
    super.key,
    required this.cert,
    required this.issueDate,
  });

  final ShareCertificateModel cert;
  final String issueDate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double baseWidth = 1024.0;
        const double baseHeight = 682.0;
        final double scale = constraints.maxWidth / baseWidth;
        final double cardHeight = baseHeight * scale;

        return InteractiveViewer(
          minScale: 1.0,
          maxScale: 2.5,
          child: Container(
            width: constraints.maxWidth,
            height: cardHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16 * scale),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: <Widget>[
                // Official Background Certificate Template Image (1024x682)
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/share_certificate_template.jpg',
                    fit: BoxFit.fill,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF09582A),
                      child: const Center(
                        child: Text(
                          'Certificate Template Image Not Found',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),

                // 1. Certificate No. Box (Top Left)
                Positioned(
                  left: 159 * scale,
                  top: 270 * scale,
                  width: 168 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: cert.certificateNumber,
                    scale: scale,
                  ),
                ),

                // 2. Share Account Box (Top Middle)
                Positioned(
                  left: 456 * scale,
                  top: 270 * scale,
                  width: 169 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: cert.shareAccountNumber,
                    scale: scale,
                  ),
                ),

                // 3. Issue Date Box (Top Right)
                Positioned(
                  left: 755 * scale,
                  top: 270 * scale,
                  width: 172 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: issueDate,
                    scale: scale,
                  ),
                ),

                // 4. Center Certificate Declaration Statement Box
                Positioned(
                  left: 73 * scale,
                  top: 324 * scale,
                  width: 877 * scale,
                  height: 88 * scale,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14 * scale,
                      vertical: 4 * scale,
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 849 * scale,
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.5 * scale,
                              height: 1.38,
                              color: const Color(0xFF1B2A1E),
                            ),
                            children: <TextSpan>[
                              const TextSpan(text: 'This is to certify that '),
                              TextSpan(
                                text: cert.holderName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF09582A),
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' (${cert.holderCode}, ${cert.holderType.label}) is the registered holder of ',
                              ),
                              TextSpan(
                                text: '${cert.sharesCount}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF09582A),
                                ),
                              ),
                              const TextSpan(
                                text: ' fully paid-up Equity Shares of ',
                              ),
                              TextSpan(
                                text: InrFormatter.formatWhole(cert.sharePrice),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const TextSpan(text: ' each, totaling '),
                              TextSpan(
                                text: InrFormatter.format(cert.totalAmount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF09582A),
                                ),
                              ),
                              TextSpan(
                                text: cert.distinctiveRange != null &&
                                        cert.distinctiveRange!.isNotEmpty
                                    ? '. Distinctive Nos: ${cert.distinctiveRange}.'
                                    : '.',
                              ),
                              if (cert.amountInWords.isNotEmpty)
                                TextSpan(
                                  text: ' (${cert.amountInWords} Only)',
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Color(0xFF37474F),
                                  ),
                                ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),

                // 5. Shares Allotted (This Tranche) Box
                Positioned(
                  left: 164 * scale,
                  top: 476 * scale,
                  width: 163 * scale,
                  height: 20 * scale,
                  child: _BannerPillText(
                    text: '${cert.sharesCount} Shares',
                    scale: scale,
                  ),
                ),

                // 6. Cumulative Shareholding Box
                Positioned(
                  left: 460 * scale,
                  top: 472 * scale,
                  width: 179 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: '${cert.sharesCount} Shares',
                    scale: scale,
                  ),
                ),

                // 7. Payment Receipt Ref. Box
                Positioned(
                  left: 771 * scale,
                  top: 468 * scale,
                  width: 161 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: cert.distinctiveRange ?? cert.certificateNumber,
                    scale: scale,
                  ),
                ),

                // 8. Authorized By Box (Bottom Left)
                Positioned(
                  left: 95 * scale,
                  top: 576 * scale,
                  width: 236 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: cert.branchName ?? 'Authorized Signatory',
                    scale: scale,
                  ),
                ),

                // 9. Official Share Seal Text Box (Bottom Center inside green seal)
                Positioned(
                  left: 464 * scale,
                  top: 601 * scale,
                  width: 95 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: '${InrFormatter.formatWhole(cert.sharePrice)} / Share',
                    scale: scale,
                    textColor: const Color(0xFF09582A),
                    fontWeight: FontWeight.w800,
                  ),
                ),

                // 10. Transaction Ref. Box (Bottom Right)
                Positioned(
                  left: 691 * scale,
                  top: 572 * scale,
                  width: 236 * scale,
                  height: 22 * scale,
                  child: _BannerPillText(
                    text: cert.distinctiveRange ?? cert.certificateNumber,
                    scale: scale,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BannerPillText extends StatelessWidget {
  const _BannerPillText({
    required this.text,
    required this.scale,
    this.textColor = const Color(0xFF09582A),
    this.fontWeight = FontWeight.w700,
  });

  final String text;
  final double scale;
  final Color textColor;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6 * scale),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text.isEmpty ? '—' : text,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 12.0 * scale,
              fontWeight: fontWeight,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class DigitalShareCertificateCard extends StatelessWidget {
  const DigitalShareCertificateCard({
    super.key,
    required this.cert,
    required this.issueDate,
  });

  final ShareCertificateModel cert;
  final String issueDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF09582A), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF09582A).withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _CertificateCornerPainter(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    const PristineEmblemLogo(size: 54),
                    const SizedBox(width: 12),
                    Container(
                      width: 1.5,
                      height: 46,
                      color: const Color(0xFF09582A),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'PRISTINEAGRO AND ALLIED',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF09582A),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'MULTI-STATE CO-OPERATIVE SOCIETY LIMITED',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF263238),
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 1,
                            color:
                                const Color(0xFF09582A).withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Certificate Main Title
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: 'DIGITAL ',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF09582A),
                          letterSpacing: 0.5,
                        ),
                      ),
                      TextSpan(
                        text: 'SHARE CERTIFICATE',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2E7D32),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                // Rule Subtitle with Lines
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        'Issued under the Co-operative Society Share Capital Rules',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF388E3C),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 1: Certificate No | Share Account | Issue Date
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFC8E6C9),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _CertFieldItem(
                          icon: Icons.card_membership_rounded,
                          label: 'Certificate No.',
                          value: cert.certificateNumber,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 1,
                        height: 48,
                        color: const Color(0xFFA5D6A7),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _CertFieldItem(
                          icon: Icons.layers_outlined,
                          label: 'Share Account',
                          value: cert.shareAccountNumber,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 1,
                        height: 48,
                        color: const Color(0xFFA5D6A7),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _CertFieldItem(
                          icon: Icons.calendar_today_rounded,
                          label: 'Issue Date',
                          value: issueDate,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Certification Statement Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFB2DFDB),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF1B2A1E),
                          ),
                          children: <TextSpan>[
                            const TextSpan(text: 'Certifies that '),
                            TextSpan(
                              text: cert.holderName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF09582A),
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' (${cert.holderCode}, ${cert.holderType.label}) is the registered holder of ',
                            ),
                            TextSpan(
                              text: '${cert.sharesCount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF09582A),
                              ),
                            ),
                            const TextSpan(
                              text: ' fully paid-up Equity Shares of ',
                            ),
                            TextSpan(
                              text: InrFormatter.formatWhole(cert.sharePrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const TextSpan(text: ' each, totaling '),
                            TextSpan(
                              text: InrFormatter.format(cert.totalAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF09582A),
                              ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                      if (cert.distinctiveRange != null &&
                          cert.distinctiveRange!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          'Distinctive Nos: ${cert.distinctiveRange}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF37474F),
                          ),
                        ),
                      ],
                      if (cert.amountInWords.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          'Capital: ${cert.amountInWords} Only',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF546E7A),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Row 2: Shares Allotted | Cumulative Shareholding | Payment Receipt Ref.
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFC8E6C9),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _CertFieldItem(
                          icon: Icons.paid_outlined,
                          label: 'Shares Allotted\n(This Tranche)',
                          value: '${cert.sharesCount}',
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 1,
                        height: 52,
                        color: const Color(0xFFA5D6A7),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _CertFieldItem(
                          icon: Icons.groups_outlined,
                          label: 'Cumulative Shareholding',
                          value: '${cert.sharesCount}',
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 1,
                        height: 52,
                        color: const Color(0xFFA5D6A7),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _CertFieldItem(
                          icon: Icons.receipt_long_outlined,
                          label: 'Payment Receipt Ref.',
                          value:
                              cert.distinctiveRange ?? cert.certificateNumber,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Footer Section
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    // Left: Authorized By
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Authorized By',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(height: 4),
                          _ValuePillBox(
                            value: cert.branchName ?? 'Authorized Signatory',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Center: Official Share Seal
                    const _OfficialShareSealBadge(),

                    const SizedBox(width: 6),

                    // Right: Transaction Ref & Verified Digital Record
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          const Text(
                            'Transaction Ref.',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(height: 4),
                          _ValuePillBox(
                            value: cert.distinctiveRange ??
                                cert.certificateNumber,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0xFF81C784),
                                width: 1,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 13,
                                  color: Color(0xFF2E7D32),
                                ),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Verified Digital Record',
                                    style: TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1B5E20),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CertFieldItem extends StatelessWidget {
  const _CertFieldItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2E7D32),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _ValuePillBox(value: value),
      ],
    );
  }
}

class _ValuePillBox extends StatelessWidget {
  const _ValuePillBox({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFB2DFDB),
          width: 1,
        ),
      ),
      child: Text(
        value.isEmpty ? '—' : value,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Space Grotesk',
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF09582A),
        ),
      ),
    );
  }
}

class _OfficialShareSealBadge extends StatelessWidget {
  const _OfficialShareSealBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF09582A),
        border: Border.all(color: const Color(0xFF81C784), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF09582A).withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.eco_rounded,
            color: Color(0xFFAED581),
            size: 16,
          ),
          const SizedBox(height: 2),
          const Text(
            'OFFICIAL\nSHARE SEAL',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 7.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.0,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'VERIFIED',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 7,
                fontWeight: FontWeight.w900,
                color: Color(0xFF09582A),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateCornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Top-right corner organic green curves
    final Path topRightDark = Path();
    topRightDark.moveTo(size.width * 0.65, 0);
    topRightDark.quadraticBezierTo(
      size.width * 0.92,
      size.height * 0.04,
      size.width,
      size.height * 0.20,
    );
    topRightDark.lineTo(size.width, 0);
    topRightDark.close();
    canvas.drawPath(
      topRightDark,
      Paint()..color = const Color(0xFF09582A).withValues(alpha: 0.12),
    );

    final Path topRightLime = Path();
    topRightLime.moveTo(size.width * 0.78, 0);
    topRightLime.quadraticBezierTo(
      size.width * 0.96,
      size.height * 0.06,
      size.width,
      size.height * 0.28,
    );
    topRightLime.lineTo(size.width, 0);
    topRightLime.close();
    canvas.drawPath(
      topRightLime,
      Paint()..color = const Color(0xFF7CB342).withValues(alpha: 0.20),
    );

    // Bottom-left corner organic green curves
    final Path bottomLeftDark = Path();
    bottomLeftDark.moveTo(0, size.height * 0.82);
    bottomLeftDark.quadraticBezierTo(
      size.width * 0.06,
      size.height * 0.95,
      size.width * 0.35,
      size.height,
    );
    bottomLeftDark.lineTo(0, size.height);
    bottomLeftDark.close();
    canvas.drawPath(
      bottomLeftDark,
      Paint()..color = const Color(0xFF09582A).withValues(alpha: 0.12),
    );

    final Path bottomLeftLime = Path();
    bottomLeftLime.moveTo(0, size.height * 0.72);
    bottomLeftLime.quadraticBezierTo(
      size.width * 0.12,
      size.height * 0.94,
      size.width * 0.22,
      size.height,
    );
    bottomLeftLime.lineTo(0, size.height);
    bottomLeftLime.close();
    canvas.drawPath(
      bottomLeftLime,
      Paint()..color = const Color(0xFF7CB342).withValues(alpha: 0.20),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
