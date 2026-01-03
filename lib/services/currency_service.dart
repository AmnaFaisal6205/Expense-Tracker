import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class CurrencyService extends ChangeNotifier {
  static const String _apiKey = '9ab8e04d2176c5ada7a790ab';
  static const String _baseUrl = 'https://v6.exchangerate-api.com/v6';

  Map<String, double> _rates = {};
  String _selectedCurrency = 'USD';
  bool _isLoading = false;

  // Getters
  String get selectedCurrency => _selectedCurrency;
  bool get isLoading => _isLoading;

  static const Map<String, String> currencySymbols = {
    'USD': '\$', 'EUR': '€', 'GBP': '£', 'JPY': '¥', 'PKR': 'Rs', 'INR': '₹',
  };

  // NEW: Added this method so ExpenseProvider can retrieve the code
  String getSelectedCurrency() => _selectedCurrency;

  // Fetch rates and notify listeners
  Future<void> fetchRates() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$_baseUrl/$_apiKey/latest/USD'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // FIX: Use .toDouble() to prevent "int is not a subtype of double" crashes
        _rates = Map<String, double>.from(data['conversion_rates'].map(
              (key, value) => MapEntry(key, (value as num).toDouble()),
        ));
      }
    } catch (e) {
      debugPrint('Rate fetch error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateSelectedCurrency(String currency) {
    _selectedCurrency = currency;
    notifyListeners();
  }

  double convert(double amountInUsd) {
    if (_rates.isEmpty || _selectedCurrency == 'USD') return amountInUsd;
    return amountInUsd * (_rates[_selectedCurrency] ?? 1.0);
  }

  String getSymbol() => currencySymbols[_selectedCurrency] ?? _selectedCurrency;
}