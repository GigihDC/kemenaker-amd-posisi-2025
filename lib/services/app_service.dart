import 'package:hive/hive.dart';
import '../models/transaction.dart';

class AppService {
  static const String boxName = 'transactions';

  static Future<Box<Transaction>> openBox() async {
    return await Hive.openBox<Transaction>(boxName);
  }

  static Future<void> addTransaction(Transaction t) async {
    final box = await openBox();
    await box.put(t.id, t);
  }

  static Future<void> updateTransaction(Transaction t) async {
    await t.save();
  }

  static Future<void> deleteTransaction(Transaction t) async {
    await t.delete();
  }

  static Future<List<Transaction>> getTransactions() async {
    final box = await openBox();
    return box.values.toList();
  }
}
