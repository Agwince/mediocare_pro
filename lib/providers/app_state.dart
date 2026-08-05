import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

class AppState extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  UserModel? currentUser;
  Branch? currentBranch;
  
  List<Branch> branches = [];
  List<InventoryItem> inventory = [];
  List<PharmacyTransaction> transactions = [];
  List<LogisticsDispatch> logistics = [];

  // POS State
  Map<String, int> posCart = {}; // itemId -> quantity

  bool isLoading = false;

  AppState() {
    _initializeData();
  }

  void _initializeData() {
    branches = _supabaseService.mockBranches;
    inventory = _supabaseService.mockInventory;
    transactions = List.from(_supabaseService.mockTransactions);
    logistics = List.from(_supabaseService.mockLogistics);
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

  // Total aggregated daily revenue across all branches
  double get totalDailyRevenue {
    return transactions
        .where((t) => t.status == 'COMPLETED' || t.status == 'SETTLED')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // STK Pushed vs Bank Settled totals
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

  // Monetized Variance Calculation: missing_qty * unit_price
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

  // Branch Performance Leaderboard Data
  List<Map<String, dynamic>> get branchLeaderboard {
    List<Map<String, dynamic>> board = [];
    for (var branch in branches) {
      double branchSales = transactions
          .where((t) => t.branchId == branch.branchId && (t.status == 'COMPLETED' || t.status == 'SETTLED'))
          .fold(0.0, (sum, t) => sum + t.amount);
      
      // Target set at KES 250,000 per branch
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

  // Calculate cart line item subtotal with Wholesale Tier Discount:
  // Tier 1: >20 units => 5% discount
  // Tier 2: >50 units => 15% discount
  Map<String, dynamic> calculateCartTotals() {
    double subtotal = 0.0;
    double totalDiscount = 0.0;
    int totalItems = 0;

    posCart.forEach((itemId, qty) {
      final item = inventory.firstWhere((i) => i.itemId == itemId);
      double itemPrice = item.unitPrice * qty;
      double discountRate = 0.0;

      if (qty >= 50) {
        discountRate = 0.15; // 15% off for >50
      } else if (qty >= 20) {
        discountRate = 0.05; // 5% off for >20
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

  // Log Transaction (Mock Trigger M-Pesa STK)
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

      // Update inventory total stock
      final itemId = dispatch.itemPayload['item_id'];
      if (itemId != null) {
        final invIndex = inventory.indexWhere((i) => i.itemId == itemId);
        if (invIndex != -1) {
          inventory[invIndex].totalStock += receivedQty;
        }
      }

      notifyListeners();
    }
  }
}
