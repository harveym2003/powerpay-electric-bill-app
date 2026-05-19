import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import 'gcash_payment_screen.dart';
import 'card_payment_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final bill = MockData.currentBill;
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);

    final methods = [
      _PaymentMethodData(
        icon: Icons.account_balance_wallet,
        label: 'GCash',
        description: 'Pay via GCash e-wallet',
        color: const Color(0xFF007AFF),
        bgColor: const Color(0xFFE8F4FF),
      ),
      _PaymentMethodData(
        icon: Icons.credit_card,
        label: 'Credit Card',
        description: 'Visa, Mastercard, AMEX',
        color: AppTheme.primaryBlue,
        bgColor: const Color(0xFFEFF6FF),
      ),
      _PaymentMethodData(
        icon: Icons.credit_card_outlined,
        label: 'Debit Card',
        description: 'Visa Debit, Mastercard Debit',
        color: const Color(0xFF059669),
        bgColor: const Color(0xFFECFDF5),
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Select Payment Method'),
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Amount banner
          Container(
            width: double.infinity,
            decoration: AppTheme.primaryGradient,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              children: [
                Text(
                  'Amount to Pay',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withOpacity(0.8)),
                ),
                const SizedBox(height: 4),
                Text(
                  currency.format(bill.amount),
                  style: GoogleFonts.poppins(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bill.period,
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          ),

          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose how to pay',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your payment is secured and encrypted.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: ListView.separated(
                        itemCount: methods.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final m = methods[i];
                          final selected = _selectedIndex == i;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIndex = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: selected ? m.bgColor : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected ? m.color : AppTheme.divider,
                                  width: selected ? 1.5 : 1,
                                ),
                                boxShadow: selected ? AppTheme.cardShadow : [],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: m.color.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(m.icon, color: m.color, size: 26),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.label,
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          m.description,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: selected
                                        ? Icon(Icons.check_circle, color: m.color, key: const ValueKey('checked'))
                                        : Icon(Icons.radio_button_unchecked, color: AppTheme.textLight, key: const ValueKey('unchecked')),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Security badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_outline, size: 14, color: AppTheme.paidGreen),
                        const SizedBox(width: 6),
                        Text(
                          '256-bit SSL Encrypted · Secure Payment',
                          style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _selectedIndex < 0
                            ? null
                            : () {
                                if (_selectedIndex == 0) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const GCashPaymentScreen()),
                                  );
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CardPaymentScreen(
                                        isCredit: _selectedIndex == 1,
                                      ),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentAmber,
                          disabledBackgroundColor: AppTheme.divider,
                          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        child: Text(
                          _selectedIndex < 0
                              ? 'Select a Payment Method'
                              : 'Continue with ${methods[_selectedIndex].label}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodData {
  final IconData icon;
  final String label;
  final String description;
  final Color color;
  final Color bgColor;

  const _PaymentMethodData({
    required this.icon,
    required this.label,
    required this.description,
    required this.color,
    required this.bgColor,
  });
}
