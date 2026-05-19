class BillCharges {
  final double generationCharge;
  final double transmissionCharge;
  final double distributionCharge;
  final double vat;
  final double previousBalance;
  final double total;

  const BillCharges({
    required this.generationCharge,
    required this.transmissionCharge,
    required this.distributionCharge,
    required this.vat,
    required this.previousBalance,
    required this.total,
  });

  double get subtotal =>
      generationCharge + transmissionCharge + distributionCharge + previousBalance;
}

enum BillStatus { paid, unpaid, dueSoon }

class Bill {
  final String id;
  final String period;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime dueDate;
  final double amount;
  final BillStatus status;
  final int kwhConsumed;
  final double ratePerKwh;
  final BillCharges? charges;

  const Bill({
    required this.id,
    required this.period,
    required this.periodStart,
    required this.periodEnd,
    required this.dueDate,
    required this.amount,
    required this.status,
    required this.kwhConsumed,
    required this.ratePerKwh,
    this.charges,
  });
}

class MonthlyUsage {
  final String month;
  final int kwh;
  final double amount;

  const MonthlyUsage({
    required this.month,
    required this.kwh,
    required this.amount,
  });
}

class AccountInfo {
  final String accountNumber;
  final String accountName;
  final String address;
  final String email;
  final String phone;
  final String meterNumber;
  final String serviceType;

  const AccountInfo({
    required this.accountNumber,
    required this.accountName,
    required this.address,
    required this.email,
    required this.phone,
    required this.meterNumber,
    required this.serviceType,
  });
}

// ─── Mock data ───────────────────────────────────────────────────────────────

class MockData {
  static const AccountInfo account = AccountInfo(
    accountNumber: 'ACC-2024-001234',
    accountName: 'Juan dela Cruz',
    address: '123 Mabini St., Quezon City',
    email: 'juan.delacruz@email.com',
    phone: '0917-123-4567',
    meterNumber: 'MTR-00456789',
    serviceType: 'Residential',
  );

  static final Bill currentBill = Bill(
    id: 'BILL-2026-05',
    period: 'April 16 – May 15, 2026',
    periodStart: DateTime(2026, 4, 16),
    periodEnd: DateTime(2026, 5, 15),
    dueDate: DateTime(2026, 5, 31),
    amount: 3847.50,
    status: BillStatus.unpaid,
    kwhConsumed: 285,
    ratePerKwh: 11.50,
    charges: const BillCharges(
      generationCharge: 1924.50,
      transmissionCharge: 428.25,
      distributionCharge: 713.40,
      vat: 481.35,
      previousBalance: 0.00,
      total: 3847.50,
    ),
  );

  static final List<Bill> billHistory = [
    Bill(
      id: 'BILL-2026-05',
      period: 'Apr 16 – May 15, 2026',
      periodStart: DateTime(2026, 4, 16),
      periodEnd: DateTime(2026, 5, 15),
      dueDate: DateTime(2026, 5, 31),
      amount: 3847.50,
      status: BillStatus.unpaid,
      kwhConsumed: 285,
      ratePerKwh: 11.50,
    ),
    Bill(
      id: 'BILL-2026-04',
      period: 'Mar 16 – Apr 15, 2026',
      periodStart: DateTime(2026, 3, 16),
      periodEnd: DateTime(2026, 4, 15),
      dueDate: DateTime(2026, 4, 30),
      amount: 3210.75,
      status: BillStatus.paid,
      kwhConsumed: 261,
      ratePerKwh: 11.50,
    ),
    Bill(
      id: 'BILL-2026-03',
      period: 'Feb 16 – Mar 15, 2026',
      periodStart: DateTime(2026, 2, 16),
      periodEnd: DateTime(2026, 3, 15),
      dueDate: DateTime(2026, 3, 31),
      amount: 2987.25,
      status: BillStatus.paid,
      kwhConsumed: 243,
      ratePerKwh: 11.50,
    ),
    Bill(
      id: 'BILL-2026-02',
      period: 'Jan 16 – Feb 15, 2026',
      periodStart: DateTime(2026, 1, 16),
      periodEnd: DateTime(2026, 2, 15),
      dueDate: DateTime(2026, 2, 28),
      amount: 3542.00,
      status: BillStatus.paid,
      kwhConsumed: 298,
      ratePerKwh: 11.50,
    ),
    Bill(
      id: 'BILL-2026-01',
      period: 'Dec 16 – Jan 15, 2026',
      periodStart: DateTime(2025, 12, 16),
      periodEnd: DateTime(2026, 1, 15),
      dueDate: DateTime(2026, 1, 31),
      amount: 4125.50,
      status: BillStatus.paid,
      kwhConsumed: 352,
      ratePerKwh: 11.50,
    ),
    Bill(
      id: 'BILL-2025-12',
      period: 'Nov 16 – Dec 15, 2025',
      periodStart: DateTime(2025, 11, 16),
      periodEnd: DateTime(2025, 12, 15),
      dueDate: DateTime(2025, 12, 31),
      amount: 3680.00,
      status: BillStatus.paid,
      kwhConsumed: 312,
      ratePerKwh: 11.50,
    ),
  ];

  static final List<MonthlyUsage> monthlyUsage = [
    const MonthlyUsage(month: 'Dec', kwh: 312, amount: 3680.00),
    const MonthlyUsage(month: 'Jan', kwh: 352, amount: 4125.50),
    const MonthlyUsage(month: 'Feb', kwh: 298, amount: 3542.00),
    const MonthlyUsage(month: 'Mar', kwh: 243, amount: 2987.25),
    const MonthlyUsage(month: 'Apr', kwh: 261, amount: 3210.75),
    const MonthlyUsage(month: 'May', kwh: 285, amount: 3847.50),
  ];
}
