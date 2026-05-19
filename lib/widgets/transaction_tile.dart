import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'en_PH',
      symbol: '₱',
      decimalDigits: 2,
    );
    final dateFormat = DateFormat('MMM dd, yyyy · hh:mm a');

    IconData methodIcon;
    Color methodColor;
    String subtitle;

    switch (transaction.paymentMethod) {
      case PaymentMethod.gcash:
        methodIcon = Icons.account_balance_wallet_outlined;
        methodColor = const Color(0xFF007AFF);
        subtitle = transaction.gcashNumber != null
            ? 'GCash · ${transaction.gcashNumber}'
            : 'GCash';
        break;
      case PaymentMethod.creditCard:
        methodIcon = Icons.credit_card;
        methodColor = AppTheme.primaryBlue;
        subtitle = transaction.cardLastFour != null
            ? 'Credit Card ···· ${transaction.cardLastFour}'
            : 'Credit Card';
        break;
      case PaymentMethod.debitCard:
        methodIcon = Icons.credit_card_outlined;
        methodColor = const Color(0xFF059669);
        subtitle = transaction.cardLastFour != null
            ? 'Debit Card ···· ${transaction.cardLastFour}'
            : 'Debit Card';
        break;
    }

    Color statusColor;
    switch (transaction.status) {
      case TransactionStatus.successful:
        statusColor = AppTheme.paidGreen;
        break;
      case TransactionStatus.failed:
        statusColor = AppTheme.unpaidRed;
        break;
      case TransactionStatus.pending:
        statusColor = AppTheme.dueSoonOrange;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: methodColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(methodIcon, color: methodColor, size: 22),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.billPeriod,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateFormat.format(transaction.dateTime),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
            // Amount and status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(transaction.amount),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    transaction.statusLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
