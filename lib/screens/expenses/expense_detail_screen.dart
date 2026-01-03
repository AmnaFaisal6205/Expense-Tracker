import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/expense_model.dart';
import '../../providers/expense_provider.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final ExpenseModel expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Transaction Details", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Amount Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                // FIXED: Use withValues to resolve the deprecation warning
                color: Colors.red.withValues(alpha: 0.1),
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Column(
                children: [
                  Text(expense.category.toUpperCase(),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Text(
                    "-${provider.formatAmount(expense.amount)}",
                    style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ],
              ),
            ),

            // Detail List
            _buildDetailTile(Icons.title, "Title", expense.title),
            _buildDetailTile(
                Icons.calendar_today,
                "Date & Time",
                DateFormat('EEEE, MMM d, yyyy • hh:mm a').format(expense.date)
            ),
            _buildDetailTile(Icons.category, "Category", expense.category),
            _buildDetailTile(
                Icons.notes,
                "Description",
                // FIXED: Simplified because description is now non-nullable in the model
                expense.description.isNotEmpty ? expense.description : "No description provided"
            ),

            const SizedBox(height: 30),

            // Delete Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, provider),
                icon: const Icon(Icons.delete_outline),
                label: const Text("Delete Transaction"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blueGrey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.blueGrey),
      ),
      title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    );
  }

  void _confirmDelete(BuildContext context, ExpenseProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Transaction?"),
        content: const Text("This action cannot be undone and will be removed from your records."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              // FIXED: Uses the non-nullable ID from our updated model
              await provider.deleteExpense(expense.id);

              if (context.mounted) {
                Navigator.pop(context); // Close Dialog
                Navigator.pop(context); // Return to Dashboard
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Transaction deleted")),
                );
              }
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }
}