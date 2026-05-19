enum PaymentMethod { gcash, creditCard, debitCard }

enum TransactionStatus { successful, failed, pending }

class Transaction {
  final String id;
  final String referenceNumber;
  final String billId;
  final String billPeriod;
  final double amount;
  final PaymentMethod paymentMethod;
  final TransactionStatus status;
  final DateTime dateTime;
  final String? cardLastFour;
  final String? gcashNumber;

  const Transaction({
    required this.id,
    required this.referenceNumber,
    required this.billId,
    required this.billPeriod,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.dateTime,
    this.cardLastFour,
    this.gcashNumber,
  });

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case PaymentMethod.gcash:
        return 'GCash';
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.debitCard:
        return 'Debit Card';
    }
  }

  String get statusLabel {
    switch (status) {
      case TransactionStatus.successful:
        return 'Successful';
      case TransactionStatus.failed:
        return 'Failed';
      case TransactionStatus.pending:
        return 'Pending';
    }
  }
}

// ─── Mock transactions ────────────────────────────────────────────────────────

class MockTransactions {
  static final List<Transaction> history = [
    Transaction(
      id: 'TXN-001',
      referenceNumber: 'REF-20260415-784521',
      billId: 'BILL-2026-04',
      billPeriod: 'Mar 16 – Apr 15, 2026',
      amount: 3210.75,
      paymentMethod: PaymentMethod.gcash,
      status: TransactionStatus.successful,
      dateTime: DateTime(2026, 4, 20, 10, 32, 15),
      gcashNumber: '09171234567',
    ),
    Transaction(
      id: 'TXN-002',
      referenceNumber: 'REF-20260315-234891',
      billId: 'BILL-2026-03',
      billPeriod: 'Feb 16 – Mar 15, 2026',
      amount: 2987.25,
      paymentMethod: PaymentMethod.creditCard,
      status: TransactionStatus.successful,
      dateTime: DateTime(2026, 3, 18, 14, 05, 42),
      cardLastFour: '4521',
    ),
    Transaction(
      id: 'TXN-003',
      referenceNumber: 'REF-20260215-991023',
      billId: 'BILL-2026-02',
      billPeriod: 'Jan 16 – Feb 15, 2026',
      amount: 3542.00,
      paymentMethod: PaymentMethod.gcash,
      status: TransactionStatus.successful,
      dateTime: DateTime(2026, 2, 22, 9, 15, 00),
      gcashNumber: '09171234567',
    ),
    Transaction(
      id: 'TXN-004',
      referenceNumber: 'REF-20260120-554432',
      billId: 'BILL-2026-01',
      billPeriod: 'Dec 16 – Jan 15, 2026',
      amount: 4125.50,
      paymentMethod: PaymentMethod.debitCard,
      status: TransactionStatus.successful,
      dateTime: DateTime(2026, 1, 25, 16, 48, 22),
      cardLastFour: '8823',
    ),
    Transaction(
      id: 'TXN-005',
      referenceNumber: 'REF-20251221-112233',
      billId: 'BILL-2025-12',
      billPeriod: 'Nov 16 – Dec 15, 2025',
      amount: 3680.00,
      paymentMethod: PaymentMethod.gcash,
      status: TransactionStatus.successful,
      dateTime: DateTime(2025, 12, 24, 11, 20, 55),
      gcashNumber: '09171234567',
    ),
  ];
}
