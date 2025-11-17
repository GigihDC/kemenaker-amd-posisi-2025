import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../providers/transaction_provider.dart';

class TransactionForm extends StatefulWidget {
  final Transaction? transaction;
  const TransactionForm({super.key, this.transaction});

  @override
  State<TransactionForm> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late String _category;
  late String _type;
  late double _amount;
  String? _note;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _category = widget.transaction!.category;
      _type = widget.transaction!.type;
      _amount = widget.transaction!.amount;
      _note = widget.transaction!.note;
      _imagePath = widget.transaction!.imagePath;
    } else {
      _category = '';
      _type = 'expense';
      _amount = 0;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
    }
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      if (!provider.initialized) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sedang memuat database...")),
        );
        return;
      }
      if (widget.transaction != null) {
        widget.transaction!.category = _category;
        widget.transaction!.type = _type;
        widget.transaction!.amount = _amount;
        widget.transaction!.note = _note;
        widget.transaction!.imagePath = _imagePath;
        provider.updateTransaction(widget.transaction!);
      } else {
        final newTransaction = Transaction(
          id: DateTime.now().millisecondsSinceEpoch,
          category: _category,
          type: _type,
          amount: _amount,
          date: DateTime.now(),
          note: _note,
          imagePath: _imagePath,
        );
        provider.addTransaction(newTransaction);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction != null ? 'Edit Transaksi' : 'Tambah Transaksi'),
        backgroundColor: Colors.lightBlue[700],
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                ],
                validator: (val) => val == null || val.isEmpty ? 'Kategori wajib diisi' : null,
                onSaved: (val) => _category = val!,
              ),
              const SizedBox(height: 16),

              TextFormField(
                initialValue: widget.transaction != null ? _amount.toString() : '',
                decoration: InputDecoration(
                  labelText: 'Nominal',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Nominal wajib diisi';
                  if (double.tryParse(val) == null) return 'Nominal harus angka';
                  return null;
                },
                onSaved: (val) => _amount = double.parse(val!),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'income', child: Text('Pemasukan')),
                  DropdownMenuItem(value: 'expense', child: Text('Pengeluaran')),
                ],
                onChanged: (val) => setState(() => _type = val!),
                decoration: InputDecoration(
                  labelText: 'Tipe Transaksi',
                  prefixIcon: const Icon(Icons.swap_horiz),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                initialValue: _note,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Catatan',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSaved: (val) => _note = val,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.image),
                      label: const Text('Unggah Gambar'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        backgroundColor: Colors.lightBlue[700],
                      ),
                      onPressed: _pickImage,
                    ),
                  ),
                  const SizedBox(width: 16),
                  _imagePath != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_imagePath!),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  )
                      : const Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    backgroundColor: Colors.green,
                  ),
                  child: const Text(
                    'Simpan Transaksi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
