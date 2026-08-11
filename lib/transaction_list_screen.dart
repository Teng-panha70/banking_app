import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum TransactionType { deposit, withdraw }

extension DateTimeFormatting on DateTime {
  String get formattedDateTime {
    return DateFormat('MMM dd, yyyy - hh:mm a').format(this);
  }
}

/// Displays the list of transactions with their details.
/// Shows an empty state when there are no transactions.
class TransactionListScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final VoidCallback onReset;
  final ValueChanged<double> onBalanceChanged;

  const TransactionListScreen({
    super.key,
    required this.transactions,
    required this.onReset,
    required this.onBalanceChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transaction History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Reset button to clear all transactions (for demo purposes)
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset transactions',
            onPressed: transactions.isNotEmpty ? _handleReset : null,
          ),
        ],
      ),
      body: transactions.isEmpty
          ? _buildEmptyState(context)
          : _buildTransactionList(context),
    );
  }

  // Resets transactions and zeroes out the balance in the parent.
  void _handleReset() {
    onBalanceChanged(0.0);
    onReset();
  }

  // Empty state when there are no transactions
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Transactions Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your transactions will appear here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // Navigate to transaction screen
              // You can implement this if needed
            },
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: const Text('Make a Transaction'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // List of transactions
  Widget _buildTransactionList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        return _buildTransactionCard(context, transaction);
      },
    );
  }

  // Individual transaction card
  Widget _buildTransactionCard(BuildContext context, Transaction transaction) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon with colored background
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: transaction.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                transaction.icon,
                color: transaction.color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // Transaction details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.date.formattedDateTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Amount
            Text(
              transaction.formattedAmount,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: transaction.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== DATA MODELS ====================


/// Transaction model representing a single transaction
class Transaction {
  final double amount;
  final TransactionType type;
  final String description;
  final DateTime date;

  Transaction({
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
  });

  // Helper to format amount with sign
  String get formattedAmount {
    final sign = type == TransactionType.deposit ? '+' : '-';
    final formattedAmount = amount.toStringAsFixed(2);
    return '$sign\$$formattedAmount';
  }

  // Helper to get transaction color
  Color get color {
    return type == TransactionType.deposit ? Colors.green : Colors.red;
  }

  // Helper to get icon
  IconData get icon {
    return type == TransactionType.deposit
        ? Icons.arrow_downward
        : Icons.arrow_upward;
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() => {
    'amount': amount,
    'type': type.index,
    'description': description,
    'date': date.toIso8601String(),
  };

  // Create from JSON
  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    amount: json['amount'],
    type: TransactionType.values[json['type']],
    description: json['description'],
    date: DateTime.parse(json['date']),
  );
}
