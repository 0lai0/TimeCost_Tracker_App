
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 需要 intl 來格式化日期
import '../models/expense_model.dart';
import '../app_theme.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;
  const AddExpenseScreen({Key? key, this.expense}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  
  // 新增一個狀態變數來儲存選擇的日期
  DateTime _selectedDate = DateTime.now();
  
  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _descriptionController.text = widget.expense!.description;
      _amountController.text = widget.expense!.amount.toString();
      // 如果是編輯模式，也要載入舊的日期
      _selectedDate = widget.expense!.date;
    }
  }

  // 建立一個觸發日期選擇器的方法
  Future<void> _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('zh', 'TW'), // 設置為繁體中文
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  InputDecoration _customInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: AppTheme.textSecondary),
      filled: true,
      fillColor: AppTheme.bgPrimary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppTheme.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppTheme.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
      ),
    );
  }

  void _submitExpense() {
    final String description = _descriptionController.text;
    final double? amount = double.tryParse(_amountController.text);

    if (description.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請輸入有效的項目與金額')),
      );
      return;
    }

    if (_isEditing) {
      final updatedExpense = Expense(
        id: widget.expense!.id,
        description: description,
        amount: amount,
        date: _selectedDate, // 使用選擇的日期
      );
      Navigator.of(context).pop(updatedExpense);
    } else {
      final newExpense = Expense(
        description: description,
        amount: amount,
        date: _selectedDate, // 使用選擇的日期
      );
      Navigator.of(context).pop(newExpense);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '編輯支出' : '新增一筆支出'),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 1,
      ),
      body: Container(
        color: AppTheme.bgSecondary,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _descriptionController,
              decoration: _customInputDecoration('項目說明 (如：午餐 - 牛肉麵)'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              decoration: _customInputDecoration('金額 (元)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // 加入顯示日期和觸發按鈕的 UI
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.bgPrimary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: AppTheme.textSecondary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '日期: ${DateFormat('yyyy / MM / dd').format(_selectedDate)}',
                      style: TextStyle(fontSize: 16, color: AppTheme.textPrimary),
                    ),
                  ),
                  TextButton(
                    onPressed: _presentDatePicker,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: const Text('選擇日期', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: Icon(_isEditing ? Icons.save : Icons.add),
              label: Text(_isEditing ? '儲存修改' : '新增'),
              onPressed: _submitExpense,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
