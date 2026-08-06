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

// User Model (Expanded for HR & Payroll)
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
      mpesaPhoneNumber: json['mpesa_phone_number'] ?? '+254700000000',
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

// Inventory Item Model
class InventoryItem {
  final String itemId;
  final String name;
  int totalStock;
  final double unitPrice;
  final String category;

  InventoryItem({
    required this.itemId,
    required this.name,
    required this.totalStock,
    required this.unitPrice,
    this.category = 'Wholesale Medicine',
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      itemId: json['item_id'] ?? '',
      name: json['name'] ?? '',
      totalStock: json['total_stock'] ?? 0,
      unitPrice: (json['unit_price'] is num) ? (json['unit_price'] as num).toDouble() : 0.0,
      category: json['category'] ?? 'Wholesale Medicine',
    );
  }

  Map<String, dynamic> toJson() => {
        'item_id': itemId,
        'name': name,
        'total_stock': totalStock,
        'unit_price': unitPrice,
        'category': category,
      };
}

// Branch Stock Model
class BranchStock {
  final String branchId;
  final String itemId;
  int quantity;

  BranchStock({
    required this.branchId,
    required this.itemId,
    required this.quantity,
  });

  factory BranchStock.fromJson(Map<String, dynamic> json) {
    return BranchStock(
      branchId: json['branch_id'] ?? '',
      itemId: json['item_id'] ?? '',
      quantity: json['quantity'] ?? 0,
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

// Payroll Record Model (HR Module replacing Sage)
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
