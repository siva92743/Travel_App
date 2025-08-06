import 'package:flutter/material.dart';
import 'package:travel/screen/expense_db_helper.dart';
import 'package:travel/screen/expense_model.dart';
import 'package:uuid/uuid.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({Key? key}) : super(key: key);

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  final ExpenseDatabase _database = ExpenseDatabase.instance;
  final Uuid _uuid = const Uuid();

  List<Map<String, dynamic>> _expenseItems = [
    {'category': '', 'amount': ''},
  ];

  //calculate total amount
  int get _totalAmount {
    int total = 0;
    for (var item in _expenseItems) {
      String amountStr = item['amount'] ?? '0';
      amountStr = amountStr.trim();
      if (amountStr.isNotEmpty) {
        total += int.tryParse(amountStr) ?? 0;
      }
    }
    return total;
  }

  // Validate if at least one category and amount is entered
  bool get _hasValidExpenseItems {
    return _expenseItems.any((item) {
      final category = item['category']?.toString().trim() ?? '';
      final amount = item['amount']?.toString().trim() ?? '';
      return category.isNotEmpty && amount.isNotEmpty && (int.tryParse(amount) ?? 0) > 0;
    });
  }

  // Get list of valid expense categories
  List<ExpenseCategory> get _validExpenseCategories {
    return _expenseItems
        .where((item) {
          final category = item['category']?.toString().trim() ?? '';
          final amount = item['amount']?.toString().trim() ?? '';
          return category.isNotEmpty && amount.isNotEmpty && (int.tryParse(amount) ?? 0) > 0;
        })
        .map((item) => ExpenseCategory(
              name: item['category'].toString().trim(),
              amount: int.tryParse(item['amount'].toString().trim()) ?? 0,
            ))
        .toList();
  }

  //date picker for selecting expense date
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  //add a new blank expense item
  void _addExpenseItem() {
    setState(() {
      _expenseItems.add({
        'category': '',
        'amount': '',
      });
    });
  }

  //remove an expense item
  void _removeExpenseItem(int index) {
    setState(() {
      if (_expenseItems.length > 1) {
        _expenseItems.removeAt(index);
      } else {
        _expenseItems[0] = {'category': '', 'amount': ''};
      }
    });
  }

  // Show validation error dialog
  void _showValidationError(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Validation Error"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  //save expense to database
  Future<void> _saveExpense() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate that at least one category and amount is entered
    if (!_hasValidExpenseItems) {
      _showValidationError(
        "Please add at least one category with a valid amount greater than 0."
      );
      return;
    }

    // Check if total amount is greater than 0
    if (_totalAmount <= 0) {
      _showValidationError(
        "Total amount must be greater than 0."
      );
      return;
    }

    try {
      final expense = ExpenseItem(
        id: _uuid.v4(),
        location: _locationController.text.trim(),
        amount: _totalAmount,
        date: _selectedDate,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        categories: _validExpenseCategories,
      );

      await _database.create(expense);
      
      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Expense for ${expense.location} saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context, true); //go back after saving
    } catch (e) {
      if (mounted) {
        _showValidationError("Failed to save expense: $e");
      }
    }
  }

  // Validate individual category input
  String? _validateCategory(String? value, int index) {
    if (value == null || value.trim().isEmpty) {
      // Only require validation if amount is entered
      final amount = _expenseItems[index]['amount']?.toString().trim() ?? '';
      if (amount.isNotEmpty) {
        return 'Category required when amount is entered';
      }
    }
    return null;
  }

  // Validate individual amount input
  String? _validateAmount(String? value, int index) {
    if (value == null || value.trim().isEmpty) {
      // Only require validation if category is entered
      final category = _expenseItems[index]['category']?.toString().trim() ?? '';
      if (category.isNotEmpty) {
        return 'Amount required when category is entered';
      }
    } else {
      final amount = int.tryParse(value.trim());
      if (amount == null || amount <= 0) {
        return 'Enter valid amount > 0';
      }
    }
    return null;
  }

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text(
          "Add Expense",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        backgroundColor: const Color(0xFFF7F7F7),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Location*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required field';
                  }

                  final cleaned = value.trim();

                  // Check if contains only letters, numbers, and spaces (no special characters like .,#@!)
                  if (!RegExp(r'^[A-Za-z0-9 ]+$').hasMatch(cleaned)) {
                    return 'Location must contain only letters, numbers, and spaces';
                  }

                  // Additional check to ensure it's not just spaces
                  if (cleaned.replaceAll(' ', '').isEmpty) {
                    return 'Location cannot be empty or contain only spaces';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.calendar_today, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  const Text(
                    'Expense Categories',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    '*',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Add at least one category with amount',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: _hasValidExpenseItems ? Colors.grey : Colors.red.withOpacity(0.5)),
                  color: Colors.white,
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.grey, width: 1.0),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 48),
                          const Expanded(
                            child: Text(
                              'Category',
                              style: TextStyle(fontWeight: FontWeight.w500),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            color: Colors.grey,
                          ),
                          const Expanded(
                            child: Text(
                              'Amount',
                              style: TextStyle(fontWeight: FontWeight.w500),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: _expenseItems.length > 3 ? 180 : null,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _expenseItems.length,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey.withOpacity(0.5),
                                  width: 0.5,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                index == 0 
                                    ? const SizedBox(width: 48) // Empty space for first row
                                    : IconButton(
                                        icon: const Icon(Icons.remove, color: Colors.black),
                                        onPressed: () => _removeExpenseItem(index),
                                      ),
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(
                                      hintText: 'Category',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                    ),
                                    onChanged: (value) {
                                      setState(() {
                                        _expenseItems[index]['category'] = value;
                                      });
                                    },
                                    validator: (value) => _validateCategory(value, index),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 48,
                                  color: Colors.grey,
                                ),
                                Expanded(
                                  child: TextFormField(
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      hintText: 'Amount',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                    ),
                                    onChanged: (value) {
                                      setState(() {
                                        _expenseItems[index]['amount'] = value;
                                      });
                                    },
                                    validator: (value) => _validateAmount(value, index),
                                  ),
                                ),
                                index == _expenseItems.length - 1
                                    ? IconButton(
                                        icon: const Icon(Icons.add, color: Colors.black),
                                        onPressed: _addExpenseItem,
                                      )
                                    : const SizedBox(width: 48),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey, width: 0.5),
                        ),
                      ),
                      padding: const EdgeInsets.only(left: 20, top: 20, bottom: 20),
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          const Text(
                            'Total = ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$_totalAmount',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _totalAmount > 0 ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                maxLines: 3,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _hasValidExpenseItems ? Colors.black : Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _saveExpense,
                  child: const Text(
                    'Save Expense',
                    style: TextStyle(fontSize: 18, color: Colors.white),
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