import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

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
    recalculatePayroll();
  }

  void recalculatePayroll() {
    for (var user in users) {
      if (user.role == 'ceo') continue;

      // 1. Calculate Commissions from Transactions
      double userSales = transactions
          .where((t) => t.cashierId == user.userId && (t.status == 'COMPLETED' || t.status == 'SETTLED'))
          .fold(0.0, (sum, t) => sum + t.amount);
      double commissions = userSales * user.commissionRate;

      // 2. Calculate Variance Deductions for Storekeepers / Staff assigned to Flagged Dispatches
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

      // 3. Update or Create Payroll Record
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

  // --- CEO METRICS & CALCULATIONS ---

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

  // --- HR & PAYROLL METRICS ---

  double get totalMonthlyPayrollPayable {
    return payrollRecords.fold(0.0, (sum, p) => sum + p.netPay);
  }

  int get pendingPayrollCount {
    return payrollRecords.where((p) => p.status == 'pending').length;
  }

  // M-Pesa B2C Bulk Disbursement
  Future<void> disbursePayrollMpesaB2C() async {
    for (var record in payrollRecords) {
      record.status = 'paid';
    }
    notifyListeners();
  }

  // --- POS CART & WHOLESALE TIER CALCULATIONS ---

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
      status: 'COMPLETED',
      timestamp: DateTime.now(),
    );

    transactions.insert(0, newTx);
    clearCart();
    recalculatePayroll();
    notifyListeners();
    return newTx;
  }

  // --- STOREKEEPER RECEIVING WORKFLOW ---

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
