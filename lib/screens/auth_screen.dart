import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart' as app_auth;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Google Sign In ──────────────────────────────────────────────────────────
  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final authProvider =
        Provider.of<app_auth.AuthProvider>(context, listen: false);
    await authProvider.signInWithGoogle();
    if (authProvider.errorMessage != null && context.mounted) {
      _showSnackbar(context, authProvider.errorMessage!);
    }
  }

  // ── Phone Sign In ───────────────────────────────────────────────────────────
  void _showPhoneDialog(BuildContext context) {
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => _PhoneDialog(phoneController: phoneCtrl),
    );
  }

  void _showSnackbar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<app_auth.AuthProvider>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ── Firebase flame icon ─────────────────────────────────
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF6D00).withValues(alpha: 0.4),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🔥',
                            style: TextStyle(fontSize: 64),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // ── Title ───────────────────────────────────────────────
                      Text(
                        'Welcome to Kart',
                        style: GoogleFonts.poppins(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to start ordering',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Colors.white60,
                        ),
                      ),
                      const SizedBox(height: 52),

                      // ── Google Button ───────────────────────────────────────
                      authProvider.isLoading
                          ? const CircularProgressIndicator(
                              color: Color(0xFF4285F4))
                          : Column(
                              children: [
                                _AuthButton(
                                  label: 'Continue with Google',
                                  color: const Color(0xFF4285F4),
                                  icon: _GoogleIcon(),
                                  onTap: () => _handleGoogleSignIn(context),
                                ),
                                const SizedBox(height: 16),
                                _AuthButton(
                                  label: 'Continue with Phone',
                                  color: const Color(0xFF2ECC71),
                                  icon: const Icon(Icons.phone,
                                      color: Colors.white, size: 20),
                                  onTap: () => _showPhoneDialog(context),
                                ),
                              ],
                            ),
                      const SizedBox(height: 40),
                      Text(
                        'By continuing, you agree to our Terms & Privacy Policy',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Auth Button ───────────────────────────────────────────────────────────────
class _AuthButton extends StatefulWidget {
  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;

  const _AuthButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_AuthButton> createState() => _AuthButtonState();
}

class _AuthButtonState extends State<_AuthButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withValues(alpha: 0.85)
                : widget.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.4),
                blurRadius: _hovered ? 20 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.icon,
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Google "G" Icon ───────────────────────────────────────────────────────────
class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text(
          'G',
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// ── Phone Dialog ──────────────────────────────────────────────────────────────
class _PhoneDialog extends StatefulWidget {
  final TextEditingController phoneController;

  const _PhoneDialog({required this.phoneController});

  @override
  State<_PhoneDialog> createState() => _PhoneDialogState();
}

class _PhoneDialogState extends State<_PhoneDialog> {
  bool _otpSent = false;
  bool _loading = false;
  String? _error;
  final _otpCtrl = TextEditingController();

  Future<void> _sendOtp(BuildContext context) async {
    final phone = widget.phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() => _error = 'Enter a valid phone number');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final authProvider =
        Provider.of<app_auth.AuthProvider>(context, listen: false);

    await authProvider.verifyPhoneNumber(
      phoneNumber: phone,
      onCodeSent: (verificationId) {
        if (!mounted) return;
        setState(() {
          _otpSent = true;
          _loading = false;
        });
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            _error = error;
            _loading = false;
          });
        }
      },
    );
  }

  Future<void> _verifyOtp(BuildContext context) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final authProvider =
        Provider.of<app_auth.AuthProvider>(context, listen: false);
    final navigator = Navigator.of(context);
    final success = await authProvider.signInWithOtp(_otpCtrl.text.trim());
    if (!success && mounted) {
      setState(() {
        _error = 'Invalid OTP. Please try again.';
        _loading = false;
      });
    } else if (mounted) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1e2a3a),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        _otpSent ? 'Enter OTP' : 'Phone Number',
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_otpSent)
            TextField(
              controller: widget.phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '+91 9876543210',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon:
                    const Icon(Icons.phone, color: Color(0xFF2ECC71)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFF2ECC71)),
                ),
              ),
            ),
          if (_otpSent)
            TextField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              maxLength: 6,
              decoration: InputDecoration(
                hintText: '6-digit OTP',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon:
                    const Icon(Icons.lock, color: Color(0xFF2ECC71)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFF2ECC71)),
                ),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel',
              style: GoogleFonts.poppins(color: Colors.white54)),
        ),
        _loading
            ? const Padding(
                padding: EdgeInsets.all(8.0),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFF2ECC71))),
              )
            : ElevatedButton(
                onPressed: () =>
                    _otpSent ? _verifyOtp(context) : _sendOtp(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  _otpSent ? 'Verify' : 'Send OTP',
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
      ],
    );
  }
}
