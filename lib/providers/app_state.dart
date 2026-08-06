import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';
import '../services/africas_talking_service.dart';

class AppState extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  UserModel? currentUser;
  Branch? currentBranch;
  
  List<Branch> branches = [];
  List<UserModel> users = [];
  List<InventoryItem> inventory = [];
  List<PharmacyTransaction> transactions = [];
  List<LogisticsDispatch> logistics = [];
  List<PayrollRecord> payrollRecords = [];
  List<B2bDebtor> debtors = [];
  List<PurchaseOrder> purchaseOrders = [];
  List<BranchExpense> branchExpenses = [];

  // Offline-First Engine State
  bool isOfflineMode = false;
  List<PharmacyTransaction> offlineTransactionQueue = [];

  // POS State
  Map<String, int> posCart = {}; // itemId -> quantity

  bool isLoading = false;

  AppState() {
    _initializeData();
  }

  void _initializeData() {
    branches = _supabaseService.mockBranches;
    users = List.from(_supabaseService.mockUsers);
    inventory = _supabaseService.mockInventory;
    transactions = List.from(_supabaseService.mockTransactions);
    logistics = List.from(_supabaseService.mockLogistics);
    payrollRecords = List.from(_supabaseService.mockPayrollRecords);
    debtors = List.from(_supabaseService.mockDebtors);
    purchaseOrders = List.from(_supabaseService.mockPurchaseOrders);
    
    // Seed initial petty cash expenses
    branchExpenses = [
      BranchExpense(
        expenseId: 'exp_001',
        branchId: branches.first.branchId,
        amount: 3500.0,
        category: 'fuel',
        loggedBy: 'u2222222-2222-2222-2222-222222222222',
        notes: 'Lorry fuel for Nairobi Central delivery round',
      ),
      BranchExpense(
        expenseId: 'exp_002',
        branchId: branches.first.branchId,
        amount: 1200.0,
        category: 'cleaning',
        loggedBy: 'u2222222-2222-2222-2222-222222222222',
        notes: 'Sanitation supplies for cold-chain storage',
      ),
    ];

    recalculatePayroll();
  }

  // --- OFFLINE-FIRST ENGINE METHODS ---
  void toggleOfflineMode(bool offline) {
    isOfflineMode = offline;
    notifyListeners();
  }

  void processOfflineTransaction(PharmacyTransaction tx) {
    offlineTransactionQueue.add(tx);
    transactions.insert(0, tx);
    clearCart();
    recalculatePayroll();
    notifyListeners();
  }

  Future<int> syncOfflineQueue() async {
    int count = offlineTransactionQueue.length;
    if (count > 0) {
      await Future.delayed(const Duration(milliseconds: 800));
      for (var tx in offlineTransactionQueue) {
        final index = transactions.indexWhere((t) => t.transactionId == tx.transactionId);
        if (index != -1) {
          transactions[index] = PharmacyTransaction(
            transactionId: tx.transactionId,
            branchId: tx.branchId,
            cashierId: tx.cashierId,
            amount: tx.amount,
            mpesaReceipt: tx.mpesaReceipt,
            status: 'SETTLED',
            timestamp: tx.timestamp,
          );
        }
      }
      offlineTransactionQueue.clear();
      recalculatePayroll();
      notifyListeners();
    }
    return count;
  }

  // --- PETTY CASH EXPENSE METHODS ---
  void logBranchExpense({
    required double amount,
    required String category,
    required String notes,
  }) {
    final expense = BranchExpense(
      expenseId: 'exp_${DateTime.now().millisecondsSinceEpoch}',
      branchId: currentBranch?.branchId ?? branches.first.branchId,
      amount: amount,
      category: category,
      loggedBy: currentUser?.userId ?? 'u2222222-2222-2222-2222-222222222222',
      notes: notes,
      timestamp: DateTime.now(),
    );

    branchExpenses.insert(0, expense);
    notifyListeners();
  }

  double get totalPettyCashExpenses {
    return branchExpenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  void recalculatePayroll() {
    for (var user in users) {
      if (user.role == 'ceo') continue;

      double userSales = transactions
          .where((t) => t.cashierId == user.userId && (t.status == 'COMPLETED' || t.status == 'SETTLED'))
          .fold(0.0, (sum, t) => sum + t.amount);
      double commissions = userSales * user.commissionRate;

      double deductions = 0.0;
      if (user.role == 'storekeeper') {
        for (var dispatch in logistics) {
          if (dispatch.varianceAlert) {
            int missing = dispatch.expectedQty - dispatch.receivedQty;
            double unitPrice = (dispatch.itemPayload['unit_price'] as num?)?.toDouble() ?? 0.0;
            deductions += (missing * unitPrice);
          }
        }
      }

      int index = payrollRecords.indexWhere((p) => p.userId == user.userId);
      double net = user.baseSalary + commissions - deductions;

      if (index != -1) {
        payrollRecords[index].earnedCommissions = commissions;
        payrollRecords[index].varianceDeductions = deductions;
        payrollRecords[index].netPay = net;
      } else {
        payrollRecords.add(
          PayrollRecord(
            payrollId: 'p_${user.userId.substring(0, 8)}',
            userId: user.userId,
            monthYear: 'August 2026',
            basePay: user.baseSalary,
            earnedCommissions: commissions,
            varianceDeductions: deductions,
            netPay: net,
            status: 'pending',
          ),
        );
      }
    }
    notifyListeners();
  }

  // --- ENTERPRISE BATCH & EXPIRY RISK METRICS ---

  List<InventoryItem> get expiringSoonItems {
    return inventory.where((item) => item.isExpiringSoon).toList();
  }

  double get expiringStockMonetizedValue {
    double totalRisk = 0.0;
    for (var item in expiringSoonItems) {
      totalRisk += (item.totalStock * item.unitPrice);
    }
    return totalRisk;
  }

  // --- AUTO-PROCUREMENT & LOW STOCK METRICS ---

  List<InventoryItem> get lowStockItems {
    return inventory.where((item) => item.isLowStock).toList();
  }

  void generatePurchaseOrder({
    required String itemId,
    required String supplierName,
    required int suggestedQty,
  }) {
    final newPo = PurchaseOrder(
      poId: 'po_${DateTime.now().millisecondsSinceEpoch}',
      supplierName: supplierName,
      itemId: itemId,
      suggestedQty: suggestedQty,
      status: 'ordered',
    );

    purchaseOrders.insert(0, newPo);
    notifyListeners();
  }

  // --- B2B CREDIT LEDGER & AFRICA'S TALKING SMS METRICS ---

  double get totalDebtorOwedAmount {
    return debtors.fold(0.0, (sum, d) => sum + d.totalOwed);
  }

  int get overdueDebtorCount {
    return debtors.where((d) => d.isOverdue).length;
  }

  Future<AfricasTalkingSmsResult> triggerAfricasTalkingOverdueSms(B2bDebtor debtor) async {
    return await AfricasTalkingService.sendOverdueInvoiceReminder(
      clinicName: debtor.clinicName,
      recipientPhone: debtor.phoneNumber,
      totalOwed: debtor.totalOwed,
    );
  }

  Future<AfricasTalkingSmsResult> triggerAfricasTalkingDispatchSms(LogisticsDispatch dispatch) async {
    return await AfricasTalkingService.sendDispatchNotification(
      driverName: dispatch.driverName,
      recipientPhone: '+254798765432', // Storekeeper David Omondi
      destinationBranch: dispatch.branchDestination,
      itemSummary: '${dispatch.expectedQty} units of ${dispatch.itemPayload['item_name']}',
    );
  }

  // Auth: Login by PIN
  Future<bool> loginWithPin(String pin) async {
    isLoading = true;
    notifyListeners();

    final user = await _supabaseService.authenticateUserByPin(pin);
    if (user != null) {
      currentUser = user;
      try {
        currentBranch = branches.firstWhere((b) => b.branchId == user.branchId);
      } catch (_) {
        currentBranch = branches.first;
      }
      isLoading = false;
      notifyListeners();
      return true;
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    currentUser = null;
    currentBranch = null;
    posCart.clear();
    notifyListeners();
  }

  // CEO METRICS
  double get totalDailyRevenue {
    return transactions
        .where((t) => t.status == 'COMPLETED' || t.status == 'SETTLED')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalStkPushed {
    return transactions
        .where((t) => t.status == 'COMPLETED')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalBankSettled {
    return transactions
        .where((t) => t.status == 'SETTLED')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get monetizedVarianceTotal {
    double totalMissingVal = 0.0;
    for (var dispatch in logistics) {
      if (dispatch.varianceAlert) {
        int missingQty = dispatch.expectedQty - dispatch.receivedQty;
        if (missingQty > 0) {
          double unitPrice = (dispatch.itemPayload['unit_price'] as num?)?.toDouble() ?? 0.0;
          totalMissingVal += (missingQty * unitPrice);
        }
      }
    }
    return totalMissingVal;
  }

  List<LogisticsDispatch> get flaggedTransitVariances {
    return logistics.where((d) => d.varianceAlert).toList();
  }

  List<Map<String, dynamic>> get branchLeaderboard {
    List<Map<String, dynamic>> board = [];
    for (var branch in branches) {
      double branchSales = transactions
          .where((t) => t.branchId == branch.branchId && (t.status == 'COMPLETED' || t.status == 'SETTLED'))
          .fold(0.0, (sum, t) => sum + t.amount);
      
      double target = 250000.0;
      double progress = (branchSales / target).clamp(0.0, 1.0);

      board.add({
        'branch': branch,
        'sales': branchSales,
        'target': target,
        'progress': progress,
      });
    }
    board.sort((a, b) => (b['sales'] as double).compareTo(a['sales'] as double));
    return board;
  }

  // HR METRICS
  double get totalMonthlyPayrollPayable {
    return payrollRecords.fold(0.0, (sum, p) => sum + p.netPay);
  }

  int get pendingPayrollCount {
    return payrollRecords.where((p) => p.status == 'pending').length;
  }

  Future<void> disbursePayrollMpesaB2C() async {
    for (var record in payrollRecords) {
      record.status = 'paid';
    }
    notifyListeners();
  }

  // POS & DISCOUNTS
  void addToCart(String itemId) {
    posCart[itemId] = (posCart[itemId] ?? 0) + 1;
    notifyListeners();
  }

  void removeFromCart(String itemId) {
    if (posCart.containsKey(itemId)) {
      if (posCart[itemId]! > 1) {
        posCart[itemId] = posCart[itemId]! - 1;
      } else {
        posCart.remove(itemId);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    posCart.clear();
    notifyListeners();
  }

  Map<String, dynamic> calculateCartTotals() {
    double subtotal = 0.0;
    double totalDiscount = 0.0;
    int totalItems = 0;

    posCart.forEach((itemId, qty) {
      final item = inventory.firstWhere((i) => i.itemId == itemId);
      double itemPrice = item.unitPrice * qty;
      double discountRate = 0.0;

      if (qty >= 50) {
        discountRate = 0.15;
      } else if (qty >= 20) {
        discountRate = 0.05;
      }

      double itemDiscount = itemPrice * discountRate;
      subtotal += itemPrice;
      totalDiscount += itemDiscount;
      totalItems += qty;
    });

    double finalTotal = subtotal - totalDiscount;

    return {
      'subtotal': subtotal,
      'totalDiscount': totalDiscount,
      'finalTotal': finalTotal,
      'totalItems': totalItems,
    };
  }

  Future<PharmacyTransaction> triggerMpesaStkPush({required double amount}) async {
    final newTx = PharmacyTransaction(
      transactionId: 't${DateTime.now().millisecondsSinceEpoch}',
      branchId: currentBranch?.branchId ?? branches.first.branchId,
      cashierId: currentUser?.userId,
      amount: amount,
      mpesaReceipt: 'QFH${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      status: isOfflineMode ? 'PENDING' : 'COMPLETED',
      timestamp: DateTime.now(),
    );

    if (isOfflineMode) {
      processOfflineTransaction(newTx);
    } else {
      transactions.insert(0, newTx);
      clearCart();
      recalculatePayroll();
      notifyListeners();
    }
    return newTx;
  }

  // STOREKEEPER
  void verifyDelivery({
    required String dispatchId,
    required int receivedQty,
  }) {
    final index = logistics.indexWhere((d) => d.dispatchId == dispatchId);
    if (index != -1) {
      final dispatch = logistics[index];
      dispatch.receivedQty = receivedQty;
      dispatch.status = 'received';

      if (receivedQty < dispatch.expectedQty) {
        dispatch.varianceAlert = true;
        int missing = dispatch.expectedQty - receivedQty;
        double unitPrice = (dispatch.itemPayload['unit_price'] as num?)?.toDouble() ?? 0.0;
        double missingVal = missing * unitPrice;
        dispatch.notes = 'RED FLAG: Received $receivedQty/${dispatch.expectedQty}. Missing value: KES ${missingVal.toStringAsFixed(0)}.';
      } else {
        dispatch.varianceAlert = false;
        dispatch.notes = 'Verified delivery received intact.';
      }

      final itemId = dispatch.itemPayload['item_id'];
      if (itemId != null) {
        final invIndex = inventory.indexWhere((i) => i.itemId == itemId);
        if (invIndex != -1) {
          inventory[invIndex].totalStock += receivedQty;
        }
      }

      recalculatePayroll();
      notifyListeners();
    }
  }
}
