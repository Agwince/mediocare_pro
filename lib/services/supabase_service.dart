import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool isConnected = false;
  SupabaseClient? _client;

  Future<void> initialize({String? url, String? anonKey}) async {
    try {
      if (url != null && anonKey != null && url.isNotEmpty && anonKey.isNotEmpty) {
        await Supabase.initialize(url: url, anonKey: anonKey);
        _client = Supabase.instance.client;
        isConnected = true;
      } else {
        isConnected = false;
      }
    } catch (e) {
      isConnected = false;
    }
  }

  // Seed / Mock Data Generator for Resilient Demo Performance
  List<Branch> get mockBranches => [
        Branch(
          branchId: 'b1111111-1111-1111-1111-111111111111',
          name: 'Nairobi Central HQ',
          location: 'CBD Upper Hill, Nairobi',
        ),
        Branch(
          branchId: 'b2222222-2222-2222-2222-222222222222',
          name: 'Mombasa Maritime Hub',
          location: 'Nyali Commercial District, Mombasa',
        ),
        Branch(
          branchId: 'b3333333-3333-3333-3333-333333333333',
          name: 'Kisumu Mega-Branch',
          location: 'Odinga Oginga Way, Kisumu',
        ),
      ];

  List<UserModel> get mockUsers => [
        UserModel(
          userId: 'u1111111-1111-1111-1111-111111111111',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          fullName: 'Dr. Vance Vastage',
          role: 'ceo',
          pinCode: '1111',
          baseSalary: 250000.00,
          commissionRate: 0.0500,
          mpesaPhoneNumber: '+254711000111',
        ),
        UserModel(
          userId: 'u2222222-2222-2222-2222-222222222222',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          fullName: 'Sarah Jenkins (Nairobi Cashier)',
          role: 'cashier',
          pinCode: '2222',
          baseSalary: 65000.00,
          commissionRate: 0.0250,
          mpesaPhoneNumber: '+254722998877',
        ),
        UserModel(
          userId: 'u3333333-3333-3333-3333-333333333333',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          fullName: 'David Omondi (Storekeeper)',
          role: 'storekeeper',
          pinCode: '3333',
          baseSalary: 55000.00,
          commissionRate: 0.0100,
          mpesaPhoneNumber: '+254733445566',
        ),
      ];

  List<InventoryItem> get mockInventory => [
        InventoryItem(
          itemId: 'i1111111-1111-1111-1111-111111111111',
          name: 'Augmentin 625mg (Pack of 14)',
          totalStock: 2500,
          unitPrice: 900.00,
          category: 'Antibiotics',
          batchNumber: 'BAT-AUG-2026A',
          manufactureDate: DateTime.now().subtract(const Duration(days: 120)),
          expiryDate: DateTime.now().add(const Duration(days: 300)),
        ),
        InventoryItem(
          itemId: 'i2222222-2222-2222-2222-222222222222',
          name: 'Amoxicillin 500mg (Box 100s)',
          totalStock: 4800,
          unitPrice: 450.00,
          category: 'Antibiotics',
          batchNumber: 'BAT-AMX-2026B',
          manufactureDate: DateTime.now().subtract(const Duration(days: 90)),
          expiryDate: DateTime.now().add(const Duration(days: 420)),
        ),
        InventoryItem(
          itemId: 'i3333333-3333-3333-3333-333333333333',
          name: 'Paracetamol Extra 500mg (Box 100s)',
          totalStock: 12000,
          unitPrice: 180.00,
          category: 'Analgesics',
          batchNumber: 'BAT-PCM-2026C',
          manufactureDate: DateTime.now().subtract(const Duration(days: 60)),
          expiryDate: DateTime.now().add(const Duration(days: 540)),
        ),
        InventoryItem(
          itemId: 'i4444444-4444-4444-4444-444444444444',
          name: 'Ciprofloxacin 500mg (Box 100s)',
          totalStock: 950, // Low stock & expiring soon!
          unitPrice: 620.00,
          category: 'Antibiotics',
          batchNumber: 'BAT-CIP-2025X',
          manufactureDate: DateTime.now().subtract(const Duration(days: 300)),
          expiryDate: DateTime.now().add(const Duration(days: 40)), // EXPIRING IN 40 DAYS!
        ),
        InventoryItem(
          itemId: 'i5555555-5555-5555-5555-555555555555',
          name: 'Ventolin Evohaler 100mcg',
          totalStock: 800, // Low stock!
          unitPrice: 850.00,
          category: 'Respiratory',
          batchNumber: 'BAT-VNT-2026D',
          manufactureDate: DateTime.now().subtract(const Duration(days: 60)),
          expiryDate: DateTime.now().add(const Duration(days: 240)),
        ),
        InventoryItem(
          itemId: 'i6666666-6666-6666-6666-666666666666',
          name: 'Insulin Glargine 100 IU/ml Pen',
          totalStock: 450, // Low stock & expiring soon!
          unitPrice: 2400.00,
          category: 'Diabetes Care',
          batchNumber: 'BAT-INS-2025Z',
          manufactureDate: DateTime.now().subtract(const Duration(days: 330)),
          expiryDate: DateTime.now().add(const Duration(days: 25)), // EXPIRING IN 25 DAYS!
        ),
      ];

  List<PharmacyTransaction> get mockTransactions => [
        PharmacyTransaction(
          transactionId: 't1111111-1111-1111-1111-111111111111',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          cashierId: 'u2222222-2222-2222-2222-222222222222',
          amount: 128250.00,
          mpesaReceipt: 'QFH88291X0',
          status: 'COMPLETED',
          timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        ),
        PharmacyTransaction(
          transactionId: 't2222222-2222-2222-2222-222222222222',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          cashierId: 'u2222222-2222-2222-2222-222222222222',
          amount: 45000.00,
          mpesaReceipt: 'QFH99302Y1',
          status: 'SETTLED',
          timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
      ];

  List<LogisticsDispatch> get mockLogistics => [
        LogisticsDispatch(
          dispatchId: 'd1111111-1111-1111-1111-111111111111',
          driverName: 'Juma Kamau (Lorry KDA 892A)',
          branchDestination: 'b1111111-1111-1111-1111-111111111111',
          itemPayload: {
            'item_id': 'i1111111-1111-1111-1111-111111111111',
            'item_name': 'Augmentin 625mg (Pack of 14)',
            'unit_price': 900.00
          },
          status: 'in-transit',
          varianceAlert: true,
          expectedQty: 150,
          receivedQty: 100,
          notes: 'RED FLAG: Delivery short by 50 packs. Missing value KES 45,000.',
        ),
      ];

  List<PayrollRecord> get mockPayrollRecords => [
        PayrollRecord(
          payrollId: 'p1111111-1111-1111-1111-111111111111',
          userId: 'u2222222-2222-2222-2222-222222222222',
          monthYear: 'August 2026',
          basePay: 65000.00,
          earnedCommissions: 4331.25,
          varianceDeductions: 0.00,
          netPay: 69331.25,
          status: 'pending',
        ),
        PayrollRecord(
          payrollId: 'p2222222-2222-2222-2222-222222222222',
          userId: 'u3333333-3333-3333-3333-333333333333',
          monthYear: 'August 2026',
          basePay: 55000.00,
          earnedCommissions: 1200.00,
          varianceDeductions: 45000.00,
          netPay: 11200.00,
          status: 'pending',
        ),
      ];

  List<B2bDebtor> get mockDebtors => [
        B2bDebtor(
          debtorId: 'd1111111-1111-1111-1111-111111111111',
          clinicName: 'St. Mary Community Hospital',
          phoneNumber: '+254712345678',
          totalOwed: 185000.00,
          dueDate: DateTime.now().subtract(const Duration(days: 5)),
          status: 'overdue',
        ),
        B2bDebtor(
          debtorId: 'd2222222-2222-2222-2222-222222222222',
          clinicName: 'Avenue Healthcare Clinic',
          phoneNumber: '+254798765432',
          totalOwed: 92000.00,
          dueDate: DateTime.now().add(const Duration(days: 12)),
          status: 'active',
        ),
        B2bDebtor(
          debtorId: 'd3333333-3333-3333-3333-333333333333',
          clinicName: 'Neema Medical Center',
          phoneNumber: '+254722114477',
          totalOwed: 245000.00,
          dueDate: DateTime.now().subtract(const Duration(days: 14)),
          status: 'overdue',
        ),
      ];

  List<PurchaseOrder> get mockPurchaseOrders => [
        PurchaseOrder(
          poId: 'po111111-1111-1111-1111-111111111111',
          supplierName: 'GSK Kenya Distributors',
          itemId: 'i4444444-4444-4444-4444-444444444444',
          suggestedQty: 2000,
          status: 'approved',
        ),
        PurchaseOrder(
          poId: 'po222222-2222-2222-2222-222222222222',
          supplierName: 'Sanofi Aventis Wholesale',
          itemId: 'i6666666-6666-6666-6666-666666666666',
          suggestedQty: 1000,
          status: 'draft',
        ),
      ];

  Future<UserModel?> authenticateUserByPin(String pin) async {
    if (isConnected && _client != null) {
      try {
        final res = await _client!
            .from('users')
            .select()
            .eq('pin_code', pin)
            .maybeSingle();
        if (res != null) {
          return UserModel.fromJson(res);
        }
      } catch (_) {}
    }
    try {
      return mockUsers.firstWhere((u) => u.pinCode == pin);
    } catch (_) {
      return null;
    }
  }
}
