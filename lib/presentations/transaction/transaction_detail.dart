import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/transaction.dart';
import '../../utils/currency_formatter.dart';
import 'package:intl/intl.dart';

class TransactionDetail extends StatelessWidget {
  final Transaction transaction;
  const TransactionDetail({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(transaction.date);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.category, color: Colors.blue),
                title: Text(transaction.category),
                subtitle: const Text('Kategori'),
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: Icon(
                  transaction.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                  color: transaction.type == 'income' ? Colors.green : Colors.red,
                ),
                title: Text(transaction.type.toUpperCase()),
                subtitle: const Text('Tipe'),
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.orange),
                title: Text(formatRupiah(transaction.amount)),
                subtitle: const Text('Nominal'),
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.grey),
                title: Text(formattedDate),
                subtitle: const Text('Tanggal'),
              ),
            ),
            if (transaction.note != null)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.note, color: Colors.purple),
                  title: Text(transaction.note!),
                  subtitle: const Text('Catatan'),
                ),
              ),
            if (transaction.imagePath != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Image.file(
                  File(transaction.imagePath!),
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
