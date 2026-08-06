import 'dart:convert';

// Branch Model
class Branch {
  final String branchId;
  final String name;
  final String location;

  Branch({
    required this.branchId,
    required this.name,
    required this.location,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      branchId: json['branch_id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'name': name,
        'location': location,
      };
}

// User Model
class UserModel {
  final String userId;
  final String branchId;
  final String fullName;
  final String role; // ceo, storekeeper, cashier
  final String pinCode;
  final double baseSalary;
  final double commissionRate;
  final String mpesaPhoneNumber;

  UserModel({
    required this.userId,
    required this.branchId,
    required this.fullName,
    required this.role,
    required this.pinCode,
    this.baseSalary = 0.0,
    this.commissionRate = 0.0,
    this.mpesaPhoneNumber = '+254700000000',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] ?? '',
      branchId: json['branch_id'] ?? '',
      fullName: json['full_name'] ?? 'User',
      role: json['role'] ?? 'cashier',
      pinCode: json['pin_code'] ?? '',
      baseSalary: (json['base_salary'] is num) ? (json['base_salary'] as num).toDouble() : 0.0,
      commissionRate: (json['commission_rate'] is num) ? (json['commission_rate'] as num).toDouble() : 0.0,
      mpesaPhoneNumber: json['mpesa_phone_number'] ?? json['mpesa_phone'] ?? '+254700000000',
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'branch_id': branchId,
        'full_name': fullName,
        'role': role,
        'pin_code': pinCode,
        'base_salary': baseSalary,
        'commission_rate': commissionRate,
        'mpesa_phone_number': mpesaPhoneNumber,
      };
}

// Inventory Item Model (Expanded with Batch Tracking & Expiry Dates)
class InventoryItem {
  final String itemId;
  final String name;
  int totalStock;
  final double unitPrice;
  final int lowStockThreshold;
  final String category;
  final String batchNumber;
  final DateTime manufactureDate;
  final DateTime expiryDate;

  InventoryItem({
    required this.itemId,
    required this.name,
    required this.totalStock,
    required this.unitPrice,
    this.lowStockThreshold = 1500,
    this.category = 'Wholesale Medicine',
    required this.batchNumber,
    required this.manufactureDate,
    required this.expiryDate,
  });

  bool get isExpiringSoon {
    final daysToExpiry = expiryDate.difference(DateTime.now()).inDays;
    return daysToExpiry <= 60;
  }

  int get daysUntilExpiry {
    return expiryDate.difference(DateTime.now()).inDays;
  }

  bool get isLowStock => totalStock < lowStockThreshold;

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      itemId: json['item_id'] ?? '',
      name: json['name'] ?? '',
      totalStock: json['total_stock'] ?? 0,
      unitPrice: (json['unit_price'] is num) ? (json['unit_price'] as num).toDouble() : 0.0,
      lowStockThreshold: json['low_stock_threshold'] ?? 1500,
      category: json['category'] ?? 'Wholesale Medicine',
      batchNumber: json['batch_number'] ?? 'BAT-2026-001',
      manufactureDate: json['manufacture_date'] != null
          ? DateTime.parse(json['manufacture_date'])
          : DateTime.now().subtract(const Duration(days: 180)),
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'])
          : DateTime.now().add(const Duration(days: 365)),
    );
  }

  Map<String, dynamic> toJson() => {
        'item_id': itemId,
        'name': name,
        'total_stock': totalStock,
        'unit_price': unitPrice,
        'low_stock_threshold': lowStockThreshold,
        'category': category,
        'batch_number': batchNumber,
        'manufacture_date': manufactureDate.toIso8601String(),
        'expiry_date': expiryDate.toIso8601String(),
      };
}

// Branch Stock Model
class BranchStock {
  final String branchId;
  final String itemId;
  int quantity;
  final String batchNumber;
  final DateTime expiryDate;

  BranchStock({
    required this.branchId,
    required this.itemId,
    required this.quantity,
    this.batchNumber = 'BAT-2026-001',
    DateTime? expiryDate,
  }) : expiryDate = expiryDate ?? DateTime.now().add(const Duration(days: 365));

  factory BranchStock.fromJson(Map<String, dynamic> json) {
    return BranchStock(
      branchId: json['branch_id'] ?? '',
      itemId: json['item_id'] ?? '',
      quantity: json['quantity'] ?? 0,
      batchNumber: json['batch_number'] ?? 'BAT-2026-001',
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'])
          : DateTime.now().add(const Duration(days: 365)),
    );
  }
}

// Transaction Model
class PharmacyTransaction {
  final String transactionId;
  final String branchId;
  final String? cashierId;
  final double amount;
  final String mpesaReceipt;
  final String status; // COMPLETED, PENDING, FAILED, SETTLED
  final DateTime timestamp;

  PharmacyTransaction({
    required this.transactionId,
    required this.branchId,
    this.cashierId,
    required this.amount,
    required this.mpesaReceipt,
    required this.status,
    required this.timestamp,
  });

  factory PharmacyTransaction.fromJson(Map<String, dynamic> json) {
    return PharmacyTransaction(
      transactionId: json['transaction_id'] ?? '',
      branchId: json['branch_id'] ?? '',
      cashierId: json['cashier_id'],
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0,
      mpesaReceipt: json['mpesa_receipt'] ?? '',
      status: json['status'] ?? 'COMPLETED',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'transaction_id': transactionId,
        'branch_id': branchId,
        'cashier_id': cashierId,
        'amount': amount,
        'mpesa_receipt': mpesaReceipt,
        'status': status,
        'timestamp': timestamp.toIso8601String(),
      };
}

// Logistics Dispatch Model
class LogisticsDispatch {
  final String dispatchId;
  final String driverName;
  final String branchDestination;
  final Map<String, dynamic> itemPayload;
  String status; // in-transit, received, flagged
  bool varianceAlert;
  final int expectedQty;
  int receivedQty;
  String? notes;

  LogisticsDispatch({
    required this.dispatchId,
    required this.driverName,
    required this.branchDestination,
    required this.itemPayload,
    required this.status,
    required this.varianceAlert,
    required this.expectedQty,
    required this.receivedQty,
    this.notes,
  });

  factory LogisticsDispatch.fromJson(Map<String, dynamic> json) {
    var payload = json['item_payload'];
    if (payload is String) {
      payload = jsonDecode(payload);
    }
    return LogisticsDispatch(
      dispatchId: json['dispatch_id'] ?? '',
      driverName: json['driver_name'] ?? '',
      branchDestination: json['branch_destination'] ?? '',
      itemPayload: payload is Map<String, dynamic> ? payload : {},
      status: json['status'] ?? 'in-transit',
      varianceAlert: json['variance_alert'] ?? false,
      expectedQty: json['expected_qty'] ?? 0,
      receivedQty: json['received_qty'] ?? 0,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() => {
        'dispatch_id': dispatchId,
        'driver_name': driverName,
        'branch_destination': branchDestination,
        'item_payload': itemPayload,
        'status': status,
        'variance_alert': varianceAlert,
        'expected_qty': expectedQty,
        'received_qty': receivedQty,
        'notes': notes,
      };
}

// Payroll Record Model
class PayrollRecord {
  final String payrollId;
  final String userId;
  final String monthYear;
  final double basePay;
  double earnedCommissions;
  double varianceDeductions;
  double netPay;
  String status; // pending, paid

  PayrollRecord({
    required this.payrollId,
    required this.userId,
    required this.monthYear,
    required this.basePay,
    required this.earnedCommissions,
    required this.varianceDeductions,
    required this.netPay,
    required this.status,
  });

  factory PayrollRecord.fromJson(Map<String, dynamic> json) {
    return PayrollRecord(
      payrollId: json['payroll_id'] ?? '',
      userId: json['user_id'] ?? '',
      monthYear: json['month_year'] ?? 'August 2026',
      basePay: (json['base_pay'] is num) ? (json['base_pay'] as num).toDouble() : 0.0,
      earnedCommissions: (json['earned_commissions'] is num) ? (json['earned_commissions'] as num).toDouble() : 0.0,
      varianceDeductions: (json['variance_deductions'] is num) ? (json['variance_deductions'] as num).toDouble() : 0.0,
      netPay: (json['net_pay'] is num) ? (json['net_pay'] as num).toDouble() : 0.0,
      status: json['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() => {
        'payroll_id': payrollId,
        'user_id': userId,
        'month_year': monthYear,
        'base_pay': basePay,
        'earned_commissions': earnedCommissions,
        'variance_deductions': varianceDeductions,
        'net_pay': netPay,
        'status': status,
      };
}

// B2B Debtor Model (Clinic Credit Ledger)
class B2bDebtor {
  final String debtorId;
  final String clinicName;
  final String phoneNumber;
  final double totalOwed;
  final DateTime dueDate;
  String status; // active, overdue

  B2bDebtor({
    required this.debtorId,
    required this.clinicName,
    required this.phoneNumber,
    required this.totalOwed,
    required this.dueDate,
    required this.status,
  });

  bool get isOverdue => dueDate.isBefore(DateTime.now()) || status == 'overdue';

  factory B2bDebtor.fromJson(Map<String, dynamic> json) {
    return B2bDebtor(
      debtorId: json['debtor_id'] ?? '',
      clinicName: json['clinic_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      totalOwed: (json['total_owed'] is num) ? (json['total_owed'] as num).toDouble() : 0.0,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : DateTime.now().add(const Duration(days: 7)),
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() => {
        'debtor_id': debtorId,
        'clinic_name': clinicName,
        'phone_number': phoneNumber,
        'total_owed': totalOwed,
        'due_date': dueDate.toIso8601String(),
        'status': status,
      };
}

// Purchase Order Model (Auto-Procurement)
class PurchaseOrder {
  final String poId;
  final String supplierName;
  final String itemId;
  final int suggestedQty;
  String status; // draft, approved, ordered
  final DateTime createdAt;

  PurchaseOrder({
    required this.poId,
    required this.supplierName,
    required this.itemId,
    required this.suggestedQty,
    required this.status,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      poId: json['po_id'] ?? '',
      supplierName: json['supplier_name'] ?? 'Wholesale Pharma Supplier',
      itemId: json['item_id'] ?? '',
      suggestedQty: json['suggested_qty'] ?? 500,
      status: json['status'] ?? 'draft',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'po_id': poId,
        'supplier_name': supplierName,
        'item_id': itemId,
        'suggested_qty': suggestedQty,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };
}

// Petty Cash Branch Expense Model
class BranchExpense {
  final String expenseId;
  final String branchId;
  final double amount;
  final String category; // fuel, cleaning, misc
  final String loggedBy;
  final String notes;
  final DateTime timestamp;

  BranchExpense({
    required this.expenseId,
    required this.branchId,
    required this.amount,
    required this.category,
    required this.loggedBy,
    required this.notes,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory BranchExpense.fromJson(Map<String, dynamic> json) {
    return BranchExpense(
      expenseId: json['expense_id'] ?? '',
      branchId: json['branch_id'] ?? '',
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0,
      category: json['category'] ?? 'misc',
      loggedBy: json['logged_by'] ?? 'Staff',
      notes: json['notes'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'expense_id': expenseId,
        'branch_id': branchId,
        'amount': amount,
        'category': category,
        'logged_by': loggedBy,
        'notes': notes,
        'timestamp': timestamp.toIso8601String(),
      };
}
