import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final String paymentMethod;
  final String paymentDetail;

  const PaymentSuccessScreen({
    super.key,
    required this.paymentMethod,
    required this.paymentDetail,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkController;
  late AnimationController _contentController;
  late Animation<double> _checkScale;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  late final String _referenceNumber;

  @override
  void initState() {
    super.initState();

    final random = Random();
    _referenceNumber =
        'REF-${DateFormat('yyyyMMdd').format(DateTime.now())}-${(100000 + random.nextInt(900000))}';

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _checkScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );
    _contentFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      _checkController.forward();
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      _contentController.forward();
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bill = MockData.currentBill;
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    final dateTimeFmt = DateFormat('MMMM dd, yyyy · hh:mm a');
    final paymentTime = DateTime.now();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Animated checkmark
              ScaleTransition(
                scale: _checkScale,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppTheme.paidGreenBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.paidGreen.withOpacity(0.3), width: 2),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 56,
                    color: AppTheme.paidGreen,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              SlideTransition(
                position: _contentSlide,
                child: FadeTransition(
                  opacity: _contentFade,
                  child: Column(
                    children: [
                      Text(
                        'Payment Successful!',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your electric bill has been paid.',
                        style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currency.format(bill.amount),
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.paidGreen,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Receipt card
              FadeTransition(
                opacity: _contentFade,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: [
                      // Receipt header
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: const BoxDecoration(
                          color: AppTheme.paidGreenBg,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.receipt_outlined, size: 16, color: AppTheme.paidGreen),
                              const SizedBox(width: 6),
                              Text(
                                'Payment Receipt',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.paidGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Dashed divider
                      _DashedLine(),
                      // Receipt rows
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: Column(
                          children: [
                            _ReceiptRow(label: 'Reference No.', value: _referenceNumber, highlight: true),
                            _ReceiptRow(label: 'Bill Period', value: bill.period),
                            _ReceiptRow(label: 'Amount Paid', value: currency.format(bill.amount), isBold: true),
                            _ReceiptRow(label: 'Payment Method', value: widget.paymentDetail),
                            _ReceiptRow(label: 'Date & Time', value: dateTimeFmt.format(paymentTime)),
                            _ReceiptRow(label: 'Status', value: 'Successful', isStatus: true),
                          ],
                        ),
                      ),
                      _DashedLine(),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.verified_outlined, size: 14, color: AppTheme.paidGreen),
                            const SizedBox(width: 6),
                            Text(
                              'PowerPay · Verified Transaction',
                              style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              FadeTransition(
                opacity: _contentFade,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Download Receipt'),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (_) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.paidGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      child: const Text('Back to Home'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final bool isBold;
  final bool isStatus;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.highlight = false,
    this.isBold = false,
    this.isStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: isStatus
                ? Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.paidGreenBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        value,
                        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.paidGreen),
                      ),
                    ),
                  )
                : Text(
                    value,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.poppins(
                      fontSize: highlight ? 11 : 13,
                      fontWeight: isBold ? FontWeight.w700 : (highlight ? FontWeight.w600 : FontWeight.w500),
                      color: highlight ? AppTheme.primaryBlue : AppTheme.textPrimary,
                      fontFamily: highlight ? 'monospace' : null,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        30,
        (i) => Expanded(
          child: Container(
            height: 1,
            color: i.isEven ? AppTheme.divider : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
