import 'package:flutter/material.dart';
import 'app_theme.dart' show LedgerColors, DashedLinePainter;
import 'main.dart';
import 'auth_service.dart';

class ProfileScreen extends StatelessWidget {
  final double balance;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<double> onBalanceChanged;
  final VoidCallback onLogout;  // Add this parameter

  const ProfileScreen({
    super.key,
    required this.balance,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onBalanceChanged,
    required this.onLogout,  // Add this required parameter
  });

  // Formats a number as currency
  String _formatCurrency(double amount) {
    final String wholePart = amount.truncate().toString();
    final String decimalPart =
    (amount - amount.truncate()).abs().toStringAsFixed(2).substring(2);

    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < wholePart.length; i++) {
      final int positionFromEnd = wholePart.length - i;
      buffer.write(wholePart[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return '\$$buffer.$decimalPart';
  }

  bool get dark => isDarkMode;

  @override
  Widget build(BuildContext context) {
    final bg = dark ? LedgerColors.paperDark : LedgerColors.paper;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'My Account',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: 0.2,
            color: dark ? LedgerColors.paper : LedgerColors.navy,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: dark ? LedgerColors.brass : LedgerColors.navy,
            ),
            tooltip: 'Toggle dark mode',
            onPressed: onToggleTheme,
          ),
          // Add Logout Button
          IconButton(
            icon: Icon(
              Icons.logout_outlined,
              color: dark ? LedgerColors.ledgerRust : Colors.red.withOpacity(0.7),
            ),
            tooltip: 'Logout',
            onPressed: () => _showLogoutDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 20),
            _buildBalanceCard(context),
            const SizedBox(height: 24),
            _buildQuickActions(context),
            const SizedBox(height: 24),
            _buildAccountDetailsCard(context),
          ],
        ),
      ),
    );
  }

  // ==================== LOGOUT DIALOG ====================
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
        title: Row(
          children: [
            Icon(
              Icons.logout_outlined,
              color: dark ? LedgerColors.ledgerRust : Colors.red.withOpacity(0.7),
            ),
            const SizedBox(width: 10),
            Text(
              'Logout',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: dark ? LedgerColors.paper : LedgerColors.navy,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Are you sure you want to logout?',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (dark ? LedgerColors.ledgerRust : Colors.red).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: dark ? LedgerColors.ledgerRust : Colors.red.withOpacity(0.7),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You will need to login again to access your account',
                      style: TextStyle(
                        fontSize: 12,
                        color: dark
                            ? LedgerColors.paper.withOpacity(0.85)
                            : LedgerColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: dark
                    ? LedgerColors.inkFaint
                    : LedgerColors.navy.withOpacity(0.6),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Call the logout function
              onLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: dark ? LedgerColors.ledgerRust : Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  // ==================== PROFILE HEADER ====================
  Widget _buildProfileHeader(BuildContext context) {
    // Get user data from auth service
    final authService = AuthService();
    String userName = 'Group2';
    String accountNumber = '4521 7788 0093';

    // Try to get user data asynchronously (but we'll just show loading state or use defaults)
    // You can also make this a FutureBuilder if you want to show loading

    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: LedgerColors.brass, width: 1.4),
            color: dark ? LedgerColors.surfaceDark : Colors.white,
          ),
          child: Icon(
            Icons.account_balance_outlined,
            size: 28,
            color: LedgerColors.brass,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Acct. No. $accountNumber',
                style: TextStyle(
                  fontSize: 12.5,
                  letterSpacing: 0.3,
                  color: dark
                      ? LedgerColors.inkFaint
                      : LedgerColors.navy.withOpacity(0.55),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            border: Border.all(
              color: LedgerColors.ledgerGreen.withOpacity(0.5),
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_outlined, size: 13, color: LedgerColors.ledgerGreen),
              const SizedBox(width: 5),
              Text(
                'SAVINGS',
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 0.8,
                  color: LedgerColors.ledgerGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== BALANCE CARD ====================
  Widget _buildBalanceCard(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          decoration: BoxDecoration(
            color: LedgerColors.navy,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(dark ? 0.45 : 0.18),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CURRENT BALANCE',
                    style: TextStyle(
                      color: LedgerColors.brass,
                      fontSize: 11.5,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(Icons.account_balance_wallet_outlined,
                      color: LedgerColors.brass, size: 18),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _formatCurrency(balance),
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 1,
                child: CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: DashedLinePainter(color: Colors.white24),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Available for withdrawal',
                style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12.5),
              ),
            ],
          ),
        ),
        Positioned(
          top: -8,
          right: 18,
          child: Container(
            width: 28,
            height: 20,
            decoration: const BoxDecoration(
              color: LedgerColors.brass,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(3),
                bottomRight: Radius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== QUICK ACTIONS ====================
  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _QuickActionData(Icons.send_outlined, 'Transfer', () => _showTransferDialog(context)),
      _QuickActionData(Icons.qr_code_2_outlined, 'QR Pay', () => _showQRPayDialog(context)),
      _QuickActionData(Icons.receipt_long_outlined, 'Bills', () => _showBillsDialog(context)),
      _QuickActionData(Icons.apps_outlined, 'More', () => _showMoreOptions(context)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quick Actions',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: dark ? LedgerColors.paper : LedgerColors.navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: actions.map((a) => _buildQuickActionItem(context, a)).toList(),
        ),
      ],
    );
  }

  Widget _buildQuickActionItem(BuildContext context, _QuickActionData action) {
    return InkWell(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dark ? LedgerColors.surfaceDark : Colors.white,
                border: Border.all(color: LedgerColors.brass.withOpacity(0.55), width: 1.2),
              ),
              child: Icon(action.icon, color: LedgerColors.brass, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: dark
                    ? LedgerColors.paper.withOpacity(0.85)
                    : LedgerColors.navy.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== ACCOUNT DETAILS ====================
  Widget _buildAccountDetailsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? LedgerColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Details',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: dark ? LedgerColors.paper : LedgerColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(Icons.badge_outlined, 'Account Type', 'Savings'),
          _divider(),
          _buildDetailRow(Icons.location_city_outlined, 'Branch', 'Phnom Penh Main'),
          _divider(),
          _buildDetailRow(Icons.calendar_today_outlined, 'Member Since', 'Jan 2023'),
        ],
      ),
    );
  }

  Widget _divider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Divider(height: 1, color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
  );

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 19, color: LedgerColors.brassDim),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
              fontSize: 14,
              color: dark ? LedgerColors.inkFaint : LedgerColors.navy.withOpacity(0.55)),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: dark ? LedgerColors.paper : LedgerColors.navy,
          ),
        ),
      ],
    );
  }

  // ==================== DIALOG CHROME ====================
  ShapeBorder _dialogShape() => RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  TextStyle _dialogTitleStyle() => TextStyle(
    fontFamily: 'Georgia',
    fontWeight: FontWeight.w700,
    fontSize: 18,
    color: dark ? LedgerColors.paper : LedgerColors.navy,
  );

  InputDecoration _fieldDecoration(String label, {String? prefixText}) {
    return InputDecoration(
      labelText: label,
      prefixText: prefixText,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: LedgerColors.brass, width: 1.6),
      ),
    );
  }

  // ==================== TRANSFER FUNCTION ====================
  void _showTransferDialog(BuildContext context) {
    final amountController = TextEditingController();
    final recipientController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: _dialogShape(),
        backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
        title: Row(
          children: [
            const Icon(Icons.send_outlined, color: LedgerColors.brass),
            const SizedBox(width: 10),
            Text('Transfer Money', style: _dialogTitleStyle()),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LedgerColors.navy.withOpacity(dark ? 0.3 : 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Balance',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: dark ? LedgerColors.paper : LedgerColors.navy,
                      ),
                    ),
                    Text(
                      _formatCurrency(balance),
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: LedgerColors.brassDim,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                decoration: _fieldDecoration('Amount', prefixText: '\$ '),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: recipientController,
                decoration: _fieldDecoration('Recipient Account'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: _fieldDecoration('Description (Optional)'),
                textInputAction: TextInputAction.done,
              ),
              ValueListenableBuilder(
                valueListenable: amountController,
                builder: (context, TextEditingValue value, child) {
                  if (value.text.isNotEmpty) {
                    final amount = double.tryParse(value.text);
                    if (amount != null && amount > balance) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: LedgerColors.ledgerRust, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Insufficient balance — you have ${_formatCurrency(balance)}',
                                style: const TextStyle(
                                    color: LedgerColors.ledgerRust, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: dark
                        ? LedgerColors.inkFaint
                        : LedgerColors.navy.withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              final amountText = amountController.text.trim();
              if (amountText.isEmpty) {
                _showSnack(context, 'Enter an amount', LedgerColors.ledgerRust);
                return;
              }

              final amount = double.tryParse(amountText);
              if (amount == null || amount <= 0) {
                _showSnack(context, 'Enter a valid amount', LedgerColors.ledgerRust);
                return;
              }

              if (amount > balance) {
                _showSnack(context,
                    'Insufficient balance — you have ${_formatCurrency(balance)}',
                    LedgerColors.ledgerRust);
                return;
              }

              final recipient = recipientController.text.trim();
              if (recipient.isEmpty) {
                _showSnack(context, 'Enter a recipient account', LedgerColors.ledgerRust);
                return;
              }

              Navigator.pop(context);
              _showTransferConfirmation(
                  context, amount, recipient, descriptionController.text.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: LedgerColors.navy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showTransferConfirmation(
      BuildContext context, double amount, String recipient, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: _dialogShape(),
        backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
        title: Text('Confirm Transfer', style: _dialogTitleStyle()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _confirmRow('Amount', '\$${amount.toStringAsFixed(2)}'),
            const SizedBox(height: 6),
            _confirmRow('To', recipient),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 6),
              _confirmRow('Description', description),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LedgerColors.brass.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: LedgerColors.brassDim, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This transfer will be processed immediately',
                      style: TextStyle(
                          fontSize: 12,
                          color: dark
                              ? LedgerColors.paper.withOpacity(0.85)
                              : LedgerColors.navy),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: dark
                        ? LedgerColors.inkFaint
                        : LedgerColors.navy.withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final newBalance = balance - amount;
              onBalanceChanged(newBalance);
              _showSnack(context,
                  '\$${amount.toStringAsFixed(2)} transferred to $recipient',
                  LedgerColors.ledgerGreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: LedgerColors.ledgerGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Widget _confirmRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(label,
              style: TextStyle(
                  color: dark
                      ? LedgerColors.inkFaint
                      : LedgerColors.navy.withOpacity(0.55),
                  fontSize: 13)),
        ),
        Expanded(
          child: Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                  fontSize: 13)),
        ),
      ],
    );
  }

  // ==================== OTHER QUICK ACTIONS ====================
  void _showQRPayDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: dark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: LedgerColors.brass, width: 1.4),
              ),
              child: Icon(Icons.qr_code_2_outlined, size: 40, color: LedgerColors.brass),
            ),
            const SizedBox(height: 18),
            Text('Scan QR Code to Pay', style: _dialogTitleStyle()),
            const SizedBox(height: 8),
            Text(
              'Position the QR code within the frame to scan',
              style: TextStyle(
                  color: dark
                      ? LedgerColors.inkFaint
                      : LedgerColors.navy.withOpacity(0.55)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _showSnack(context, 'QR scanner opened', LedgerColors.navy);
              },
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: LedgerColors.navy,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: TextStyle(
                      color: dark
                          ? LedgerColors.inkFaint
                          : LedgerColors.navy.withOpacity(0.6))),
            ),
          ],
        ),
      ),
    );
  }

  void _showBillsDialog(BuildContext context) {
    final bills = [
      (Icons.bolt_outlined, 'Electricity', 45.00),
      (Icons.water_drop_outlined, 'Water', 23.50),
      (Icons.wifi_outlined, 'Internet', 35.00),
      (Icons.phone_android_outlined, 'Mobile', 15.00),
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: _dialogShape(),
        backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
        title: Row(
          children: [
            const Icon(Icons.receipt_long_outlined, color: LedgerColors.brass),
            const SizedBox(width: 10),
            Text('Pay Bills', style: _dialogTitleStyle()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: bills.map((b) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(b.$1, color: LedgerColors.brassDim),
              title: Text(b.$2,
                  style: TextStyle(
                      color: dark ? LedgerColors.paper : LedgerColors.navy)),
              trailing: Text(
                '\$${b.$3.toStringAsFixed(2)}',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: dark ? LedgerColors.paper : LedgerColors.navy),
              ),
              onTap: () {
                Navigator.pop(context);
                _showPaymentConfirmation(context, b.$2, b.$3);
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close',
                style: TextStyle(
                    color: dark
                        ? LedgerColors.inkFaint
                        : LedgerColors.navy.withOpacity(0.6))),
          ),
        ],
      ),
    );
  }

  void _showPaymentConfirmation(BuildContext context, String bill, double amount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: _dialogShape(),
        backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
        title: Text('Confirm Payment', style: _dialogTitleStyle()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _confirmRow('Bill', bill),
            const SizedBox(height: 6),
            _confirmRow('Amount', '\$${amount.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            Text(
              'Confirm to pay this bill?',
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: dark ? LedgerColors.paper : LedgerColors.navy),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: dark
                        ? LedgerColors.inkFaint
                        : LedgerColors.navy.withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              final newBalance = balance - amount;
              onBalanceChanged(newBalance);
              Navigator.pop(context);
              _showSnack(context, '\$${amount.toStringAsFixed(2)} paid for $bill',
                  LedgerColors.ledgerGreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: LedgerColors.brassDim,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // ==================== MORE OPTIONS ====================
  void _showMoreOptions(BuildContext context) {
    final options = [
      (_MoreOptionData(Icons.history, 'History', () => _navigateToHistory(context))),
      (_MoreOptionData(Icons.credit_card_outlined, 'Cards', () => _showCardsScreen(context))),
      (_MoreOptionData(Icons.savings_outlined, 'Savings', () => _showSavingsScreen(context))),
      (_MoreOptionData(Icons.swap_horiz, 'Exchange', () => _showExchangeScreen(context))),
      (_MoreOptionData(Icons.notifications_outlined, 'Alerts', () => _showAlertsScreen(context))),
      (_MoreOptionData(Icons.settings_outlined, 'Settings', () => _showSettingsScreen(context))),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: dark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('More Options', style: _dialogTitleStyle()),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Close',
                      style: TextStyle(
                          color: dark
                              ? LedgerColors.inkFaint
                              : LedgerColors.navy.withOpacity(0.6))),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              physics: const NeverScrollableScrollPhysics(),
              children: options.map((o) => _buildMoreOptionItem(context, o)).toList(),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreOptionItem(BuildContext context, _MoreOptionData option) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        option.onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: LedgerColors.brass.withOpacity(0.35)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(option.icon, color: LedgerColors.brassDim, size: 24),
            const SizedBox(height: 6),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 11,
                color: dark
                    ? LedgerColors.paper.withOpacity(0.85)
                    : LedgerColors.navy.withOpacity(0.75),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== NAVIGATE TO HISTORY ====================
  void _navigateToHistory(BuildContext context) {
    final homeNavigator = context.findAncestorStateOfType<HomeNavigatorState>();
    if (homeNavigator != null) {
      homeNavigator.selectTab(2);
    } else {
      _showSnack(context, 'Switching to History...', LedgerColors.brassDim);
    }
  }

  // ==================== MORE OPTIONS SCREENS ====================
  void _showCardsScreen(BuildContext context) {
    final cards = [
      _CardData('Visa Platinum', '**** 4532', '12/26', LedgerColors.brassDim),
      _CardData('Mastercard Gold', '**** 7890', '08/25', LedgerColors.navy),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
          appBar: AppBar(
            backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
            elevation: 0,
            title: Text('My Cards',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                )),
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: dark ? LedgerColors.paper : LedgerColors.navy),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...cards.map((card) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [card.color, card.color.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            card.type,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(
                            card.type.contains('Visa')
                                ? Icons.credit_card
                                : Icons.credit_card,
                            color: Colors.white,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        card.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'EXPIRES',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                              Text(
                                card.expiry,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )).toList(),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showSnack(context, 'Add new card feature coming soon',
                        LedgerColors.brassDim);
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add New Card'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LedgerColors.brassDim,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSavingsScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
          appBar: AppBar(
            backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
            elevation: 0,
            title: Text('Savings Goals',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                )),
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: dark ? LedgerColors.paper : LedgerColors.navy),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSavingsGoal('Vacation Fund', 2500, 5000, 0.5),
                const SizedBox(height: 16),
                _buildSavingsGoal('Emergency Fund', 8000, 10000, 0.8),
                const SizedBox(height: 16),
                _buildSavingsGoal('New Car', 3500, 15000, 0.23),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showSnack(context, 'Create new savings goal feature coming soon',
                        LedgerColors.brassDim);
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Create New Goal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LedgerColors.brassDim,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavingsGoal(String name, double current, double target, double progress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? LedgerColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: LedgerColors.brassDim,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: dark ? Colors.white12 : Colors.black12,
              color: LedgerColors.brassDim,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatCurrency(current),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                ),
              ),
              Text(
                'Target: ${_formatCurrency(target)}',
                style: TextStyle(
                  color: dark
                      ? LedgerColors.inkFaint
                      : LedgerColors.navy.withOpacity(0.55),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showExchangeScreen(BuildContext context) {
    final currencies = ['USD', 'EUR', 'GBP', 'JPY', 'CAD', 'AUD'];
    final rates = [1.00, 0.92, 0.79, 148.50, 1.35, 1.53];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
          appBar: AppBar(
            backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
            elevation: 0,
            title: Text('Currency Exchange',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                )),
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: dark ? LedgerColors.paper : LedgerColors.navy),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: dark ? LedgerColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: LedgerColors.brassDim),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Exchange rates are updated in real-time',
                          style: TextStyle(
                            color: dark ? LedgerColors.paper : LedgerColors.navy,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Live Exchange Rates',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: dark ? LedgerColors.paper : LedgerColors.navy,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: currencies.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: dark ? LedgerColors.surfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: LedgerColors.brass.withOpacity(0.1),
                                  ),
                                  child: Text(
                                    currencies[index][0],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: LedgerColors.brassDim,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  currencies[index],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: dark ? LedgerColors.paper : LedgerColors.navy,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${rates[index]} USD',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: dark ? LedgerColors.paper : LedgerColors.navy,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAlertsScreen(BuildContext context) {
    final alerts = [
      _AlertData('Low Balance Alert', 'Your balance is below \$100', 'Active',
          Icons.warning_outlined),
      _AlertData('Large Transaction Alert', 'Alert for transactions over \$500',
          'Active', Icons.notifications_active_outlined),
      _AlertData('Weekly Summary', 'Get weekly account summary via email',
          'Inactive', Icons.email_outlined),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
          appBar: AppBar(
            backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
            elevation: 0,
            title: Text('Alert Settings',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                )),
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: dark ? LedgerColors.paper : LedgerColors.navy),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: dark ? LedgerColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: alert.status == 'Active'
                            ? LedgerColors.ledgerGreen.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                      ),
                      child: Icon(
                        alert.icon,
                        color: alert.status == 'Active'
                            ? LedgerColors.ledgerGreen
                            : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: dark ? LedgerColors.paper : LedgerColors.navy,
                            ),
                          ),
                          Text(
                            alert.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: dark
                                  ? LedgerColors.inkFaint
                                  : LedgerColors.navy.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: alert.status == 'Active'
                            ? LedgerColors.ledgerGreen.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        alert.status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: alert.status == 'Active'
                              ? LedgerColors.ledgerGreen
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSettingsScreen(BuildContext context) {
    final settings = [
      _SettingsData('Profile Settings', Icons.person_outline, () {
        Navigator.pop(context);
        _showSnack(context, 'Profile settings coming soon', LedgerColors.brassDim);
      }),
      _SettingsData('Security Settings', Icons.security_outlined, () {
        Navigator.pop(context);
        _showSnack(context, 'Security settings coming soon', LedgerColors.brassDim);
      }),
      _SettingsData('Notification Preferences', Icons.notifications_none, () {
        Navigator.pop(context);
        _showSnack(context, 'Notification preferences coming soon', LedgerColors.brassDim);
      }),
      _SettingsData('Language', Icons.language_outlined, () {
        Navigator.pop(context);
        _showSnack(context, 'Language settings coming soon', LedgerColors.brassDim);
      }),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
          appBar: AppBar(
            backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
            elevation: 0,
            title: Text('Settings',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  color: dark ? LedgerColors.paper : LedgerColors.navy,
                )),
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: dark ? LedgerColors.paper : LedgerColors.navy),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: dark ? LedgerColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: dark ? Colors.white12 : Colors.black.withOpacity(0.06)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: LedgerColors.brass, width: 1.4),
                        ),
                        child: Icon(
                          Icons.account_balance_outlined,
                          size: 28,
                          color: LedgerColors.brass,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Group2',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: dark ? LedgerColors.paper : LedgerColors.navy,
                            ),
                          ),
                          Text(
                            'Acct. No. 4521 7788 0093',
                            style: TextStyle(
                              fontSize: 12,
                              color: dark
                                  ? LedgerColors.inkFaint
                                  : LedgerColors.navy.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: settings.length,
                    itemBuilder: (context, index) {
                      final setting = settings[index];
                      return ListTile(
                        leading: Icon(setting.icon, color: LedgerColors.brassDim),
                        title: Text(
                          setting.title,
                          style: TextStyle(
                            color: dark ? LedgerColors.paper : LedgerColors.navy,
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: setting.onTap,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== HELPERS ====================
  void _showSnack(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ==================== HELPER CLASSES ====================
class _QuickActionData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionData(this.icon, this.label, this.onTap);
}

class _MoreOptionData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MoreOptionData(this.icon, this.label, this.onTap);
}

class _CardData {
  final String type;
  final String number;
  final String expiry;
  final Color color;

  const _CardData(this.type, this.number, this.expiry, this.color);
}

class _AlertData {
  final String title;
  final String description;
  final String status;
  final IconData icon;

  const _AlertData(this.title, this.description, this.status, this.icon);
}

class _SettingsData {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _SettingsData(this.title, this.icon, this.onTap);
}