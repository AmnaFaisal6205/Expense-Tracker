import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker/providers/expense_provider.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    // Calculate status variables
    double totalSpent = provider.totalMonthlyExpenses;
    double limit = provider.monthlyLimit;
    // Prevent division by zero if limit is 0
    double progress = limit > 0 ? (totalSpent / limit).clamp(0.0, 1.0) : 0.0;
    bool isOverBudget = totalSpent > limit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Budget'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildInteractiveLimitCard(context, provider, totalSpent, limit, progress, isOverBudget),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Divider(),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Spending by Category",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("${provider.expenses.length} Items",
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),

            provider.expenses.isEmpty
                ? _buildEmptyState()
                : _buildCategoryBreakdown(provider),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSetBudgetDialog(context),
        label: const Text("Set Limit"),
        icon: const Icon(Icons.edit_note),
      ),
    );
  }

  Widget _buildInteractiveLimitCard(BuildContext context, ExpenseProvider provider,
      double totalSpent, double limit, double progress, bool isOverBudget) {

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: isOverBudget ? Colors.red.shade800 : Theme.of(context).primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Remaining", style: TextStyle(color: Colors.white70, fontSize: 16)),
                if (isOverBudget)
                  const Icon(Icons.warning_amber_rounded, color: Colors.yellow, size: 28),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              provider.formatAmount(provider.remainingBalance),
              style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white24,
                color: isOverBudget ? Colors.yellow : Colors.greenAccent,
                minHeight: 12,
              ),
            ),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _budgetDetailColumn("Spent", provider.formatAmount(totalSpent)),
                _budgetDetailColumn("Total Limit", provider.formatAmount(limit)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _budgetDetailColumn(String label, String amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(amount, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildCategoryBreakdown(ExpenseProvider provider) {
    Map<String, double> categoryMap = {};
    for (var expense in provider.expenses) {
      categoryMap[expense.category] = (categoryMap[expense.category] ?? 0) + expense.amount;
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: categoryMap.length,
      itemBuilder: (context, index) {
        String category = categoryMap.keys.elementAt(index);
        double amount = categoryMap.values.elementAt(index);
        double percentage = provider.monthlyLimit > 0
            ? (amount / provider.monthlyLimit).clamp(0.0, 1.0)
            : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            // FIXED: Used withValues() instead of withOpacity() to fix deprecation warning
            color: Colors.grey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(provider.formatAmount(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: percentage,
                backgroundColor: Colors.grey.shade300,
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(5),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40.0),
        child: Column(
          children: [
            Icon(Icons.pie_chart_outline, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text("No data to display yet.", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  void _showSetBudgetDialog(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    final controller = TextEditingController(text: provider.monthlyLimit.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Update Monthly Limit'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: "\$ ",
            labelText: "Monthly Goal",
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                // This method must exist in expense_provider.dart
                provider.updateMonthlyLimit(double.parse(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}