import 'package:flutter/material.dart';
import 'package:travel/screen/expense_db_helper.dart';
import 'package:travel/screen/expense_model.dart';

class EditExpensePage extends StatefulWidget {
  final ExpenseItem expense;

  const EditExpensePage({Key? key, required this.expense}) : super(key: key);

  @override
  State<EditExpensePage> createState() => _EditExpensePageState();
}

class _EditExpensePageState extends State<EditExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  final ExpenseDatabase _database = ExpenseDatabase.instance;

  List<Map<String, dynamic>> _expenseItems = [];
  // Controllers for each category and amount field
  List<TextEditingController> _categoryControllers = [];
  List<TextEditingController> _amountControllers = [];

  @override
  void initState() {
    super.initState();
    _locationController.text = widget.expense.location;
    _descriptionController.text = widget.expense.description ?? '';
    _selectedDate = widget.expense.date;
    
    // Initialize expense items and controllers
    _expenseItems = widget.expense.categories
        .map((category) => {
              'category': category.name,
              'amount': category.amount.toString(),
            })
        .toList();
    
    // If no items, add an empty one
    if (_expenseItems.isEmpty) {
      _expenseItems.add({
        'category': '',
        'amount': '',
      });
    }
    
    // Create controllers for each item
    _createControllers();
  }

  void _createControllers() {
    // Clear existing controllers
    for (var controller in _categoryControllers) {
      controller.dispose();
    }
    for (var controller in _amountControllers) {
      controller.dispose();
    }
    
    _categoryControllers = [];
    _amountControllers = [];
    
    // Create new controllers for each expense item
    for (var item in _expenseItems) {
      _categoryControllers.add(TextEditingController(text: item['category']));
      _amountControllers.add(TextEditingController(text: item['amount']));
    }
  }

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

  void _addExpenseItem() {
    setState(() {
      _expenseItems.add({
        'category': '',
        'amount': '',
      });
      
      // Add new controllers for the new item
      _categoryControllers.add(TextEditingController(text: ''));
      _amountControllers.add(TextEditingController(text: ''));
    });
  }

  void _removeExpenseItem(int index) {
    setState(() {
      if (_expenseItems.length > 1) {
        // Remove the item
        _expenseItems.removeAt(index);
        
        // Dispose and remove controllers
        _categoryControllers[index].dispose();
        _amountControllers[index].dispose();
        _categoryControllers.removeAt(index);
        _amountControllers.removeAt(index);
      } else {
        // Clear the only item
        _expenseItems[0] = {'category': '', 'amount': ''};
        _categoryControllers[0].text = '';
        _amountControllers[0].text = '';
      }
    });
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      // Update expense items from controllers first
      for (int i = 0; i < _expenseItems.length; i++) {
        _expenseItems[i]['category'] = _categoryControllers[i].text;
        _expenseItems[i]['amount'] = _amountControllers[i].text;
      }
      
      final updatedExpense = ExpenseItem(
        id: widget.expense.id,
        location: _locationController.text,
        amount: _totalAmount,
        date: _selectedDate,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        categories: _expenseItems
            .where((item) =>
                item['category'].toString().isNotEmpty &&
                item['amount'].toString().isNotEmpty)
            .map((item) => ExpenseCategory(
                  name: item['category'],
                  amount: int.tryParse(item['amount']) ?? 0,
                ))
            .toList(),
      );

      await _database.update(updatedExpense);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    
    // Dispose all category and amount controllers
    for (var controller in _categoryControllers) {
      controller.dispose();
    }
    for (var controller in _amountControllers) {
      controller.dispose();
    }
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text(
          "Edit Expense",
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
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
              await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Expense'),
                  content: const Text('Are you sure you want to delete this expense?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await _database.delete(widget.expense.id!);
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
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
                  if (value == null || value.isEmpty) {
                    return 'Required field';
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
              const Text(
                'Expense Categories',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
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
                                IconButton(
                                  icon: const Icon(Icons.remove, color: Colors.black),
                                  onPressed: () => _removeExpenseItem(index),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _categoryControllers[index],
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
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 48,
                                  color: Colors.grey,
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _amountControllers[index],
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
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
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
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _saveExpense,
                  child: const Text(
                    'Update Expense',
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