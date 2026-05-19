import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import 'payment_success_screen.dart';

class CardPaymentScreen extends StatefulWidget {
  final bool isCredit;
  const CardPaymentScreen({super.key, required this.isCredit});

  @override
  State<CardPaymentScreen> createState() => _CardPaymentScreenState();
}

class _CardPaymentScreenState extends State<CardPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _nameController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  bool _loading = false;
  bool _obscureCvv = true;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _nameController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String get _cardType => widget.isCredit ? 'Credit Card' : 'Debit Card';

  String _formatCardNumber(String input) {
    final digits = input.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  bool _isExpiryValid(String expiry) {
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry)) return false;
    final parts = expiry.split('/');
    final month = int.tryParse(parts[0]);
    final year = int.tryParse('20${parts[1]}');
    if (month == null || year == null) return false;
    if (month < 1 || month > 12) return false;
    final now = DateTime.now();
    final expDate = DateTime(year, month + 1);
    return expDate.isAfter(now);
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 2200));
    if (mounted) {
      final last4 = _cardNumberController.text.replaceAll(' ', '').substring(12);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaymentSuccessScreen(
            paymentMethod: _cardType,
            paymentDetail: '${_cardType} ···· $last4',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bill = MockData.currentBill;
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    final cardColor = widget.isCredit ? AppTheme.primaryBlue : const Color(0xFF059669);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Pay via $_cardType'),
        backgroundColor: cardColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Virtual card preview
              _CardPreview(
                cardNumberController: _cardNumberController,
                nameController: _nameController,
                expiryController: _expiryController,
                isCredit: widget.isCredit,
                cardColor: cardColor,
              ),
              const SizedBox(height: 8),
              // Amount
              Center(
                child: Text(
                  'Amount: ${currency.format(bill.amount)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Form card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Card Details', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 20),

                    // Card number
                    TextFormField(
                      controller: _cardNumberController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(16),
                        _CardNumberFormatter(),
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Card Number',
                        hintText: 'XXXX XXXX XXXX XXXX',
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                      validator: (v) {
                        final digits = (v ?? '').replaceAll(' ', '');
                        if (digits.isEmpty) return 'Card number is required';
                        if (digits.length != 16) return 'Card number must be 16 digits';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cardholder name
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.characters,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Cardholder Name',
                        hintText: 'As printed on card',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Cardholder name is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _expiryController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                              _ExpiryFormatter(),
                            ],
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Expiry',
                              hintText: 'MM/YY',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              if (!_isExpiryValid(v)) return 'Invalid or expired';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _cvvController,
                            obscureText: _obscureCvv,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            decoration: InputDecoration(
                              labelText: 'CVV',
                              hintText: '•••',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(_obscureCvv ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                onPressed: () => setState(() => _obscureCvv = !_obscureCvv),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'CVV required';
                              if (v.length < 3) return '3–4 digits';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: AppTheme.dueSoonOrange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Demo mode: no real charge will be made.',
                              style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.dueSoonOrange),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _pay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cardColor,
                    textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  child: _loading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Processing payment...',
                              style: GoogleFonts.poppins(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ],
                        )
                      : Text('Pay ${currency.format(bill.amount)}'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 13, color: AppTheme.paidGreen),
                  const SizedBox(width: 5),
                  Text(
                    'PCI-DSS Compliant · 256-bit SSL Encrypted',
                    style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Animated card preview ────────────────────────────────────────────────────

class _CardPreview extends StatelessWidget {
  final TextEditingController cardNumberController;
  final TextEditingController nameController;
  final TextEditingController expiryController;
  final bool isCredit;
  final Color cardColor;

  const _CardPreview({
    required this.cardNumberController,
    required this.nameController,
    required this.expiryController,
    required this.isCredit,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final rawNumber = cardNumberController.text.replaceAll(' ', '');
    final displayNumber = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i > 0 && i % 4 == 0) displayNumber.write(' ');
      displayNumber.write(i < rawNumber.length ? rawNumber[i] : '•');
    }

    final name = nameController.text.isEmpty ? 'CARDHOLDER NAME' : nameController.text.toUpperCase();
    final expiry = expiryController.text.isEmpty ? 'MM/YY' : expiryController.text;

    return Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cardColor.withOpacity(0.85), cardColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isCredit ? 'Credit' : 'Debit',
                style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w500),
              ),
              const Icon(Icons.credit_card, color: Colors.white, size: 28),
            ],
          ),
          const Spacer(),
          Text(
            displayNumber.toString(),
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CARD HOLDER', style: GoogleFonts.poppins(fontSize: 9, color: Colors.white.withOpacity(0.6), letterSpacing: 1)),
                  Text(name, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('EXPIRES', style: GoogleFonts.poppins(fontSize: 9, color: Colors.white.withOpacity(0.6), letterSpacing: 1)),
                  Text(expiry, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Input formatters ─────────────────────────────────────────────────────────

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '');
    String text;
    if (digits.length <= 2) {
      text = digits;
    } else {
      text = '${digits.substring(0, 2)}/${digits.substring(2)}';
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
