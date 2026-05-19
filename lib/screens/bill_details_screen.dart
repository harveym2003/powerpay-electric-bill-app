import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import '../widgets/bill_summary_card.dart';
import 'payment_screen.dart';

class BillDetailsScreen extends StatelessWidget {
  const BillDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bill = MockData.currentBill;
    final charges = bill.charges!;
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    final dateFmt = DateFormat('MMMM dd, yyyy');

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Bill Details'),
            backgroundColor: AppTheme.primaryBlue,
            pinned: true,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: () {},
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Summary card
                BillSummaryCard(
                  bill: bill,
                  onPayNow: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PaymentScreen()),
                  ),
                ),
                const SizedBox(height: 20),

                // Billing period info
                _InfoCard(
                  title: 'Billing Information',
                  children: [
                    _InfoRow(label: 'Billing Period', value: bill.period),
                    _InfoRow(label: 'Period Start', value: dateFmt.format(bill.periodStart)),
                    _InfoRow(label: 'Period End', value: dateFmt.format(bill.periodEnd)),
                    _InfoRow(label: 'Due Date', value: dateFmt.format(bill.dueDate)),
                    _InfoRow(label: 'kWh Consumed', value: '${bill.kwhConsumed} kWh'),
                    _InfoRow(label: 'Rate per kWh', value: currency.format(bill.ratePerKwh), isLast: true),
                  ],
                ),
                const SizedBox(height: 16),

                // Charge breakdown
                _InfoCard(
                  title: 'Charge Breakdown',
                  children: [
                    _ChargeRow(label: 'Generation Charge', amount: charges.generationCharge, currency: currency),
                    _ChargeRow(label: 'Transmission Charge', amount: charges.transmissionCharge, currency: currency),
                    _ChargeRow(label: 'Distribution Charge', amount: charges.distributionCharge, currency: currency),
                    _ChargeRow(label: 'Previous Balance', amount: charges.previousBalance, currency: currency),
                    _DividerRow(),
                    _ChargeRow(label: 'Subtotal', amount: charges.subtotal, currency: currency, isBold: true),
                    _ChargeRow(label: 'VAT (12%)', amount: charges.vat, currency: currency),
                    _DividerRow(thick: true),
                    _ChargeRow(
                      label: 'Total Amount Due',
                      amount: charges.total,
                      currency: currency,
                      isBold: true,
                      isTotal: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Rate breakdown table
                _InfoCard(
                  title: 'Rate Breakdown',
                  children: [
                    _InfoRow(label: 'Generation Rate', value: '₱6.75/kWh'),
                    _InfoRow(label: 'Transmission Rate', value: '₱1.50/kWh'),
                    _InfoRow(label: 'Distribution Rate', value: '₱2.50/kWh'),
                    _InfoRow(label: 'VAT Rate', value: '12%', isLast: true),
                  ],
                ),
                const SizedBox(height: 28),

                // Pay button
                if (bill.status != BillStatus.paid)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PaymentScreen()),
                      ),
                      icon: const Icon(Icons.payment_outlined),
                      label: Text('Pay ${currency.format(bill.amount)}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentAmber,
                        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({required this.label, required this.value, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1),
      ],
    );
  }
}

class _ChargeRow extends StatelessWidget {
  final String label;
  final double amount;
  final NumberFormat currency;
  final bool isBold;
  final bool isTotal;

  const _ChargeRow({
    required this.label,
    required this.amount,
    required this.currency,
    this.isBold = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: isTotal ? 14 : 13,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                color: isTotal ? AppTheme.textPrimary : AppTheme.textSecondary,
              ),
            ),
          ),
          Text(
            currency.format(amount),
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isTotal ? AppTheme.accentAmber : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DividerRow extends StatelessWidget {
  final bool thick;
  const _DividerRow({this.thick = false});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: thick ? 20 : 12,
      thickness: thick ? 1.5 : 1,
      color: thick ? AppTheme.divider : AppTheme.divider.withOpacity(0.6),
    );
  }
}
