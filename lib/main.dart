import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'counter_screen.dart';
import 'transaction_list_screen.dart';
import 'app_theme.dart';
import 'splash_screen.dart';
import 'login_screen.dart';
import 'auth_service.dart';

void main() => runApp(const BankingApp());

// 1. Root app manages Theme ONLY so it can rebuild the MaterialApp
class BankingApp extends StatefulWidget {
  const BankingApp({super.key});

  @override
  State<BankingApp> createState() => _BankingAppState();
}

class _BankingAppState extends State<BankingApp> {
  bool _isDarkMode = false;

  void _toggleTheme() => setState(() => _isDarkMode = !_isDarkMode);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Betta Bank',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      home: SplashScreen(
        // Pass the MainScreen as the next screen instead of conditionally routing here
        nextScreenBuilder: (context) => MainScreen(
          isDarkMode: _isDarkMode,
          onToggleTheme: _toggleTheme,
        ),
      ),
    );
  }
}

// 2. MainScreen manages Auth, Balance, and Transactions AFTER the splash screen completes
class MainScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const MainScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AuthService _authService = AuthService();

  bool _isAuthenticated = false;
  bool _isLoading = true; // Added loading state to prevent UI flashing
  double _balance = 12450.75;
  List<Transaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _initAppData();
  }

  Future<void> _initAppData() async {
    final isLoggedIn = await _authService.isLoggedIn();
    final balance = await _authService.getBalance();
    final transactions = await _authService.getTransactions();

    if (mounted) {
      setState(() {
        _isAuthenticated = isLoggedIn;
        _balance = balance;
        _transactions = transactions;
        _isLoading = false; // Data is loaded
      });
    }
  }

  void _updateBalance(double newBalance, {String? description}) {
    final difference = newBalance - _balance;
    if (difference == 0) return;

    setState(() {
      final newTransaction = Transaction(
        amount: difference.abs(),
        type: difference > 0 ? TransactionType.deposit : TransactionType.withdraw,
        description: description ?? (difference > 0 ? 'Deposit' : 'Withdrawal'),
        date: DateTime.now(),
      );
      _transactions = [newTransaction, ..._transactions];
      _balance = newBalance;
      _authService.saveTransactions(_transactions);
      _authService.saveBalance(newBalance);
    });
  }
  void _resetBalance() {
    setState(() {
      _balance = 12450.75;
      _transactions = [];
      _authService.saveBalance(_balance);
      _authService.saveTransactions(_transactions);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show a blank/loading screen while initializing data to avoid glitches
    if (_isLoading) {
      return Scaffold(
        backgroundColor: widget.isDarkMode ? LedgerColors.paperDark : LedgerColors.paper,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // 3. Reactively swap between Home and Login in-place
    if (_isAuthenticated) {
      return HomeNavigator(
        isDarkMode: widget.isDarkMode,
        balance: _balance,
        transactions: _transactions,
        onToggleTheme: widget.onToggleTheme,
        onBalanceChanged: _updateBalance,
        onReset: _resetBalance,
        onLogout: () async {
          await _authService.logout();
          setState(() => _isAuthenticated = false); // Triggers swap back to LoginScreen
        },
      );
    } else {
      return LoginScreen(
        onLoginSuccess: () => setState(() => _isAuthenticated = true), // Triggers swap to HomeNavigator
        onThemeToggle: widget.onToggleTheme,
        isDarkMode: widget.isDarkMode,
      );
    }
  }
}

// 4. HomeNavigator remains exactly as you had it
class HomeNavigator extends StatefulWidget {
  final bool isDarkMode;
  final double balance;
  final List<Transaction> transactions;
  final VoidCallback onToggleTheme;
  final Function(double, {String? description}) onBalanceChanged;
  final VoidCallback onReset;
  final VoidCallback onLogout;

  const HomeNavigator({
    super.key,
    required this.isDarkMode,
    required this.balance,
    required this.transactions,
    required this.onToggleTheme,
    required this.onBalanceChanged,
    required this.onReset,
    required this.onLogout,
  });

  @override
  HomeNavigatorState createState() => HomeNavigatorState();
}

class HomeNavigatorState extends State<HomeNavigator> {
  int _selectedIndex = 0;

  void selectTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      ProfileScreen(
        balance: widget.balance,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onBalanceChanged: widget.onBalanceChanged,
        onLogout: widget.onLogout, // Passes seamlessly down to the dialog
      ),
      CounterScreen(
        balance: widget.balance,
        onBalanceChanged: (val) => widget.onBalanceChanged(val),
      ),
      TransactionListScreen(
        transactions: widget.transactions,
        onReset: widget.onReset,
        onBalanceChanged: (val) => widget.onBalanceChanged(val),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    final dark = widget.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: dark ? LedgerColors.surfaceDark : Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14, offset: const Offset(0, -4))],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: selectTab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: dark ? LedgerColors.surfaceDark : Colors.white,
        selectedItemColor: LedgerColors.brass,
        unselectedItemColor: dark ? LedgerColors.inkFaint : LedgerColors.navy.withOpacity(0.45),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet), label: 'Transact'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'History'),
        ],
      ),
    );
  }
}