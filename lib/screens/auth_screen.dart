import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'ceo_dashboard.dart';
import 'cashier_pos.dart';
import 'storekeeper_receiver.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  String _enteredPin = '';
  String? _errorMessage;

  void _onKeyPress(String digit) {
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += digit;
        _errorMessage = null;
      });

      if (_enteredPin.length == 4) {
        _submitPin();
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _errorMessage = null;
      });
    }
  }

  Future<void> _submitPin() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final success = await appState.loginWithPin(_enteredPin);

    if (success && mounted) {
      final role = appState.currentUser?.role;
      Widget targetScreen;
      if (role == 'ceo') {
        targetScreen = const CEODashboard();
      } else if (role == 'storekeeper') {
        targetScreen = const StorekeeperReceiver();
      } else {
        targetScreen = const CashierPOS();
      }

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => targetScreen,
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: child,
              ),
            );
          },
        ),
      );
    } else if (mounted) {
      setState(() {
        _errorMessage = 'Invalid Security PIN. Please try again.';
        _enteredPin = '';
      });
    }
  }

  void _quickSelectRole(String pin) {
    setState(() {
      _enteredPin = pin;
      _errorMessage = null;
    });
    _submitPin();
  }

  @override
  Widget build(BuildContext meContext) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Brand Logo & Title
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primary, width: 2),
                    ),
                    child: const Icon(
                      Icons.local_pharmacy_rounded,
                      color: AppTheme.primary,
                      size: 38,
                    ),
                  ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  Text(
                    'MEDIOCARE PRO',
                    style: GoogleFonts.outfit(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppTheme.textMain,
                    ),
                  ).animate().fadeIn(delay: 100.ms),
                  Text(
                    'Multi-Branch Wholesale Pharmacy SaaS',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppTheme.primaryLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 32),

                  // PIN Card Container
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF334155), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'ENTER SECURITY PIN',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 4 Dots Pin Display
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            bool isFilled = index < _enteredPin.length;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 10),
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isFilled ? AppTheme.primary : AppTheme.bgSurface,
                                border: Border.all(
                                  color: isFilled ? AppTheme.primaryLight : AppTheme.textMuted,
                                  width: 2,
                                ),
                                boxShadow: isFilled
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primary.withOpacity(0.6),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        )
                                      ]
                                    : [],
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),

                        if (_errorMessage != null)
                          Text(
                            _errorMessage!,
                            style: GoogleFonts.inter(
                              color: AppTheme.alertRed,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ).animate().shake(),

                        const SizedBox(height: 24),

                        // Numeric Keypad Grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 1.4,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: 12,
                          itemBuilder: (context, index) {
                            if (index == 9) {
                              return const SizedBox(); // Empty space bottom left
                            }
                            if (index == 10) {
                              return _buildKeypadButton(
                                label: '0',
                                onTap: () => _onKeyPress('0'),
                              );
                            }
                            if (index == 11) {
                              return _buildKeypadButton(
                                child: const Icon(Icons.backspace_outlined, color: AppTheme.textMuted),
                                onTap: _onBackspace,
                              );
                            }
                            final digit = (index + 1).toString();
                            return _buildKeypadButton(
                              label: digit,
                              onTap: () => _onKeyPress(digit),
                            );
                          },
                        ),
                      ],
                    ),
                  ).animate().slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOutCubic),

                  const SizedBox(height: 28),

                  // Quick Access Role Demo Shortcuts
                  Text(
                    'PITCH DEMO QUICK LOGIN:',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildRolePill('CEO (1111)', AppTheme.primary, () => _quickSelectRole('1111')),
                      const SizedBox(width: 8),
                      _buildRolePill('Cashier (2222)', AppTheme.accentCyan, () => _quickSelectRole('2222')),
                      const SizedBox(width: 8),
                      _buildRolePill('Storekeeper (3333)', AppTheme.accentIndigo, () => _quickSelectRole('3333')),
                    ],
                  ).animate().fadeIn(delay: 500.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadButton({String? label, Widget? child, required VoidCallback onTap}) {
    return Material(
      color: AppTheme.bgSurface.withOpacity(0.5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        splashColor: AppTheme.primary.withOpacity(0.3),
        child: Center(
          child: child ??
              Text(
                label!,
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
        ),
      ),
    );
  }

  Widget _buildRolePill(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.6), width: 1),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
