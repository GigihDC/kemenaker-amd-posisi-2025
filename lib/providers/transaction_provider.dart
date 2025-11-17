import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  late Box<Transaction> _transactionBox;

  bool _initialized = false;
  bool get initialized => _initialized;

  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;

  TransactionProvider() {
    _init();
  }

  Future<void> _init() async {
    _transactionBox = Hive.box<Transaction>('transactions');
    _loadTransactions();
    _initialized = true;
    notifyListeners();
  }

  void _loadTransactions() {
    if (_transactionBox.isOpen) {
      _transactions = _transactionBox.values.toList();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    if (!_initialized) return;
    await _transactionBox.add(transaction);
    _loadTransactions();
    notifyListeners();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    if (!_initialized) return;
    await transaction.save();
    _loadTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(Transaction transaction) async {
    if (!_initialized) return;
    await transaction.delete();
    _loadTransactions();
    notifyListeners();
  }
}
