import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense_model.dart';
import '../services/currency_service.dart';

class ExpenseProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<ExpenseModel> _expenses = [];
  bool _isLoading = false;
  double _monthlyLimit = 5000.0;
  CurrencyService? _currencyService;

  // Track the current currency state
  String _selectedCurrencyCode = "USD";

  // --- GETTERS ---
  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;
  double get monthlyLimit => _monthlyLimit;
  String get selectedCurrency => _selectedCurrencyCode;

  List<ExpenseModel> get recentTransactions {
    if (_expenses.isEmpty) return [];
    return _expenses.length > 5 ? _expenses.sublist(0, 5) : _expenses;
  }

  // --- BUDGET LOGIC ---
  void updateMonthlyLimit(double newLimit) {
    _monthlyLimit = newLimit;
    notifyListeners();
  }

  double get totalMonthlyExpenses {
    return _expenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  double get remainingBalance => _monthlyLimit - totalMonthlyExpenses;

  // --- CURRENCY LOGIC ---
  void updateCurrencyLogic(CurrencyService service) {
    _currencyService = service;
    _selectedCurrencyCode = service.getSelectedCurrency();
    notifyListeners();
  }

  // This is the method your Profile Screen calls
  void updateCurrency(String currencyCode) {
    _selectedCurrencyCode = currencyCode;
    _currencyService?.updateSelectedCurrency(currencyCode);
    notifyListeners(); // This triggers the UI to refresh with new symbols/rates
  }

  String formatAmount(double usdAmount) {
    if (_currencyService == null) return '\$${usdAmount.toStringAsFixed(2)}';

    // Convert the base USD amount to the selected currency
    double converted = _currencyService!.convert(usdAmount);
    String symbol = _currencyService!.getSymbol();
    return '$symbol${converted.toStringAsFixed(2)}';
  }

  // --- FIRESTORE OPERATIONS ---

  void startListeningToExpenses() {
    String? uid = _auth.currentUser?.uid;

    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    // The index you enabled allows this query to run without crashing
    _db.collection('expenses')
        .where('userId', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      _expenses = snapshot.docs
          .map((doc) => ExpenseModel.fromSnapshot(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      // Prevents the infinite loading spinner if Firestore fails
      debugPrint("Firestore Error: $error");
      _isLoading = false;
      _expenses = [];
      notifyListeners();
    });
  }

  Future<void> addExpense(ExpenseModel expense) async {
    try {
      String? uid = _auth.currentUser?.uid;
      if (uid == null) return;

      final data = expense.toMap();
      data['userId'] = uid;

      // Ensure the expense is saved with the currently active currency
      data['currency'] = _selectedCurrencyCode;

      // Use the date from the model (or current date)
      data['date'] = Timestamp.fromDate(expense.date);

      await _db.collection('expenses').add(data);
    } catch (e) {
      debugPrint("Error saving expense: $e");
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      await _db.collection('expenses').doc(id).delete();
    } catch (e) {
      debugPrint("Error deleting expense: $e");
    }
  }
}