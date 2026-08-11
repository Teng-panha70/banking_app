import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'currency_formatter.dart';
import 'app_theme.dart' show LedgerColors, DashedLinePainter;

/// Lets the user deposit or withdraw money and see the account balance
/// update live. This is a StatefulWidget because the balance, the input
/// amount, and the animation all change over time in response to user
/// interaction.
class CounterScreen extends StatefulWidget {
  final double balance;
  final ValueChanged<double> onBalanceChanged;

  const CounterScreen({
    super.key,
    required this.balance,
    required this.onBalanceChanged,
  });

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen>
    with SingleTickerProviderStateMixin {
  // A single transaction can't exceed this amount. Keeps the demo
  // realistic and gives the validation logic something concrete to check.
  static const double _maxTransactionAmount = 1000000;

  // Quick-amount shortcuts shown as chips above the action buttons.
  static const List<double> _presetAmounts = [5, 10, 25, 50, 100, 150, 250, 500, 1000];

  // Local copy of the balance so the UI can update instantly with setState.
  late double _balance;

  // Controls the text field where the user types a deposit/withdraw amount.
  final TextEditingController _amountController = TextEditingController();

  // Drives both the scale "pop" and the color flash on the balance card.
  // A single controller running 0 -> 1 -> 0 powers both effects, which
  // keeps the animation code small instead of juggling several controllers.
  late AnimationController _animationController;

  // Which color the balance card should flash. Green after a deposit,
  // red after a withdrawal. Null until the first transaction happens.
  Color? _flashColor;

  @override
  void initState() {
    super.initState();
    _balance = widget.balance;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(CounterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the local balance in sync if the parent's balance changes for a
    // reason outside this screen. Wrapped in setState so the UI actually
    // rebuilds — without this, the new value would be stored but never shown.
    if (oldWidget.balance != widget.balance) {
      setState(() {
        _balance = widget.balance;
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Plays the scale-pop + color-flash animation on the balance text.
  // forward(from: 0) guarantees a clean restart even if the user fires off
  // a second transaction before the previous animation has fully settled.
  void _playBalanceAnimation() {
    _animationController.forward(from: 0).then((_) {
      _animationController.reverse();
    });
  }

  // Reads and validates the amount typed by the user.
  // Returns null (and shows a SnackBar) if the input is invalid.
  double? _readAmount() {
    final String text = _amountController.text.trim();
    if (text.isEmpty) {
      _showSnackBar('Please enter an amount.', isError: true);
      return null;
    }

    final double? amount = double.tryParse(text);
    if (amount == null || amount <= 0 || !amount.isFinite) {
      _showSnackBar('Please enter a valid positive amount.', isError: true);
      return null;
    }

    if (amount > _maxTransactionAmount) {
      _showSnackBar(
        'A single transaction cannot exceed '
            '${CurrencyFormatter.format(_maxTransactionAmount)}.',
        isError: true,
      );
      return null;
    }

    return amount;
  }

  // Increases the balance by the entered amount.
  void _handleDeposit() {
    final double? amount = _readAmount();
    if (amount == null) return;

    setState(() {
      _balance += amount;
      _flashColor = LedgerColors.ledgerGreen;
    });
    widget.onBalanceChanged(_balance);
    _playBalanceAnimation();
    HapticFeedback.lightImpact();
    _showSnackBar('Deposited ${CurrencyFormatter.format(amount)} successfully!');
    _clearInput();
  }

  // Decreases the balance by the entered amount, but never lets the
  // balance go negative.
  void _handleWithdraw() {
    final double? amount = _readAmount();
    if (amount == null) return;

    if (amount > _balance) {
      _showSnackBar(
        'Insufficient funds. Withdrawal would make balance negative.',
        isError: true,
      );
      return;
    }

    setState(() {
      _balance -= amount;
      _flashColor = LedgerColors.ledgerRust;
    });
    widget.onBalanceChanged(_balance);
    _playBalanceAnimation();
    HapticFeedback.lightImpact();
    _showSnackBar('Withdrew ${CurrencyFormatter.format(amount)} successfully!');
    _clearInput();
  }

  // Fills the amount field with a preset value, e.g. from tapping the
  // "$50" quick-amount chip.
  void _applyPresetAmount(double amount) {
    _amountController.text = amount.toStringAsFixed(0);
    _amountController.selection = TextSelection.collapsed(
      offset: _amountController.text.length,
    );
  }

  // Clears the input field and dismisses the keyboard after a transaction.
  void _clearInput() {
    _amountController.clear();
    FocusScope.of(context).unfocus();
  }

  // Shows a SnackBar with a success or error style.
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? LedgerColors.ledgerRust : LedgerColors.ledgerGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    return Scaffold(
      backgroundColor: dark ? LedgerColors.paperDark : LedgerColors.paper,
      appBar: AppBar(
        title: const Text('Deposit & Withdraw'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          children: [
            _buildAnimatedBalanceCard(context, dark),
            const SizedBox(height: 28),
            _buildAmountInput(context, dark),
            const SizedBox(height: 16),
            _buildQuickAmountChips(context, dark),
            const SizedBox(height: 24),
            _buildActionButtons(context, dark),
          ],
        ),
      ),
    );
  }

  // Displays the current balance inside the same ledger-page treatment
  // used on the Profile tab, so the "signature" balance card reads as
  // one consistent element across the app rather than two different
  // cards that happen to show the same number. Wrapped in an
  // AnimatedBuilder (scale + color flash) and, inside that, a
  // TweenAnimationBuilder that smoothly counts the number up or down
  // whenever the balance changes, instead of just snapping to the new value.
  Widget _buildAnimatedBalanceCard(BuildContext context, bool dark) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final double progress = _animationController.value; // 0 -> 1 -> 0
        final double scale = 1.0 + (progress * 0.06);
        final Color flashColor =
        (_flashColor ?? Colors.transparent).withOpacity(progress * 0.22);

        return Transform.scale(
          scale: scale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              // Thin colored overlay that fades in then out, on top of the
              // card, to visually distinguish a deposit (green) from a
              // withdrawal (rust).
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: flashColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      // Passed as `child` so this card is built once per transaction
      // instead of being rebuilt on every animation frame.
      child: Stack(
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
                      'AVAILABLE BALANCE',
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
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: _balance, end: _balance),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) {
                    return Text(
                      CurrencyFormatter.format(animatedValue),
                      style: const TextStyle(
                        fontFamily: LedgerColors.displayFont,
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 1,
                  child: CustomPaint(
                    size: const Size(double.infinity, 1),
                    painter: const DashedLinePainter(color: Colors.white24),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Deposit or withdraw below',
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
      ),
    );
  }

  // Text field where the user enters the amount to deposit or withdraw.
  // Restricted to digits and a decimal point so stray letters can't be typed.
  Widget _buildAmountInput(BuildContext context, bool dark) {
    return TextField(
      controller: _amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      onSubmitted: (_) => FocusScope.of(context).unfocus(),
      style: TextStyle(color: dark ? LedgerColors.paper : LedgerColors.navy),
      decoration: InputDecoration(
        labelText: 'Enter amount',
        prefixIcon: Icon(Icons.attach_money, color: LedgerColors.brassDim),
      ),
    );
  }

  // Row of tappable shortcuts (e.g. $10, $25, $50...) that fill the amount
  // field instantly, so the user doesn't have to type a number every time.
  // Styled as small filled chips with a brass tint, rather than bare
  // outlined ovals, and the currently-selected amount is highlighted so
  // tapping reads as a clear, responsive action rather than a static row
  // of buttons.
  Widget _buildQuickAmountChips(BuildContext context, bool dark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QUICK AMOUNTS',
            style: TextStyle(
              fontSize: 11.5,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
              color: dark ? LedgerColors.inkFaint : LedgerColors.navy.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _amountController,
            builder: (context, value, _) {
              final currentAmount = double.tryParse(value.text.trim());
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _presetAmounts.map((amount) {
                  final isSelected = currentAmount == amount;
                  return _QuickAmountChip(
                    label: CurrencyFormatter.formatCompact(amount),
                    isSelected: isSelected,
                    isDark: dark,
                    onTap: () => _applyPresetAmount(amount),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // Deposit and Withdraw buttons side by side. Listens directly to the
  // amount controller so buttons enable/disable live as the user types,
  // instead of only showing an error after they tap a disabled-looking
  // but technically active button.
  Widget _buildActionButtons(BuildContext context, bool dark) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _amountController,
      builder: (context, value, _) {
        final double? amount = double.tryParse(value.text.trim());
        final bool hasValidAmount =
            amount != null && amount > 0 && amount.isFinite;
        final bool canWithdraw = hasValidAmount && amount! <= _balance;
        final bool showInsufficientWarning = hasValidAmount && !canWithdraw;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: hasValidAmount ? _handleDeposit : null,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Deposit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LedgerColors.ledgerGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                      dark ? Colors.white12 : Colors.black12,
                      disabledForegroundColor:
                      dark ? Colors.white38 : Colors.black38,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: canWithdraw ? _handleWithdraw : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    label: const Text('Withdraw'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LedgerColors.ledgerRust,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                      dark ? Colors.white12 : Colors.black12,
                      disabledForegroundColor:
                      dark ? Colors.white38 : Colors.black38,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              showInsufficientWarning
                  ? 'That amount is more than your available balance.'
                  : 'Withdrawals are blocked if they would make your balance negative.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: showInsufficientWarning
                    ? LedgerColors.ledgerRust
                    : (dark ? LedgerColors.inkFaint : LedgerColors.navy.withOpacity(0.55)),
                fontWeight:
                showInsufficientWarning ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        );
      },
    );
  }
}

// A single quick-amount chip: filled brass tint when idle, flips to a
// solid navy/brass fill when the amount currently in the text field
// matches it, so the row gives clear feedback instead of looking static.
class _QuickAmountChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickAmountChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color background = isSelected
        ? LedgerColors.brass
        : (isDark ? LedgerColors.surfaceDark : LedgerColors.brass.withOpacity(0.10));
    final Color foreground = isSelected
        ? LedgerColors.navy
        : (isDark ? LedgerColors.paper : LedgerColors.navy);
    final Color borderColor = isSelected
        ? LedgerColors.brass
        : LedgerColors.brass.withOpacity(0.4);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}