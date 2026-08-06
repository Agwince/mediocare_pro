import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class CashierPOS extends StatefulWidget {
  const CashierPOS({super.key});

  @override
  State<CashierPOS> createState() => _CashierPOSState();
}

class _CashierPOSState extends State<CashierPOS> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    final filteredInventory = appState.inventory.where((item) {
      bool matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.accentCyan.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.point_of_sale_rounded, color: AppTheme.accentCyan, size: 22),
            ),
            const SizedBox(width: 10),
            Text('WHOLESALE POS TERMINAL', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                appState.currentBranch?.name ?? 'Nairobi Central HQ',
                style: GoogleFonts.inter(fontSize: 11, color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          // OFFLINE QUEUE BADGE & TOGGLE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                if (appState.offlineTransactionQueue.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warningOrange,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () async {
                      int count = await appState.syncOfflineQueue();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppTheme.primary,
                            content: Text('$count offline transactions synced to Supabase!', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.sync_rounded, size: 16, color: Colors.black),
                    label: Text(
                      'SYNC OFFLINE QUEUE (${appState.offlineTransactionQueue.length})',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    Text(
                      appState.isOfflineMode ? 'OFFLINE POS' : 'ONLINE',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: appState.isOfflineMode ? AppTheme.warningOrange : AppTheme.primaryLight,
                      ),
                    ),
                    Switch(
                      value: appState.isOfflineMode,
                      activeColor: AppTheme.warningOrange,
                      onChanged: (val) => appState.toggleOfflineMode(val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // LOG PETTY CASH BUTTON
          IconButton(
            icon: const Icon(Icons.receipt_rounded, color: AppTheme.primaryLight),
            tooltip: 'Log Petty Cash Expense',
            onPressed: () => _showPettyCashExpenseModal(context, appState, currencyFormat),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Text(
                  appState.currentUser?.fullName ?? 'Cashier',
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
      body: Row(
        children: [
          // Left Side: Item Catalog Grid
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Search & Category Filters
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (val) => setState(() => _searchQuery = val),
                          style: GoogleFonts.inter(color: AppTheme.textMain),
                          decoration: InputDecoration(
                            hintText: 'Search wholesale pharmaceuticals...',
                            hintStyle: GoogleFonts.inter(color: AppTheme.textMuted),
                            prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.accentCyan),
                            filled: true,
                            fillColor: AppTheme.bgCard,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFF334155)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFF334155)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Category Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Antibiotics', 'Analgesics', 'Respiratory', 'Diabetes Care', 'Gastrointestinal']
                          .map((cat) => Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ChoiceChip(
                                  label: Text(cat),
                                  selected: _selectedCategory == cat,
                                  onSelected: (selected) {
                                    if (selected) setState(() => _selectedCategory = cat);
                                  },
                                  selectedColor: AppTheme.primary,
                                  backgroundColor: AppTheme.bgCard,
                                  labelStyle: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: _selectedCategory == cat ? Colors.black : AppTheme.textMain,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Product Grid
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: filteredInventory.length,
                      itemBuilder: (context, index) {
                        final item = filteredInventory[index];
                        return _buildProductCard(item, currencyFormat, appState);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Side: Checkout Panel & Auto-Discounts Calculator
          Expanded(
            flex: 4,
            child: Container(
              color: AppTheme.bgCard,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CURRENT ORDER CART',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (appState.posCart.isNotEmpty)
                        TextButton(
                          onPressed: () => appState.clearCart(),
                          child: Text('Clear', style: GoogleFonts.inter(color: AppTheme.alertRed)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Cart Line Items List
                  Expanded(
                    child: appState.posCart.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.shopping_cart_outlined, size: 48, color: AppTheme.textMuted),
                                const SizedBox(height: 12),
                                Text(
                                  'Cart is empty.\nTap items from catalog to select.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(color: AppTheme.textMuted),
                                ),
                              ],
                            ),
                          )
                        : ListView(
                            children: appState.posCart.entries.map((entry) {
                              final item = appState.inventory.firstWhere((i) => i.itemId == entry.key);
                              int qty = entry.value;
                              double lineTotal = item.unitPrice * qty;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgSurface.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF334155)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${currencyFormat.format(item.unitPrice)} ea',
                                          style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.remove_circle_outline, size: 20, color: AppTheme.textMuted),
                                              onPressed: () => appState.removeFromCart(item.itemId),
                                            ),
                                            Text(
                                              '$qty',
                                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.add_circle_outline, size: 20, color: AppTheme.primary),
                                              onPressed: () => appState.addToCart(item.itemId),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          currencyFormat.format(lineTotal),
                                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
                                        ),
                                      ],
                                    ),
                                    if (qty >= 20)
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primary.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          qty >= 50 ? '★ 15% Wholesale Tier Discount' : '★ 5% Wholesale Tier Discount',
                                          style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),

                  const Divider(color: Color(0xFF334155)),
                  const SizedBox(height: 8),

                  // Cart Totals & Discount Breakdown
                  _buildCartTotalsSummary(appState, currencyFormat),

                  const SizedBox(height: 16),

                  // Trigger M-Pesa STK Push Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appState.posCart.isEmpty ? AppTheme.bgSurface : AppTheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: appState.posCart.isEmpty
                          ? null
                          : () => _showMpesaStkPushModal(context, appState, currencyFormat),
                      icon: Icon(appState.isOfflineMode ? Icons.queue_rounded : Icons.phone_android_rounded, color: Colors.black),
                      label: Text(
                        appState.isOfflineMode ? 'QUEUE TRANSACTION (OFFLINE)' : 'TRIGGER M-PESA STK PUSH',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(InventoryItem item, NumberFormat format, AppState appState) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.medication_liquid_outlined, color: AppTheme.primary, size: 26),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stock: ${item.totalStock} units',
                  style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                format.format(item.unitPrice),
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryLight),
              ),
              IconButton(
                style: IconButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.black),
                icon: const Icon(Icons.add, size: 18),
                onPressed: () => appState.addToCart(item.itemId),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartTotalsSummary(AppState appState, NumberFormat format) {
    final totals = appState.calculateCartTotals();
    double subtotal = totals['subtotal'];
    double discount = totals['totalDiscount'];
    double finalTotal = totals['finalTotal'];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Subtotal', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
            Text(format.format(subtotal), style: GoogleFonts.inter(fontSize: 13)),
          ],
        ),
        if (discount > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Wholesale Tier Savings', style: GoogleFonts.inter(color: AppTheme.primaryLight, fontSize: 13, fontWeight: FontWeight.bold)),
              Text('-${format.format(discount)}', style: GoogleFonts.inter(color: AppTheme.primaryLight, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('PAYABLE AMOUNT', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)),
            Text(
              format.format(finalTotal),
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.primary),
            ),
          ],
        ),
      ],
    );
  }

  // Petty Cash Expense Logging Modal
  void _showPettyCashExpenseModal(BuildContext context, AppState appState, NumberFormat format) {
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    String category = 'fuel';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: AppTheme.bgCard,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  const Icon(Icons.receipt_long_outlined, color: AppTheme.accentCyan),
                  const SizedBox(width: 10),
                  Text('LOG BRANCH PETTY CASH EXPENSE', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expense Category:', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                    const SizedBox(height: 6),
                    Row(
                      children: ['fuel', 'cleaning', 'misc'].map((cat) {
                        bool isSel = category == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(cat.toUpperCase()),
                            selected: isSel,
                            onSelected: (val) {
                              if (val) setModalState(() => category = cat);
                            },
                            selectedColor: AppTheme.accentCyan,
                            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 11, color: isSel ? Colors.black : Colors.white),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.inter(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Expense Amount (KES)',
                        prefixIcon: Icon(Icons.money, color: AppTheme.accentCyan),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      style: GoogleFonts.inter(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Expense Description / Notes',
                        prefixIcon: Icon(Icons.notes, color: AppTheme.accentCyan),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('CANCEL')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan, foregroundColor: Colors.black),
                  onPressed: () {
                    double amt = double.tryParse(amountController.text) ?? 0.0;
                    if (amt > 0) {
                      appState.logBranchExpense(
                        amount: amt,
                        category: category,
                        notes: notesController.text.isNotEmpty ? notesController.text : 'Petty cash expense',
                      );
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppTheme.accentCyan,
                          content: Text('Petty cash expense of ${format.format(amt)} logged!', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.black)),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check, size: 16, color: Colors.black),
                  label: const Text('SAVE EXPENSE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Interactive Mock M-Pesa STK Modal
  void _showMpesaStkPushModal(BuildContext context, AppState appState, NumberFormat format) {
    final totals = appState.calculateCartTotals();
    double payable = totals['finalTotal'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _MpesaStkModal(payableAmount: payable, format: format);
      },
    );
  }
}

class _MpesaStkModal extends StatefulWidget {
  final double payableAmount;
  final NumberFormat format;

  const _MpesaStkModal({required this.payableAmount, required this.format});

  @override
  State<_MpesaStkModal> createState() => _MpesaStkModalState();
}

class _MpesaStkModalState extends State<_MpesaStkModal> {
  bool _isProcessing = true;
  PharmacyTransaction? _completedTx;

  @override
  void initState() {
    super.initState();
    _simulateStkPush();
  }

  Future<void> _simulateStkPush() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      final appState = Provider.of<AppState>(context, listen: false);
      final tx = await appState.triggerMpesaStkPush(amount: widget.payableAmount);
      setState(() {
        _isProcessing = false;
        _completedTx = tx;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return AlertDialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isProcessing) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  appState.isOfflineMode ? Icons.queue_rounded : Icons.phone_android_rounded,
                  color: AppTheme.primary,
                  size: 48,
                ),
              ).animate(onPlay: (controller) => controller.repeat()).scaleXY(end: 1.1, duration: 800.ms, curve: Curves.easeInOut),
              const SizedBox(height: 20),
              Text(
                appState.isOfflineMode ? 'CACHING TRANSACTION OFFLINE' : 'TRIGGERING M-PESA STK PUSH',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
              ),
              const SizedBox(height: 8),
              Text(
                appState.isOfflineMode
                    ? 'Saving ${widget.format.format(widget.payableAmount)} order locally into offline queue...'
                    : 'Sending STK prompt of ${widget.format.format(widget.payableAmount)} to customer handset...',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 24),
              const LinearProgressIndicator(color: AppTheme.primary, backgroundColor: AppTheme.bgSurface),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.black, size: 48),
              ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 20),
              Text(
                appState.isOfflineMode ? 'TRANSACTION QUEUED OFFLINE!' : 'PAYMENT RECEIVED & LOGGED!',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'M-Pesa Receipt Code:',
                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
              ),
              Text(
                _completedTx?.mpesaReceipt ?? 'QFH88291X0',
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('DONE & NEW SALE'),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
