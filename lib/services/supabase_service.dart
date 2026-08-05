import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool isConnected = false;
  SupabaseClient? _client;

  // Initialize Supabase with custom URL and anon key, fallback gracefully if invalid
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
        ),
        UserModel(
          userId: 'u2222222-2222-2222-2222-222222222222',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          fullName: 'Sarah Jenkins (Nairobi Cashier)',
          role: 'cashier',
          pinCode: '2222',
        ),
        UserModel(
          userId: 'u3333333-3333-3333-3333-333333333333',
          branchId: 'b1111111-1111-1111-1111-111111111111',
          fullName: 'David Omondi (Storekeeper)',
          role: 'storekeeper',
          pinCode: '3333',
        ),
      ];

  List<InventoryItem> get mockInventory => [
        InventoryItem(
          itemId: 'i1111111-1111-1111-1111-111111111111',
          name: 'Augmentin 625mg (Pack of 14)',
          totalStock: 2500,
          unitPrice: 900.00,
          category: 'Antibiotics',
        ),
        InventoryItem(
          itemId: 'i2222222-2222-2222-2222-222222222222',
          name: 'Amoxicillin 500mg (Box 100s)',
          totalStock: 4800,
          unitPrice: 450.00,
          category: 'Antibiotics',
        ),
        InventoryItem(
          itemId: 'i3333333-3333-3333-3333-333333333333',
          name: 'Paracetamol Extra 500mg (Box 100s)',
          totalStock: 12000,
          unitPrice: 180.00,
          category: 'Analgesics',
        ),
        InventoryItem(
          itemId: 'i4444444-4444-4444-4444-444444444444',
          name: 'Ciprofloxacin 500mg (Box 100s)',
          totalStock: 3100,
          unitPrice: 620.00,
          category: 'Antibiotics',
        ),
        InventoryItem(
          itemId: 'i5555555-5555-5555-5555-555555555555',
          name: 'Ventolin Evohaler 100mcg',
          totalStock: 1400,
          unitPrice: 850.00,
          category: 'Respiratory',
        ),
        InventoryItem(
          itemId: 'i6666666-6666-6666-6666-666666666666',
          name: 'Insulin Glargine 100 IU/ml Pen',
          totalStock: 600,
          unitPrice: 2400.00,
          category: 'Diabetes Care',
        ),
        InventoryItem(
          itemId: 'i7777777-7777-7777-7777-777777777777',
          name: 'Omeprazole 20mg (Box 100s)',
          totalStock: 5000,
          unitPrice: 350.00,
          category: 'Gastrointestinal',
        ),
        InventoryItem(
          itemId: 'i8888888-8888-8888-8888-888888888888',
          name: 'Azithromycin 500mg (Pack 3s)',
          totalStock: 3500,
          unitPrice: 320.00,
          category: 'Antibiotics',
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
        PharmacyTransaction(
          transactionId: 't3333333-3333-3333-3333-333333333333',
          branchId: 'b2222222-2222-2222-2222-222222222222',
          cashierId: 'u4444444-4444-4444-4444-444444444444',
          amount: 93500.00,
          mpesaReceipt: 'QFH11482Z3',
          status: 'COMPLETED',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        PharmacyTransaction(
          transactionId: 't4444444-4444-4444-4444-444444444444',
          branchId: 'b3333333-3333-3333-3333-333333333333',
          cashierId: null,
          amount: 64200.00,
          mpesaReceipt: 'QFH33910W2',
          status: 'SETTLED',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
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
        LogisticsDispatch(
          dispatchId: 'd2222222-2222-2222-2222-222222222222',
          driverName: 'Peter Otieno (Lorry KDB 114C)',
          branchDestination: 'b2222222-2222-2222-2222-222222222222',
          itemPayload: {
            'item_id': 'i2222222-2222-2222-2222-222222222222',
            'item_name': 'Amoxicillin 500mg (Box 100s)',
            'unit_price': 450.00
          },
          status: 'in-transit',
          varianceAlert: false,
          expectedQty: 500,
          receivedQty: 500,
          notes: 'En-route to Mombasa Nyali Hub.',
        ),
        LogisticsDispatch(
          dispatchId: 'd3333333-3333-3333-3333-333333333333',
          driverName: 'Wycliffe Kiprop (Lorry KDC 771E)',
          branchDestination: 'b3333333-3333-3333-3333-333333333333',
          itemPayload: {
            'item_id': 'i3333333-3333-3333-3333-333333333333',
            'item_name': 'Paracetamol Extra 500mg',
            'unit_price': 180.00
          },
          status: 'received',
          varianceAlert: false,
          expectedQty: 1000,
          receivedQty: 1000,
          notes: 'Verified & received full batch in Kisumu.',
        ),
      ];

  // PIN Authentication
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
    // Fallback to local mock users
    try {
      return mockUsers.firstWhere((u) => u.pinCode == pin);
    } catch (_) {
      return null;
    }
  }
}
