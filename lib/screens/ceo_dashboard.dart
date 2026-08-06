import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class CEODashboard extends StatefulWidget {
  const CEODashboard({super.key});

  @override
  State<CEODashboard> createState() => _CEODashboardState();
}

class _CEODashboardState extends State<CEODashboard> {
  int _activeTab = 0; // 0: Overview, 1: HR & Payroll Panel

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
                color: AppTheme.primary.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: AppTheme.primary, size: 22),
            ),
            const SizedBox(width: 10),
            Text(
              'MEDIOCARE PRO',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.5)),
              ),
              child: Text(
                'CEO EXECUTIVE PANEL',
                style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  appState.currentUser?.fullName ?? 'Dr. Vance Vastage',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: AppTheme.alertRed),
                  tooltip: 'Logout',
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
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Tab Navigation Bar (Overview vs HR & Payroll Panel)
            Row(
              children: [
                _buildTabButton(
                  index: 0,
                  label: 'EXECUTIVE OVERVIEW',
                  icon: Icons.dashboard_customize_outlined,
                ),
                const SizedBox(width: 12),
                _buildTabButton(
                  index: 1,
                  label: 'HR & PAYROLL (SAGE REPLACEMENT)',
                  icon: Icons.payments_outlined,
                  badge: appState.pendingPayrollCount > 0 ? '${appState.pendingPayrollCount} PENDING' : null,
                ),
              ],
            ),
            const SizedBox(height: 24),

            if (_activeTab == 0) ...[
              // EXECUTIVE OVERVIEW TAB
              _buildExecutiveKpiHeader(appState, currencyFormat),
              const SizedBox(height: 24),

              if (appState.monetizedVarianceTotal > 0)
                _buildMonetizedVarianceAlertCard(context, appState, currencyFormat),

              const SizedBox(height: 24),

              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 850) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildDualMetricCard(appState, currencyFormat),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: _buildBranchLeaderboardCard(appState, currencyFormat),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildDualMetricCard(appState, currencyFormat),
                        const SizedBox(height: 24),
                        _buildBranchLeaderboardCard(appState, currencyFormat),
                      ],
                    );
                  }
                },
              ),

              const SizedBox(height: 28),
              _buildLiveTransactionsTable(appState, currencyFormat),
            ] else ...[
              // HR & PAYROLL PANEL TAB (SAGE REPLACEMENT)
              _buildHrPayrollPanel(context, appState, currencyFormat),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({required int index, required String label, required IconData icon, String? badge}) {
    bool isSelected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.primaryLight : const Color(0xFF334155),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.black : AppTheme.textMuted),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : AppTheme.textMain,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : AppTheme.warningOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? AppTheme.primary : Colors.black,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // HR & PAYROLL PANEL MODULE
  Widget _buildHrPayrollPanel(BuildContext context, AppState appState, NumberFormat format) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HR KPI Summary Header
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AUTOMATED HR & PAYROLL ENGINE (SAGE REPLACEMENT)',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain),
                      ),
                      Text(
                        'Realtime salary calculation: Base Pay + POS Sales Commissions - Stock Variance Deductions.',
                        style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),

                  // M-Pesa B2C Bulk Disbursement Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appState.pendingPayrollCount > 0 ? AppTheme.primary : AppTheme.bgSurface,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: appState.pendingPayrollCount > 0
                        ? () => _showMpesaB2CDisbursementModal(context, appState, format)
                        : null,
                    icon: const Icon(Icons.send_to_mobile_rounded, color: Colors.black),
                    label: Text(
                      'DISBURSE VIA M-PESA B2C',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: Color(0xFF334155)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TOTAL PAYROLL PAYABLE', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                        const SizedBox(height: 4),
                        Text(format.format(appState.totalMonthlyPayrollPayable), style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryLight)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppTheme.bgSurface),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PENDING DISBURSEMENTS', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                          const SizedBox(height: 4),
                          Text('${appState.pendingPayrollCount} Staff Records', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.warningOrange)),
                        ],
                      ),
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppTheme.bgSurface),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('VARIANCE DEDUCTIONS RECOVERED', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                          const SizedBox(height: 4),
                          Text('-${format.format(appState.monetizedVarianceTotal)}', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.alertRed)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms),

        const SizedBox(height: 24),

        // Monthly Payslips Datatable
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MONTHLY PAYSLIP DATATABLE (AUGUST 2026)',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AppTheme.bgSurface),
                  columns: const [
                    DataColumn(label: Text('Employee Name & Role')),
                    DataColumn(label: Text('M-Pesa Phone')),
                    DataColumn(label: Text('Base Salary')),
                    DataColumn(label: Text('Earned Commissions')),
                    DataColumn(label: Text('Variance Deductions')),
                    DataColumn(label: Text('Net Payable')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: appState.payrollRecords.map((record) {
                    final user = appState.users.firstWhere((u) => u.userId == record.userId, orElse: () => UserModel(userId: '', branchId: '', fullName: 'Staff Member', role: 'cashier', pinCode: ''));
                    bool isPaid = record.status == 'paid';
                    bool hasDeduction = record.varianceDeductions > 0;

                    // Commission target calculations (Target = KES 5,000 commission)
                    double targetCommission = 5000.0;
                    double commProgress = (record.earnedCommissions / targetCommission).clamp(0.0, 1.0);

                    return DataRow(
                      cells: [
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(user.fullName, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(user.role.toUpperCase(), style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(Text(user.mpesaPhoneNumber, style: GoogleFonts.inter(fontSize: 12))),
                        DataCell(Text(format.format(record.basePay), style: GoogleFonts.inter())),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('+${format.format(record.earnedCommissions)}', style: GoogleFonts.inter(color: AppTheme.primaryLight, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: 80,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: commProgress,
                                    minHeight: 4,
                                    backgroundColor: AppTheme.bgSurface,
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            hasDeduction ? '-${format.format(record.varianceDeductions)}' : 'KES 0',
                            style: GoogleFonts.inter(
                              color: hasDeduction ? AppTheme.alertRed : AppTheme.textMuted,
                              fontWeight: hasDeduction ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            format.format(record.netPay),
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textMain),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isPaid ? AppTheme.primary.withValues(alpha: 0.2) : AppTheme.warningOrange.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              record.status.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isPaid ? AppTheme.primaryLight : AppTheme.warningOrange,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Executive Top KPI Cards Header
  Widget _buildExecutiveKpiHeader(AppState appState, NumberFormat format) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AGGREGATED SYSTEM REVENUE',
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 6),
                Text(
                  format.format(appState.totalDailyRevenue),
                  style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 45, color: AppTheme.bgSurface),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACTIVE DISPATCHES',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${appState.logistics.where((l) => l.status == 'in-transit').length} Deliveries En-Route',
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.accentCyan),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  // RED FLAG: Monetized Variance Alert Card
  Widget _buildMonetizedVarianceAlertCard(BuildContext context, AppState appState, NumberFormat format) {
    final flaggedList = appState.flaggedTransitVariances;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.alertRedBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.alertRed, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.alertRed.withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: 2,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.alertRed.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded, color: AppTheme.alertRed, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RED FLAG ALERT: MONETIZED TRANSIT VARIANCE DETECTED',
                      style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.alertRed),
                    ),
                    Text(
                      'Missing or unverified stock lost in-transit across active lorry deliveries.',
                      style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMain),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.alertRed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'VALUED AT: -${format.format(appState.monetizedVarianceTotal)}',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF7F1D1D)),
          const SizedBox(height: 10),

          Column(
            children: flaggedList.map((dispatch) {
              int missingQty = dispatch.expectedQty - dispatch.receivedQty;
              double unitPrice = (dispatch.itemPayload['unit_price'] as num?)?.toDouble() ?? 0.0;
              double missingVal = missingQty * unitPrice;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.alertRed.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_shipping_outlined, color: AppTheme.warningOrange, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dispatch.driverName,
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            'Item: ${dispatch.itemPayload['item_name']} | Expected: ${dispatch.expectedQty} | Received: ${dispatch.receivedQty} ($missingQty missing)',
                            style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '-${format.format(missingVal)}',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.alertRed, fontSize: 15),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().shake(duration: 500.ms);
  }

  // Dual Metric Card: M-Pesa STK Pushed vs Bank Settled
  Widget _buildDualMetricCard(AppState appState, NumberFormat format) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, color: AppTheme.accentCyan),
              const SizedBox(width: 10),
              Text(
                'M-PESA STK vs BANK SETTLED',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'M-Pesa STK Pushed',
                        style: GoogleFonts.inter(fontSize: 12, color: AppTheme.accentCyan, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        format.format(appState.totalStkPushed),
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bank Settled',
                        style: GoogleFonts.inter(fontSize: 12, color: AppTheme.primaryLight, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        format.format(appState.totalBankSettled),
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Animated Branch Performance Leaderboard
  Widget _buildBranchLeaderboardCard(AppState appState, NumberFormat format) {
    final board = appState.branchLeaderboard;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: AppTheme.warningOrange),
              const SizedBox(width: 10),
              Text(
                'BRANCH PERFORMANCE LEADERBOARD',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Column(
            children: board.asMap().entries.map((entry) {
              int rank = entry.key + 1;
              final data = entry.value;
              final Branch branch = data['branch'];
              double sales = data['sales'];
              double progress = data['progress'];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: rank == 1 ? AppTheme.warningOrange : AppTheme.bgSurface,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '#$rank',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: rank == 1 ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            branch.name,
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        Text(
                          format.format(sales),
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: AppTheme.bgSurface,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          rank == 1 ? AppTheme.primary : AppTheme.accentCyan,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Live Feed of M-Pesa Transactions Table
  Widget _buildLiveTransactionsTable(AppState appState, NumberFormat format) {
    final dateFormat = DateFormat('hh:mm a');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.receipt_long_outlined, color: AppTheme.primary),
                  const SizedBox(width: 10),
                  Text(
                    'LIVE M-PESA TRANSACTION STREAM',
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'REALTIME FEED',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: appState.transactions.length,
            separatorBuilder: (_, __) => const Divider(color: Color(0xFF334155)),
            itemBuilder: (context, index) {
              final tx = appState.transactions[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.bgSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.phone_android_rounded, color: AppTheme.accentCyan, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Receipt: ${tx.mpesaReceipt}',
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'Time: ${dateFormat.format(tx.timestamp)}',
                            style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          format.format(tx.amount),
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textMain),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tx.status == 'SETTLED'
                                ? AppTheme.primary.withValues(alpha: 0.2)
                                : AppTheme.accentCyan.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tx.status,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: tx.status == 'SETTLED' ? AppTheme.primaryLight : AppTheme.accentCyan,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Interactive M-Pesa B2C Bulk Disbursement Modal
  void _showMpesaB2CDisbursementModal(BuildContext context, AppState appState, NumberFormat format) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _MpesaB2CModal(appState: appState, format: format);
      },
    );
  }
}

class _MpesaB2CModal extends StatefulWidget {
  final AppState appState;
  final NumberFormat format;

  const _MpesaB2CModal({required this.appState, required this.format});

  @override
  State<_MpesaB2CModal> createState() => _MpesaB2CModalState();
}

class _MpesaB2CModalState extends State<_MpesaB2CModal> {
  bool _isDisbursing = true;

  @override
  void initState() {
    super.initState();
    _startB2cProcess();
  }

  Future<void> _startB2cProcess() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      await widget.appState.disbursePayrollMpesaB2C();
      setState(() {
        _isDisbursing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isDisbursing) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_to_mobile_rounded, color: AppTheme.primary, size: 48),
              ).animate(onPlay: (c) => c.repeat()).scaleXY(end: 1.1, duration: 800.ms, curve: Curves.easeInOut),
              const SizedBox(height: 20),
              Text(
                'EXECUTING M-PESA B2C BULK PAYOUT',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryLight),
              ),
              const SizedBox(height: 8),
              Text(
                'Processing direct mobile money transfer of ${widget.format.format(widget.appState.totalMonthlyPayrollPayable)} to ${widget.appState.pendingPayrollCount} employee accounts...',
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
                child: const Icon(Icons.check_circle_rounded, color: Colors.black, size: 48),
              ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 20),
              Text(
                'PAYROLL DISBURSED SUCCESSFULLY!',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'All pending staff payslips marked as PAID via M-Pesa B2C Bulk Gateway.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('DONE & RETURN'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
