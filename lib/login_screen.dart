import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'auth_service.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _showPinLogin = false;

  @override
  void initState() {
    super.initState();
    _checkForPin();
  }

  Future<void> _checkForPin() async {
    final hasPin = await _authService.hasPin();
    if (mounted) {
      setState(() {
        _showPinLogin = hasPin;
      });
    }
  }

  Future<void> _handleLogin() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError('Please enter both username and password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await _authService.login(
        _usernameController.text,
        _passwordController.text,
      );

      if (success) {
        _showSuccess('Login successful!');
        widget.onLoginSuccess();
      } else {
        _showError('Invalid username or password');
      }
    } catch (e) {
      _showError('An unexpected error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handlePinLogin() async {
    if (_pinController.text.isEmpty) {
      _showError('Please enter your PIN');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await _authService.loginWithPin(_pinController.text);
      if (success) {
        _showSuccess('Welcome back!');
        widget.onLoginSuccess();
      } else {
        _showError('Invalid PIN');
        _pinController.clear();
      }
    } catch (e) {
      _showError('Error validating PIN');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: LedgerColors.ledgerRust,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: LedgerColors.ledgerGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool get dark => widget.isDarkMode;

  @override
  Widget build(BuildContext context) {
    final bg = dark ? LedgerColors.paperDark : LedgerColors.paper;
    final textColor = dark ? Colors.white : LedgerColors.navy;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 60),
                // Logo Section
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/logobg.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Betta Bank',
                        style: TextStyle(
                          fontFamily: LedgerColors.displayFont,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'SECURE BANKING • EST 2023',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: LedgerColors.brassDim,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Form Section (Navy Card like Profile)
                if (!_showPinLogin) _buildLoginForm() else _buildPinLoginForm(),

                const SizedBox(height: 32),

                // Footer Actions
                Text(
                  _showPinLogin ? 'Forgotten your PIN?' : 'Need quick access?',
                  style: TextStyle(
                    color: dark ? LedgerColors.inkFaint : LedgerColors.navy.withOpacity(0.5),
                    fontSize: 13,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showPinLogin = !_showPinLogin;
                      _pinController.clear();
                    });
                  },
                  child: Text(
                    _showPinLogin ? 'Use Password instead' : 'Sign in with security PIN',
                    style: const TextStyle(
                      color: LedgerColors.brassDim,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                IconButton(
                  onPressed: widget.onThemeToggle,
                  icon: Icon(
                    dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    color: LedgerColors.brassDim,
                  ),
                  tooltip: 'Toggle appearance',
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LedgerColors.navy, // Matching the profile balance card
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME BACK',
            style: TextStyle(
              color: LedgerColors.brass,
              fontSize: 12,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Authorized access only',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),
          _buildTextField(
            controller: _usernameController,
            label: 'Email / Username',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 20),
          _buildTextField(
            controller: _passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            isPassword: true,
            obscureText: _obscurePassword,
            onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          const SizedBox(height: 36),
          _buildSubmitButton(
            onPressed: _isLoading ? null : _handleLogin,
            label: 'SIGN IN',
          ),
        ],
      ),
    );
  }

  Widget _buildPinLoginForm() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LedgerColors.navy,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SECURITY PIN',
            style: TextStyle(
              color: LedgerColors.brass,
              fontSize: 12,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your unlock code',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _pinController,
            obscureText: true,
            maxLength: 4,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              letterSpacing: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), letterSpacing: 22),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: LedgerColors.brass, width: 2),
              ),
            ),
            onSubmitted: (_) => _handlePinLogin(),
          ),
          const SizedBox(height: 36),
          _buildSubmitButton(
            onPressed: _isLoading ? null : _handlePinLogin,
            label: 'UNLOCK WALLET',
            icon: Icons.fingerprint,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
        prefixIcon: Icon(icon, color: LedgerColors.brass, size: 20),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.white.withOpacity(0.4),
            size: 20,
          ),
          onPressed: onToggleVisibility,
        )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LedgerColors.brass, width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
      ),
    );
  }

  Widget _buildSubmitButton({
    required VoidCallback? onPressed,
    required String label,
    IconData? icon,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: LedgerColors.brass,
          foregroundColor: LedgerColors.navy,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(LedgerColors.navy),
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}
