import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class StorekeeperReceiver extends StatelessWidget {
  const StorekeeperReceiver({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.accentIndigo.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.local_shipping_rounded, color: AppTheme.accentIndigo, size: 22),
            ),
            const SizedBox(width: 10),
            Text('STOREKEEPER INBOUND', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  appState.currentUser?.fullName ?? 'Storekeeper',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: AppTheme.alertRed),
                  onPressed: () {
                    appState.logout();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active Delivery Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentIndigo.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.inventory_2_outlined, color: AppTheme.accentIndigo, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INCOMING LORRY DISPATCHES',
                          style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Verify incoming deliveries against waybill payload count.',
                          style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 20),

            Text(
              'DISPATCHES TO BE VERIFIED & RECEIVED',
              style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted, letterSpacing: 1),
            ),
            const SizedBox(height: 12),

            // Dispatches Cards List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.logistics.length,
              itemBuilder: (context, index) {
                final dispatch = appState.logistics[index];
                return _buildDispatchCard(context, dispatch, appState, currencyFormat);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDispatchCard(BuildContext context, LogisticsDispatch dispatch, AppState appState, NumberFormat format) {
    bool isReceived = dispatch.status == 'received';
    bool isFlagged = dispatch.varianceAlert;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isFlagged
            ? AppTheme.alertRedBg
            : (isReceived ? AppTheme.bgCard.withOpacity(0.6) : AppTheme.bgCard),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isFlagged
              ? AppTheme.alertRed
              : (isReceived ? AppTheme.primary.withOpacity(0.5) : const Color(0xFF334155)),
          width: isFlagged ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isFlagged
                        ? Icons.warning_amber_rounded
                        : (isReceived ? Icons.check_circle_outline_rounded : Icons.local_shipping_outlined),
                    color: isFlagged
                        ? AppTheme.alertRed
                        : (isReceived ? AppTheme.primary : AppTheme.accentCyan),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dispatch.driverName,
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isFlagged
                      ? AppTheme.alertRed
                      : (isReceived ? AppTheme.primary.withOpacity(0.2) : AppTheme.accentCyan.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isFlagged ? 'FLAGGED VARIANCE' : dispatch.status.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isFlagged
                        ? Colors.white
                        : (isReceived ? AppTheme.primaryLight : AppTheme.accentCyan),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payload: ${dispatch.itemPayload['item_name'] ?? 'Wholesale Cargo'}',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Expected: ${dispatch.expectedQty} units',
                      style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                    ),
                    Text(
                      'Received: ${dispatch.receivedQty} units',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isFlagged ? AppTheme.alertRed : AppTheme.textMain,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (dispatch.notes != null) ...[
            const SizedBox(height: 8),
            Text(
              dispatch.notes!,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: isFlagged ? AppTheme.alertRed : AppTheme.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 14),

          // Action Button: Verify Delivery
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isReceived ? AppTheme.bgSurface : AppTheme.accentIndigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _showVerifyDeliveryDialog(context, dispatch, appState),
              icon: Icon(isReceived ? Icons.edit_note : Icons.qr_code_scanner, size: 18),
              label: Text(
                isReceived ? 'RE-VERIFY QUANTITY' : 'VERIFY & RECEIVE DELIVERY',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVerifyDeliveryDialog(BuildContext context, LogisticsDispatch dispatch, AppState appState) {
    final qtyController = TextEditingController(text: dispatch.receivedQty.toString());

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.verified_user_outlined, color: AppTheme.accentIndigo),
              const SizedBox(width: 10),
              Text(
                'VERIFY CARGO COUNT',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Driver: ${dispatch.driverName}',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                'Item: ${dispatch.itemPayload['item_name']}',
                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentIndigo.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Waybill Expected Qty:', style: GoogleFonts.inter(fontSize: 12)),
                    Text(
                      '${dispatch.expectedQty} units',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.accentIndigo),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ENTER ACTUAL COUNTED RECEIVED QTY:',
                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.bgSurface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.black),
              onPressed: () {
                int received = int.tryParse(qtyController.text) ?? dispatch.expectedQty;
                appState.verifyDelivery(
                  dispatchId: dispatch.dispatchId,
                  receivedQty: received,
                );
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: received < dispatch.expectedQty ? AppTheme.alertRed : AppTheme.primary,
                    content: Text(
                      received < dispatch.expectedQty
                          ? 'DISCREPANCY DETECTED! Red Flag Variance Alert Triggered.'
                          : 'Delivery verified successfully & stock updated.',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
              child: const Text('SAVE & UPDATE STOCK'),
            ),
          ],
        );
      },
    );
  }
}
