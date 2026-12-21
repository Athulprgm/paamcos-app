import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';

void main() {
  test('AgentUser parses pigmiEnabled and isPigmiOnly flags cleanly', () {
    final AgentUser user = AgentUser.fromJson(<String, dynamic>{
      'id': 42,
      'agent_id': 'PAG122610',
      'member_code': 'PAG122610',
      'name': 'Pigmi Collector',
      'email': 'pigmi@example.com',
      'phone': '9999999999',
      'status': 'active',
      'pigmi_enabled': true,
      'is_pigmi_only': true,
      'joining_date': '2026-12-11T00:00:00Z',
      'rank': <String, dynamic>{
        'id': 1,
        'name': 'Advisor',
        'code': 'ADV',
        'level': 1,
      },
    });

    expect(user.pigmiEnabled, isTrue);
    expect(user.isPigmiOnly, isTrue);
    expect(user.isActive, isTrue);
  });

  test('PigmiDashboardModel and PigmiBankQrModel parse API payloads', () {
    final PigmiDashboardModel dash = PigmiDashboardModel.fromJson(<String, dynamic>{
      'pigmi_enabled': true,
      'is_pigmi_only': false,
      'kpis': <String, dynamic>{
        'today_verified_amount': 2500.5,
        'monthly_verified_amount': 15000,
        'pending_count': 2,
        'pending_amount': 1200,
        'verified_count': 4,
        'verified_amount': 2500.5,
        'assigned_customers_count': 3,
        'total_customer_outstanding': 45000,
      },
      'limits': <String, dynamic>{
        'is_pigmi_enabled': true,
        'per_transaction_limit': 5000,
        'daily_collection_limit': 50000,
        'monthly_collection_limit': 1000000,
        'daily_transaction_limit': 50,
        'remaining_daily_amount': 47499.5,
        'remaining_monthly_amount': 985000,
        'remaining_daily_transactions': 48,
      },
      'bank_qr': <String, dynamic>{
        'qr_enabled': true,
        'bank_name': 'MultiCred Co-op Bank',
        'upi_id': 'multicred@sbi',
        'qr_matrix': <List<int>>[
          <int>[1, 0, 1],
          <int>[0, 1, 0],
          <int>[1, 0, 1],
        ],
      },
      'recent_collections': <dynamic>[],
    });

    expect(dash.todayVerifiedAmount, 2500.5);
    expect(dash.limits.remainingDailyTransactions, 48);
    expect(dash.bankQr.upiId, 'multicred@sbi');
    expect(dash.bankQr.qrMatrix?.length, 3);
  });

  group('Pigmi Customer & Collection Workflow Mock DB Tests', () {
    final db = MockAgentDatabase.instance;

    test('Add new customer generates Pigmi account & customer ID', () {
      final customer = db.createPigmiCustomer(
        name: 'Ramesh Kulkarni',
        mobile: '9845012345',
        dailyExpectedAmount: 200.0,
        targetAmount: 30000.0,
        email: 'ramesh@example.com',
      );

      expect(customer.name, 'Ramesh Kulkarni');
      expect(customer.pigmiAccountNumber, startsWith('PIG-2026-'));
      expect(customer.customerNumber, startsWith('CUST-2026-'));
      expect(customer.dailyExpectedAmount, 200.0);
      expect(customer.targetAmount, 30000.0);
    });

    test('Update existing customer details', () {
      final customers = db.pigmiCustomers();
      final target = customers.customers.first;

      final updated = db.updatePigmiCustomer(
        target.pigmiCustomerAccountId,
        name: '${target.name} Updated',
        mobile: target.mobile,
        dailyExpectedAmount: 350.0,
      );

      expect(updated.name, contains('Updated'));
      expect(updated.dailyExpectedAmount, 350.0);
    });

    test('Submit Cash and UPI collections updates customer & collection ledger', () {
      final customers = db.pigmiCustomers();
      final customer = customers.customers.first;

      final collection = db.submitPigmiCollection(
        pigmiCustomerAccountId: customer.pigmiCustomerAccountId,
        customerId: customer.customerId,
        amount: 500.0,
        utrNumber: 'UPI/987654321012',
        paymentMethod: 'UPI',
        remarks: 'Daily collection via UPI',
      );

      expect(collection.amount, 500.0);
      expect(collection.status, PigmiCollectionStatus.pending);
      expect(collection.utrNumber, 'UPI/987654321012');

      final updatedCustomers = db.pigmiCustomers();
      final updatedCust = updatedCustomers.customers.firstWhere(
        (c) => c.pigmiCustomerAccountId == customer.pigmiCustomerAccountId,
      );
      expect(updatedCust.collectedToday, isTrue);
    });

    test('Digital receipt generation returns complete receipt model', () {
      final receipt = db.pigmiReceipt(1);
      expect(receipt.receiptNumber, isNotEmpty);
      expect(receipt.collectionNumber, isNotEmpty);
      expect(receipt.customerName, isNotEmpty);
      expect(receipt.amount, greaterThan(0));
    });

    test('Unified Deposit Scheme models and granular permissions parse cleanly', () {
      final limits = PigmiLimitsModel.fromJson({
        'is_pigmi_enabled': true,
        'allow_cash': false,
        'allow_upi': true,
        'allow_new_customer_registration': false,
        'pigmi_daily_enabled': true,
        'allow_all_schemes': false,
      });
      expect(limits.allowCash, isFalse);
      expect(limits.allowUpi, isTrue);
      expect(limits.allowNewCustomerRegistration, isFalse);
      expect(limits.allowAllSchemes, isFalse);

      final scheme = AuthorizedSchemeModel.fromJson({
        'id': 10,
        'name': 'Monthly RD',
        'code': 'MRD01',
        'scheme_type': 'RD',
        'collection_frequency': 'MONTHLY',
        'interest_rate': 8.5,
      });
      expect(scheme.id, 10);
      expect(scheme.name, 'Monthly RD');

      final deposit = DepositAccountSummaryModel.fromJson({
        'deposit_id': 42,
        'deposit_number': 'DEP-10042',
        'status': 'ACTIVE',
        'customer': {'id': 7, 'name': 'Ramesh', 'customer_number': 'CUST007', 'mobile': '9876543210'},
        'scheme': {'id': 10, 'name': 'Monthly RD', 'scheme_type': 'RD'},
        'frequency': 'MONTHLY',
        'deposit_amount': 1000,
        'installment_amount': 1000,
        'paid_installments_count': 3,
        'pending_installments_count': 9,
        'overdue_amount': 1000,
        'outstanding_balance': 9000,
        'allows_collection': true,
      });
      expect(deposit.depositId, 42);
      expect(deposit.overdueAmount, 1000.0);
      expect(deposit.allowsCollection, isTrue);

      final ack = PigmiReceiptModel.fromJson({
        'receipt_number': 'COL-001-ACK',
        'collection_number': 'COL-001',
        'customer_name': 'Ramesh',
        'amount': 500,
        'utr_number': 'UTR123456',
        'status': 'PENDING',
        'receipt_type': 'PENDING_ACKNOWLEDGMENT',
        'is_pending_acknowledgment': true,
      });
      expect(ack.isPendingAcknowledgment, isTrue);
      expect(ack.receiptType, 'PENDING_ACKNOWLEDGMENT');

      final detail = DepositDetailModel.fromJson({
        'data': {
          'deposit_id': 42,
          'deposit_number': 'DEP-042',
          'status': 'ACTIVE',
          'customer': {
            'id': 7,
            'name': 'Ramesh',
            'customer_number': 'CUST007',
            'mobile': '9876543210',
            'email': 'ramesh@example.com',
          },
          'scheme': {
            'id': 10,
            'name': 'Monthly RD',
            'code': 'MRD-10',
            'scheme_type': 'RD',
            'calculation_type': 'COMPOUND',
          },
          'frequency': 'MONTHLY',
          'deposit_amount': 1000,
          'installment_amount': 1000,
          'tenure': 12,
          'tenure_unit': 'MONTHS',
          'interest_rate': 8.5,
          'start_date': '2026-01-01',
          'submissions': [
            {
              'id': 1,
              'collection_number': 'DC-001',
              'deposit_id': 42,
              'deposit_number': 'DEP-042',
              'scheme_name': 'Monthly RD',
              'customer_name': 'Ramesh',
              'amount': 1000,
              'status': 'PENDING',
            },
          ],
          'payment_history': [
            {
              'id': 5,
              'payment_number': 'PAY-005',
              'amount': 1000,
              'payment_date': '2026-02-01',
              'payment_method': 'CASH',
              'reference_number': '',
            },
          ],
        },
        'limits': {'allow_cash': true, 'allow_upi': true},
      });
      expect(detail.summary.depositId, 42);
      expect(detail.customerEmail, 'ramesh@example.com');
      expect(detail.schemeCode, 'MRD-10');
      expect(detail.tenure, 12);
      expect(detail.interestRate, 8.5);
      expect(detail.submissions.length, 1);
      expect(detail.paymentHistory.length, 1);
      expect(detail.limits?.allowCash, isTrue);
    });
  });
}
