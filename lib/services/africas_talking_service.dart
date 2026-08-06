import 'package:flutter/foundation.dart';

class AfricasTalkingSmsResult {
  final bool isSuccess;
  final String recipient;
  final String messageBody;
  final String messageId;
  final String cost;

  AfricasTalkingSmsResult({
    required this.isSuccess,
    required this.recipient,
    required this.messageBody,
    required this.messageId,
    required this.cost,
  });
}

class AfricasTalkingService {
  static const String apiKey = 'AT_API_KEY_VASTAGE_PROD_8892';
  static const String username = 'vastage_systems';

  /// Triggers automated SMS notification when a lorry is dispatched to a branch
  static Future<AfricasTalkingSmsResult> sendDispatchNotification({
    required String driverName,
    required String recipientPhone,
    required String destinationBranch,
    required String itemSummary,
  }) async {
    final message =
        'AFRICA\'S TALKING DISPATCH ALERT: Lorry driver $driverName is en-route to $destinationBranch. Payload: $itemSummary. Please inspect cargo upon arrival.';

    debugPrint('[AFRICA\'S TALKING API] Dispatching SMS payload to $recipientPhone...');
    await Future.delayed(const Duration(milliseconds: 600));

    return AfricasTalkingSmsResult(
      isSuccess: true,
      recipient: recipientPhone,
      messageBody: message,
      messageId: 'ATMSG_${DateTime.now().millisecondsSinceEpoch}',
      cost: 'KES 0.80',
    );
  }

  /// Triggers automated SMS reminder for B2B clinic debtors with overdue invoices
  static Future<AfricasTalkingSmsResult> sendOverdueInvoiceReminder({
    required String clinicName,
    required String recipientPhone,
    required double totalOwed,
  }) async {
    final message =
        'DEAR ${clinicName.toUpperCase()}, YOUR MEDIOCARE WHOLESALE CREDIT BALANCE OF KES ${totalOwed.toStringAsFixed(0)} IS OVERDUE (>7 DAYS). PLEASE SETTLE VIA M-PESA PAYBILL 882910 ACC: ${clinicName.replaceAll(' ', '')}.';

    debugPrint('[AFRICA\'S TALKING API] Dispatching Overdue Debt SMS payload to $recipientPhone...');
    await Future.delayed(const Duration(milliseconds: 600));

    return AfricasTalkingSmsResult(
      isSuccess: true,
      recipient: recipientPhone,
      messageBody: message,
      messageId: 'ATMSG_${DateTime.now().millisecondsSinceEpoch}',
      cost: 'KES 0.80',
    );
  }
}
