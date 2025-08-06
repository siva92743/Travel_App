// import 'package:flutter/material.dart';
// import 'package:travel/screen/expense_model.dart';

// class AddExpensePage extends StatefulWidget {
//   const AddExpensePage({Key? key}) : super(key: key);

//   @override
//   State<AddExpensePage> createState() => _AddExpensePageState();
// }

// class _AddExpensePageState extends State<AddExpensePage> {
//   final _formKey = GlobalKey<FormState>();
//   final _locationController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _scrollController = ScrollController();
//   DateTime _selectedDate = DateTime.now();
  
//   // List to hold expense categories and amounts
//   List<Map<String, dynamic>> _expenseItems = [
//     {'category': '', 'amount': ''},
//     {'category': '', 'amount': ''},
//     {'category': '', 'amount': ''},
//   ];

//   int get _totalAmount {
//     int total = 0;
//     for (var item in _expenseItems) {
//       // Safely parse the amount string to integer
//       String amountStr = item['amount'] ?? '0';
//       amountStr = amountStr.trim();
//       if (amountStr.isNotEmpty) {
//         total += int.tryParse(amountStr) ?? 0;
//       }
//     }
//     return total;
//   }

//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2101),
//     );
//     if (picked != null && picked != _selectedDate) {
//       setState(() {
//         _selectedDate = picked;
//       });
//     }
//   }

//   void _addExpenseItem() {
//     setState(() {
//       _expenseItems.add({
//         'category': '',
//         'amount': '',
//       });
//     });
//   }

//   void _removeExpenseItem(int index) {
//     setState(() {
//       if (_expenseItems.length > 1) {
//         _expenseItems.removeAt(index);
//       } else {
//         // If it's the last item, just clear the values instead of removing
//         _expenseItems[0] = {'category': '', 'amount': ''};
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _locationController.dispose();
//     _descriptionController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F7F7),
//       appBar: AppBar(
//         title: const Text(
//           "Add Expense",
//           style: TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Colors.black,
//           ),
//         ),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: const Color(0xFFF7F7F7),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Location field
//               TextFormField(
//                 controller: _locationController,
//                 decoration: InputDecoration(
//                   labelText: 'Location*',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Required field';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 20),

//               // Date picker
//               InkWell(
//                 onTap: () => _selectDate(context),
//                 child: InputDecorator(
//                   decoration: InputDecoration(
//                     labelText: 'Date',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     filled: true,
//                     fillColor: Colors.white,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
//                         style: const TextStyle(fontSize: 16),
//                       ),
//                       const Icon(Icons.calendar_today, size: 20),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 30),

//               // Location title
//               const Text(
//                 'Location',
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Expense items table
//               Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey),
//                   color: Colors.white,
//                 ),
//                 child: Column(
//                   children: [
//                     // Table header
//                     Container(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       decoration: const BoxDecoration(
//                         border: Border(
//                           bottom: BorderSide(color: Colors.grey, width: 1.0),
//                         ),
//                       ),
//                                               child: Row(
//                         children: [
//                           const SizedBox(width: 48), // Space for remove button
//                           const Expanded(
//                             child: Text(
//                               'names',
//                               style: TextStyle(fontWeight: FontWeight.w500),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           Container(
//                             width: 1,
//                             height: 24,
//                             color: Colors.grey,
//                           ),
//                           const Expanded(
//                             child: Text(
//                               'amount',
//                               style: TextStyle(fontWeight: FontWeight.w500),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           const SizedBox(width: 48), // Space for add button
//                         ],
//                       ),
//                     ),
                    
//                     // Expense items list
//                     SizedBox(
//                       height: _expenseItems.length > 3 ? 180 : null, // Scrollable if more than 3 items
//                       child: ListView.builder(
//                         shrinkWrap: true,
//                         controller: _scrollController,
//                         itemCount: _expenseItems.length,
//                         itemBuilder: (context, index) {
//                           return Container(
//                             decoration: BoxDecoration(
//                               border: Border(
//                                 bottom: BorderSide(
//                                   color: Colors.grey.withOpacity(0.5),
//                                   width: 0.5,
//                                 ),
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 // Remove button
//                                 IconButton(
//                                   icon: const Icon(Icons.remove, color: Colors.black),
//                                   onPressed: () => _removeExpenseItem(index),
//                                   tooltip: 'Remove item',
//                                   splashRadius: 20,
//                                 ),
//                                 // Category field
//                                 Expanded(
//                                   child: TextField(
//                                     decoration: const InputDecoration(
//                                       hintText: 'names',
//                                       border: InputBorder.none,
//                                       contentPadding: EdgeInsets.symmetric(horizontal: 8),
//                                     ),
//                                     onChanged: (value) {
//                                       setState(() {
//                                         _expenseItems[index]['category'] = value;
//                                       });
//                                     },
//                                   ),
//                                 ),
//                                 // Divider line
//                                 Container(
//                                   width: 1,
//                                   height: 48,
//                                   color: Colors.grey,
//                                 ),
//                                 // Amount field
//                                 Expanded(
//                                   child: TextField(
//                                     keyboardType: TextInputType.number,
//                                     decoration: const InputDecoration(
//                                       hintText: 'amount',
//                                       border: InputBorder.none,
//                                       contentPadding: EdgeInsets.symmetric(horizontal: 8),
//                                     ),
//                                     onChanged: (value) {
//                                       setState(() {
//                                         _expenseItems[index]['amount'] = value;
//                                       });
//                                     },
//                                   ),
//                                 ),
//                                 // Add button (only shown on the last row)
//                                 index == _expenseItems.length - 1
//                                   ? IconButton(
//                                       icon: const Icon(Icons.add, color: Colors.black),
//                                       onPressed: _addExpenseItem,
//                                       tooltip: 'Add new item',
//                                       splashRadius: 20,
//                                     )
//                                   : const SizedBox(width: 48), // Placeholder for the add button
//                               ],
//                             ),
//                           );
//                         },
//                       ),
//                     ),
                    
//                     // Total row
//                     Container(
//                       decoration: const BoxDecoration(
//                         border: Border(
//                           top: BorderSide(color: Colors.grey, width: 0.5),
//                         ),
//                       ),
//                       padding: const EdgeInsets.only(left: 20, top: 20, bottom: 20),
//                       alignment: Alignment.centerLeft,
//                       child: Row(
//                         children: [
//                           const Text(
//                             'total = ',
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Text(
//                             'amount',
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 20),
//               TextFormField(
//                 controller: _descriptionController,
//                 decoration: InputDecoration(
//                   labelText: 'Description (Optional)',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                 ),
//                 maxLines: 3,
//               ),
//               const Spacer(),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.black,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                   ),
//                   onPressed: () {
//                     if (_formKey.currentState!.validate()) {
//                       Navigator.pop(
//                         context,
//                         ExpenseItem(
//                           location: _locationController.text,
//                           amount: _totalAmount,
//                           date: _selectedDate,
//                           description: _descriptionController.text.isEmpty
//                               ? null
//                               : _descriptionController.text,
//                         ),
//                       );
//                     }
//                   },
//                   child: const Text(
//                     'Save Expense',
//                     style: TextStyle(fontSize: 18, color: Colors.white),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }