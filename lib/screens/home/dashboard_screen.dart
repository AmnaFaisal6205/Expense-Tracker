import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/expense_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Ensures data is fetched immediately when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseProvider>().startListeningToExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.currency_exchange),
            onPressed: () => _showCurrencyPicker(context, provider),
          ),
        ],
      ),
      // If stuck on loading, check your Provider's startListeningToExpenses method
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: () async => provider.startListeningToExpenses(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildBalanceCard(context, provider),
                  const SizedBox(height: 24),
                  _buildStatRow(context, provider),
                  const SizedBox(height: 24),
                  const Text('Recent Transactions',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
            provider.recentTransactions.isEmpty
                ? const SliverToBoxAdapter(
              child: Center(child: Text("No transactions yet")),
            )
                : SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final expense = provider.recentTransactions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                          child: Icon(_getCategoryIcon(expense.category)),
                        ),
                        title: Text(expense.title),
                        subtitle: Text(expense.category),
                        trailing: Text(
                          '-${provider.formatAmount(expense.amount)}',
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                  childCount: provider.recentTransactions.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER METHODS MOVED INSIDE THE STATE CLASS ---

  Widget _buildStatRow(BuildContext context, ExpenseProvider provider) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _showIncomeDialog(context, provider),
            child: _buildStatCard('Budget', provider.formatAmount(provider.monthlyLimit), Icons.account_balance_wallet, Colors.blue),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard('Remaining', provider.formatAmount(provider.remainingBalance), Icons.pie_chart, provider.remainingBalance < 0 ? Colors.red : Colors.green),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(BuildContext context, ExpenseProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Spent', style: TextStyle(color: Colors.white70)),
          Text(provider.formatAmount(provider.totalMonthlyExpenses),
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: const Text("USD"), onTap: () => {provider.updateCurrency("USD"), Navigator.pop(context)}),
          ListTile(title: const Text("PKR"), onTap: () => {provider.updateCurrency("PKR"), Navigator.pop(context)}),
        ],
      ),
    );
  }

  void _showIncomeDialog(BuildContext context, ExpenseProvider provider) {
    final controller = TextEditingController(text: provider.monthlyLimit.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Set Budget"),
        content: TextField(controller: controller, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Save")),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Icons.restaurant;
      case 'transport': return Icons.directions_car;
      default: return Icons.payment;
    }
  }
}