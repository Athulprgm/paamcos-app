import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/data/repositories/pigmi_repository.dart';
import 'package:multicred_agent/features/pigmi/data/services/upi_ocr_parser.dart';
import 'package:multicred_agent/features/pigmi/data/services/upi_ocr_service.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/deposit_amount_collection_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_collect_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/upi_camera_capture_screen.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class _FakeOcrEngine implements OcrTextEngine {
  _FakeOcrEngine(this.responseText, {this.shouldThrow = false});

  final String responseText;
  final bool shouldThrow;

  @override
  Future<String> extractText(String imagePath) async {
    if (shouldThrow) {
      throw Exception('ML Kit recognizer unavailable');
    }
    return responseText;
  }
}

class _RecordedOcrPigmiSubmission {
  const _RecordedOcrPigmiSubmission({
    required this.utrNumber,
    required this.transactionDate,
    required this.transactionTime,
    required this.ocrCaptureUsed,
    required this.ocrRawUtr,
    required this.ocrCorrected,
    required this.ocrCorrectionFields,
    required this.screenshotPath,
  });

  final String? utrNumber;
  final String? transactionDate;
  final String? transactionTime;
  final bool ocrCaptureUsed;
  final String? ocrRawUtr;
  final bool ocrCorrected;
  final List<String>? ocrCorrectionFields;
  final String? screenshotPath;
}

class _FakeOcrPigmiRepository extends PigmiRepository {
  _FakeOcrPigmiRepository(Ref ref) : super(dio: Dio(), ref: ref);

  final List<_RecordedOcrPigmiSubmission> pigmiSubmits =
      <_RecordedOcrPigmiSubmission>[];
  final List<_RecordedOcrPigmiSubmission> depositSubmits =
      <_RecordedOcrPigmiSubmission>[];

  static const PigmiCustomerModel sampleCustomer = PigmiCustomerModel(
    pigmiCustomerAccountId: 11,
    pigmiAccountNumber: 'PIG-OCR-001',
    customerId: 21,
    customerNumber: 'CUST-021',
    name: 'Ramesh Nair',
    mobile: '9847011223',
    targetAmount: 5000.0,
    dailyExpectedAmount: 500.0,
    availableCollectableBalance: 5000.0,
  );

  static const DepositAccountSummaryModel sampleDeposit =
      DepositAccountSummaryModel(
    depositId: 77,
    depositNumber: 'DEP-OCR-077',
    status: 'ACTIVE',
    customerId: 21,
    customerName: 'Ramesh Nair',
    customerNumber: 'CUST-021',
    customerMobile: '9847011223',
    schemeId: 4,
    schemeName: 'Monthly RD',
    schemeType: 'RD',
    frequency: 'MONTHLY',
    depositAmount: 12000.0,
    installmentAmount: 1000.0,
    nextDueAmount: 1000.0,
    outstandingBalance: 10000.0,
    allowsCollection: true,
  );

  @override
  Future<PigmiCustomersPageModel> fetchCustomers({
    String? search,
    String? filter,
  }) async {
    return const PigmiCustomersPageModel(
      customers: <PigmiCustomerModel>[sampleCustomer],
      limits: PigmiLimitsModel(
        isPigmiEnabled: true,
        perTransactionLimit: 10000,
        dailyCollectionLimit: 50000,
        monthlyCollectionLimit: 200000,
        dailyTransactionLimit: 25,
      ),
    );
  }

  @override
  Future<PigmiBankQrModel> fetchBankQr({double? amount, String? note}) async {
    return const PigmiBankQrModel(
      qrEnabled: true,
      isConfigured: true,
      bankName: 'Federal Bank',
      payeeName: 'Pristine Agro',
      upiId: 'pristineagro@fbl',
      upiUri: 'upi://pay?pa=pristineagro@fbl',
    );
  }

  @override
  Future<PigmiCollectionModel> submitCollection({
    required int pigmiCustomerAccountId,
    required int customerId,
    required double amount,
    String? utrNumber,
    String? paymentMethod,
    bool allowAdvance = false,
    String? customerEmail,
    bool sendEmail = true,
    String? remarks,
    String? idempotencyKey,
    XFile? screenshot,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    String? ocrRawUtr,
    String? ocrRawDate,
    String? ocrRawTime,
    bool ocrCorrected = false,
    List<String>? ocrCorrectionFields,
    List<String>? ocrWarnings,
  }) async {
    pigmiSubmits.add(
      _RecordedOcrPigmiSubmission(
        utrNumber: utrNumber,
        transactionDate: transactionDate,
        transactionTime: transactionTime,
        ocrCaptureUsed: ocrCaptureUsed,
        ocrRawUtr: ocrRawUtr,
        ocrCorrected: ocrCorrected,
        ocrCorrectionFields: ocrCorrectionFields,
        screenshotPath: screenshot?.path,
      ),
    );
    return PigmiCollectionModel(
      id: 501,
      collectionNumber: 'PIG-COL-501',
      pigmiCustomerAccountId: pigmiCustomerAccountId,
      pigmiAccountNumber: sampleCustomer.pigmiAccountNumber,
      customerId: customerId,
      customerName: sampleCustomer.name,
      customerNumber: sampleCustomer.customerNumber,
      customerMobile: sampleCustomer.mobile,
      amount: amount,
      utrNumber: utrNumber ?? '',
      paymentMethod: paymentMethod ?? 'UPI',
      status: PigmiCollectionStatus.pending,
      transactionDate: transactionDate,
      transactionTime: transactionTime,
      ocrCaptureUsed: ocrCaptureUsed,
      ocrCorrected: ocrCorrected,
    );
  }

  @override
  Future<DepositCollectionSubmissionModel> submitDepositCollection({
    required int depositId,
    required double amount,
    required String paymentMethod,
    String? utrNumber,
    String collectionMode = 'CURRENT',
    int installmentCount = 1,
    String? remarks,
    String? idempotencyKey,
    XFile? screenshot,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    String? ocrRawUtr,
    String? ocrRawDate,
    String? ocrRawTime,
    bool ocrCorrected = false,
    List<String>? ocrCorrectionFields,
    List<String>? ocrWarnings,
  }) async {
    depositSubmits.add(
      _RecordedOcrPigmiSubmission(
        utrNumber: utrNumber,
        transactionDate: transactionDate,
        transactionTime: transactionTime,
        ocrCaptureUsed: ocrCaptureUsed,
        ocrRawUtr: ocrRawUtr,
        ocrCorrected: ocrCorrected,
        ocrCorrectionFields: ocrCorrectionFields,
        screenshotPath: screenshot?.path,
      ),
    );
    return DepositCollectionSubmissionModel(
      id: 801,
      collectionNumber: 'DEP-COL-801',
      depositId: depositId,
      depositNumber: sampleDeposit.depositNumber,
      schemeName: sampleDeposit.schemeName,
      customerName: sampleDeposit.customerName,
      amount: amount,
      paymentMethod: paymentMethod,
      utrNumber: utrNumber ?? '',
      status: PigmiCollectionStatus.pending,
      transactionDate: transactionDate,
      transactionTime: transactionTime,
      ocrCaptureUsed: ocrCaptureUsed,
      ocrCorrected: ocrCorrected,
    );
  }
}

Future<File> _createSolidPng(Directory dir, String name) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 64, 64),
    Paint()..color = const Color(0xFFCCCCCC),
  );
  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(64, 64);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  final File file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsBytes(data!.buffer.asUint8List());
  return file;
}

void main() {
  group('UpiOcrParser across UPI apps and date/time formats', () {
    test('extracts Google Pay transaction date, 12h time & spaced 12-digit UTR', () {
      const String gpayText = '''
        09:14
        Completed
        ₹500.00
        Paid to Pristine Agro Society
        12 Dec 2026, 2:45 PM
        UPI transaction ID
        4123 4567 8901
        To: pristineagro@fbl
        Google transaction ID
        CICAgKCxyz987654
      ''';

      final UpiOcrParseResult res = UpiOcrParser.parse(gpayText);
      expect(res.utrNumber, '412345678901');
      expect(res.formattedApiDate, '2026-12-12');
      expect(res.formattedApiTime, '14:45:00');
      expect(res.isComplete, isTrue);
    });

    test('extracts PhonePe receipt & ignores status bar clock and +91 phone', () {
      const String phonePeText = '''
        09:41
        Transaction Successful
        11:22 am on 14 Nov 2026
        Paid to Pristine Agro
        +91 9876543210
        Transaction ID: T261114112200123456
        UTR: 608712349876
      ''';

      final UpiOcrParseResult res = UpiOcrParser.parse(phonePeText);
      expect(res.utrNumber, '608712349876');
      expect(res.formattedApiDate, '2026-11-14');
      expect(res.formattedApiTime, '11:22:00');
      expect(res.isComplete, isTrue);
    });

    test('extracts Paytm numeric date, 24-hour time with seconds, and UPI Ref No', () {
      const String paytmText = '''
        Paid Successfully
        ₹1,000
        15/11/2026, 19:08:33
        UPI Ref No: 501928374650
      ''';

      final UpiOcrParseResult res = UpiOcrParser.parse(paytmText);
      expect(res.utrNumber, '501928374650');
      expect(res.formattedApiDate, '2026-11-15');
      expect(res.formattedApiTime, '19:08:33');
    });

    test('extracts BHIM ISO yyyy-MM-dd date, 24h time, and RRN', () {
      const String bhimText = '''
        BHIM Transaction Approved
        Date: 2026-11-18 09:05
        RRN 771234567890
      ''';

      final UpiOcrParseResult res = UpiOcrParser.parse(bhimText);
      expect(res.utrNumber, '771234567890');
      expect(res.formattedApiDate, '2026-11-18');
      expect(res.formattedApiTime, '09:05:00');
    });

    test('extracts MMM dd, yyyy format and Bank Reference ID', () {
      const String amazonText = '''
        Payment successful
        Nov 20, 2026 at 08:15 AM
        Bank Reference ID: 889900112233
      ''';

      final UpiOcrParseResult res = UpiOcrParser.parse(amazonText);
      expect(res.utrNumber, '889900112233');
      expect(res.formattedApiDate, '2026-11-20');
      expect(res.formattedApiTime, '08:15:00');
    });

    test('adds helpful warnings when UTR or date/time is missing', () {
      const String partialText = '''
        Payment Successful
        12 Dec 2026
      ''';

      final UpiOcrParseResult res = UpiOcrParser.parse(partialText);
      expect(res.hasUtr, isFalse);
      expect(res.hasDate, isTrue);
      expect(res.hasTime, isFalse);
      expect(res.warnings.length, greaterThanOrEqualTo(2));
    });

    test('isFutureInIst rejects tomorrow IST and accepts yesterday IST', () {
      final DateTime nowIst = UpiOcrParseResult.nowIst();
      final DateTime tomorrow = nowIst.add(const Duration(days: 1));
      final DateTime yesterday = nowIst.subtract(const Duration(days: 1));

      expect(
        UpiOcrParseResult.isFutureInIst(
          DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
        ),
        isTrue,
      );
      expect(
        UpiOcrParseResult.isFutureInIst(
          DateTime(yesterday.year, yesterday.month, yesterday.day),
          const TimeOfDay(hour: 10, minute: 30),
        ),
        isFalse,
      );
    });
  });

  group('UpiOcrService scanImage blur & failure handling', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('upi_ocr_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('flags uniform/blurry photo and still parses text from OcrTextEngine', () async {
      final File img = await _createSolidPng(tempDir, 'blurry.png');
      final UpiOcrService service = UpiOcrService(
        engine: _FakeOcrEngine(
          '12 Dec 2026, 10:15 AM\nUTR: 405192837465',
        ),
      );

      final UpiOcrScanResult result = await service.scanImage(XFile(img.path));
      expect(result.isBlurry, isTrue);
      expect(result.ocrFailed, isFalse);
      expect(result.parsed.utrNumber, '405192837465');
      expect(result.parsed.warnings, isNotEmpty);
    });

    test('handles ML Kit failure gracefully with manual-entry warning', () async {
      final File img = await _createSolidPng(tempDir, 'broken_ocr.png');
      final UpiOcrService service = UpiOcrService(
        engine: _FakeOcrEngine('', shouldThrow: true),
      );

      final UpiOcrScanResult result = await service.scanImage(XFile(img.path));
      expect(result.ocrFailed, isTrue);
      expect(result.errorMessage, isNotNull);
      expect(result.parsed.warnings, isNotEmpty);
    });
  });

  group('UPI OCR form integration widget tests', () {
    testWidgets(
      'PigmiCollectScreen populates OCR fields, tracks manual UTR edit, and validates UTR',
      (WidgetTester tester) async {
        late _FakeOcrPigmiRepository repo;
        final DateTime pastIst = UpiOcrParseResult.nowIst().subtract(
          const Duration(minutes: 20),
        );
        final DateTime safeDate =
            DateTime(pastIst.year, pastIst.month, pastIst.day);
        final TimeOfDay safeTime =
            TimeOfDay(hour: pastIst.hour, minute: pastIst.minute);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _FakeOcrPigmiRepository(ref);
                return repo;
              }),
            ],
            child: MaterialApp(
              home: PigmiCollectScreen(
                initialAccountId:
                    _FakeOcrPigmiRepository.sampleCustomer.pigmiCustomerAccountId,
                onScanPayment: () async => UpiPaymentCaptureOutput(
                  imageFile: XFile('/tmp/gpay_proof.jpg'),
                  utrNumber: '412345678901',
                  transactionDate: safeDate,
                  transactionTime: safeTime,
                  ocrCaptureUsed: true,
                  ocrRawUtr: '412345678901',
                  ocrRawDate: UpiOcrParseResult.formatApiDate(safeDate),
                  ocrRawTime: UpiOcrParseResult.formatApiTime(safeTime),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Bank QR stays collapsed until "Show UPI QR to scan" is tapped,
        // and tapping it with empty UTR must show the QR without UTR error.
        expect(find.text('Federal Bank'), findsNothing);
        final Finder showQrBtn = find.text('Show UPI QR to scan');
        await tester.dragUntilVisible(
          showQrBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.tap(showQrBtn);
        await tester.pumpAndSettle();
        expect(find.text('Federal Bank'), findsOneWidget);
        expect(
          find.text('UTR must be exactly 12 digits (0-9) or leave blank'),
          findsNothing,
        );

        // Tap Scan Payment button
        final Finder scanBtn = find.byKey(const Key('scan_payment_button'));
        await tester.dragUntilVisible(
          scanBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.tap(scanBtn);
        await tester.pumpAndSettle();

        // Verify OCR badge & UTR populated
        expect(find.text('Payment Evidence Attached'), findsOneWidget);
        expect(find.text('OCR'), findsOneWidget);

        // Manually edit UTR -> should show inline validation error while typing
        final Finder utrField = find.byKey(const Key('upi_utr_field'));
        await tester.enterText(utrField, '41234567890'); // 11 digits (invalid)
        await tester.pumpAndSettle();
        expect(
          find.text('UTR must be exactly 12 digits (0-9) or leave blank'),
          findsOneWidget,
        );

        final Finder submitBtn = find.text('Record UPI from Ramesh Nair');
        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(tester.element(submitBtn)).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        // Invalid 11-digit UTR must fail validation and block API submission
        expect(repo.pigmiSubmits, isEmpty);

        // Scroll down to utrField from top, correct to valid 12-digit UTR & submit
        await tester.dragUntilVisible(
          utrField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(utrField, '412345678909');
        await tester.pumpAndSettle();
        expect(find.text('OCR Edited'), findsOneWidget);

        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(tester.element(submitBtn)).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.pigmiSubmits.length, 1);
        expect(repo.pigmiSubmits.first.utrNumber, '412345678909');
        expect(repo.pigmiSubmits.first.ocrCaptureUsed, isTrue);
        expect(repo.pigmiSubmits.first.ocrRawUtr, '412345678901');
        expect(repo.pigmiSubmits.first.ocrCorrected, isTrue);
        expect(
          repo.pigmiSubmits.first.ocrCorrectionFields,
          contains('utr_number'),
        );
        expect(repo.pigmiSubmits.first.screenshotPath, '/tmp/gpay_proof.jpg');
      },
    );

    testWidgets(
      'PigmiCollectScreen allows submitting UPI collection without OCR scan or UTR (both optional)',
      (WidgetTester tester) async {
        late _FakeOcrPigmiRepository repo;

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _FakeOcrPigmiRepository(ref);
                return repo;
              }),
            ],
            child: MaterialApp(
              home: PigmiCollectScreen(
                initialAccountId:
                    _FakeOcrPigmiRepository.sampleCustomer.pigmiCustomerAccountId,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder submitBtn = find.text('Record UPI from Ramesh Nair');
        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(tester.element(submitBtn)).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.pigmiSubmits.length, 1);
        expect(repo.pigmiSubmits.first.utrNumber, isNull);
        expect(repo.pigmiSubmits.first.ocrCaptureUsed, isFalse);
      },
    );

    testWidgets(
      'DepositAmountCollectionScreen blocks future IST timestamp and submits clean OCR scan',
      (WidgetTester tester) async {
        late _FakeOcrPigmiRepository repo;
        final DateTime nowIst = UpiOcrParseResult.nowIst();
        final DateTime tomorrowIst = nowIst.add(const Duration(days: 1));
        final DateTime yesterdayIst = nowIst.subtract(const Duration(days: 1));

        bool returnFuture = true;

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _FakeOcrPigmiRepository(ref);
                return repo;
              }),
              allAuthorizedDepositsProvider.overrideWith(
                (Ref ref) async => <DepositAccountSummaryModel>[
                  _FakeOcrPigmiRepository.sampleDeposit,
                ],
              ),
              depositDetailProvider(
                _FakeOcrPigmiRepository.sampleDeposit.depositId,
              ).overrideWith(
                (Ref ref) async => const DepositDetailModel(
                  summary: _FakeOcrPigmiRepository.sampleDeposit,
                ),
              ),
            ],
            child: MaterialApp(
              home: DepositAmountCollectionScreen(
                initialDepositId:
                    _FakeOcrPigmiRepository.sampleDeposit.depositId,
                initialAccount: _FakeOcrPigmiRepository.sampleDeposit,
                onScanPayment: () async {
                  final DateTime chosenDate = returnFuture
                      ? DateTime(
                          tomorrowIst.year,
                          tomorrowIst.month,
                          tomorrowIst.day,
                        )
                      : DateTime(
                          yesterdayIst.year,
                          yesterdayIst.month,
                          yesterdayIst.day,
                        );
                  return UpiPaymentCaptureOutput(
                    imageFile: XFile('/tmp/phonepe_proof.jpg'),
                    utrNumber: '608712349876',
                    transactionDate: chosenDate,
                    transactionTime: const TimeOfDay(hour: 11, minute: 20),
                    ocrCaptureUsed: true,
                    ocrRawUtr: '608712349876',
                    ocrRawDate: UpiOcrParseResult.formatApiDate(chosenDate),
                    ocrRawTime: '11:20:00',
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // First scan returns tomorrow (future IST) -> submit must be blocked
        final Finder scanBtn = find.byKey(const Key('scan_payment_button'));
        await tester.dragUntilVisible(
          scanBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.tap(scanBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Transaction date and time cannot be in the future (IST).'),
          findsOneWidget,
        );

        final Finder submitBtn = find.text('Submit Deposit Collection');
        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(tester.element(submitBtn)).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.depositSubmits, isEmpty);

        // Second scan returns valid past IST -> submit succeeds cleanly
        returnFuture = false;
        await tester.dragUntilVisible(
          scanBtn,
          find.byType(ListView).first,
          const Offset(0, 300),
        );
        await tester.pumpAndSettle();
        await tester.tap(scanBtn);
        await tester.pumpAndSettle();

        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(tester.element(submitBtn)).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.depositSubmits.length, 1);
        expect(repo.depositSubmits.first.utrNumber, '608712349876');
        expect(repo.depositSubmits.first.ocrCaptureUsed, isTrue);
        expect(repo.depositSubmits.first.ocrCorrected, isFalse);
      },
    );
  });
}
