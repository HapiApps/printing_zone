// import 'dart:convert';
// import 'package:aruu_billing/res/components/esc.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../models/place_order.dart';
// import '../../res/components/k_text.dart';
// import '../../view_models/billing_provider.dart';
// import '../../res/colors.dart';
//
//
// class HoldBillsScreen extends StatefulWidget {
//   const HoldBillsScreen({Key? key}) : super(key: key);
//
//   @override
//   State<HoldBillsScreen> createState() => _HoldBillsScreenState();
// }
//
// class _HoldBillsScreenState extends State<HoldBillsScreen> {
//   @override
//   void initState() {
//     super.initState();
//     Provider.of<BillingProvider>(context, listen: false).loadHeldBillsFromPrefs();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final billingProvider = Provider.of<BillingProvider>(context);
//
//     return EscBackWrapper(
//       child: Scaffold(
//         appBar: AppBar(
//           title: const MyText(text: 'Release Bills Details',color: AppColors.primary,),
//         ),
//         body: billingProvider.heldOrders.isEmpty
//             ? const Center(child: Text('No hold bills found'))
//             : Padding(
//           padding: const EdgeInsets.fromLTRB(30, 10, 30, 10),
//           child: SingleChildScrollView(
//             scrollDirection: Axis.vertical,
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
//                 child: DataTable(
//                   showCheckboxColumn: false,
//                   headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
//                   columnSpacing: 30,
//                   columns: const [
//                     DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
//                     DataColumn(label: Text('Bill No', style: TextStyle(fontWeight: FontWeight.bold))),
//                     DataColumn(label: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
//                     DataColumn(label: Text('Bill Amount', style: TextStyle(fontWeight: FontWeight.bold))),
//                     DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
//                   ],
//                   rows: List.generate(
//                     billingProvider.heldOrders.length,
//                         (index) {
//                       final data = billingProvider.heldOrders[index];
//                       return DataRow(
//
//                         onSelectChanged: (_) => _showBillDetails(context, data),
//                         cells: [
//                           DataCell(Text(data.createdTs.toString())),
//                           DataCell(Text(data.id.toString())),
//                           DataCell(Text(data.customerName.isEmpty ? "-" : data.customerName)),
//                           DataCell(Text("₹${data.orderGrandTotal}")),
//                           DataCell(
//                             Row(
//                               children: [
//                                // IconButton(
//                                 //   icon: const Icon(Icons.shopping_cart_outlined, color: Colors.grey),
//                                 //   onPressed: () => _showBillDetails(context, data),
//                                 // ),
//                                 ElevatedButton(
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: AppColors.primary,
//                                     shape: const StadiumBorder(),
//                                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                                   ),
//                                   onPressed: () async {
//                                     // Release the held bill
//                                     await billingProvider.releaseHeldBill(index,context); // removes the bill safely
//                                     // do NOT Navigator.pop here
//                                     setState(() {}); // rebuild the screen
//
//                                     // Navigate back to main billing screen
//                                     Navigator.pop(context, true);
//
//                                     // Optional: show confirmation
//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       SnackBar(
//                                         content: Text('Bill released to main billing screen'),
//                                         backgroundColor: Colors.green,
//                                       ),
//                                     );
//                                   },
//                                   child: const Text("Release", style: TextStyle(color: Colors.white, fontSize: 12)),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showBillDetails(BuildContext context, Order order) {
//     final products = order.products;
//     final product = order.products.map((e) => e.product.pTitle ?? '').toList();
//     final productsUnit = order.products.map((e) => e.product.isLoose == '1' ? 'kg' : 'pcs').toList();
//     final quantity = order.products.map((e) => e.variation ?? e.quantity ?? 0).toList();
//     final mrp = order.products.map((e) => e.product.mrp ?? 0).toList();
//     final outPrice = order.products.map((e) => e.calculateSubtotal()).toList();
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Products"),
//         content: SizedBox(
//           width: 700,
//           child: SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               columns: [
//                 DataColumn(label: MyText(text: "Product", color: Colors.black, fontWeight: FontWeight.bold)),
//                 DataColumn(label: MyText(text: "Qty", color: Colors.black, fontWeight: FontWeight.bold)),
//                 DataColumn(label: MyText(text: "Price", color: Colors.black, fontWeight: FontWeight.bold)),
//               ],
//               rows: List.generate(products.length, (index) {
//                 return DataRow(
//                   cells: [
//                     DataCell(Text(products.length > index ? product[index].toString() : '')),
//
//                     DataCell(Text(quantity.length > index ? quantity[index].toString() : '')),
//
//                     DataCell(Text(outPrice.length > index ? "₹${outPrice[index]}" : '')),
//                   ],
//                 );
//               }),
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Close"),
//           ),
//         ],
//       )
//       ,
//     );
//   }
// }



import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../res/colors.dart';
import '../../res/components/k_text.dart';
import '../../view_models/billing_provider.dart';

class HoldBillsScreen extends StatefulWidget {
  const HoldBillsScreen({Key? key}) : super(key: key);

  @override
  State<HoldBillsScreen> createState() => _HoldBillsScreenState();
}

class _HoldBillsScreenState extends State<HoldBillsScreen> {
  final FocusNode _keyboardFocusNode = FocusNode();
  int selectedRowIndex = -1;

  @override
  void initState() {
    super.initState();

    Provider.of<BillingProvider>(context, listen: false)
        .loadHeldBillsFromPrefs();

    // 🔥 IMPORTANT
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _keyboardFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _closeAndFocusProduct(BillingProvider provider) {
    Navigator.pop(context, true);
    Future.delayed(const Duration(milliseconds: 100), () {
      provider.dropdownFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final billingProvider = Provider.of<BillingProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const MyText(
          text: 'Release Bills Details',
          color: AppColors.primary,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _closeAndFocusProduct(billingProvider);
          },
        ),
      ),
      // 🔥 KEYBOARD HANDLER (TOP LEVEL)
      body: RawKeyboardListener(
        focusNode: _keyboardFocusNode,
        onKey: (event) {
          if (event is! RawKeyDownEvent) return;
          // ESC
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            _closeAndFocusProduct(billingProvider);
          }
          // ⬇ DOWN
          else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            setState(() {
              if (selectedRowIndex <
                  billingProvider.heldOrders.length - 1) {
                selectedRowIndex++;
              }
            });
          }
          // ⬆ UP
          else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            setState(() {
              if (selectedRowIndex > 0) {
                selectedRowIndex--;
              }
            });
          }
          // ⏎ ENTER
          else if (event.logicalKey == LogicalKeyboardKey.enter) {
            if (selectedRowIndex >= 0 &&
                selectedRowIndex < billingProvider.heldOrders.length) {
              billingProvider.releaseHeldBill(
                  selectedRowIndex,context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                  Text('Bill released to main billing screen'),
                  backgroundColor: Colors.green,
                ),
              );
              _closeAndFocusProduct(billingProvider);
            }
          }
        },
        child: billingProvider.heldOrders.isEmpty
            ? const Center(child: Text('No hold bills found'))
            : Padding(
          padding: const EdgeInsets.fromLTRB(30, 10, 30, 10),
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth:
                  MediaQuery.of(context).size.width,
                ),
                child: DataTable(
                  showCheckboxColumn: false,
                  headingRowColor:
                  MaterialStateProperty.all(
                      Colors.grey.shade200),
                  dataRowColor:
                  MaterialStateProperty.resolveWith(
                        (states) {
                      if (states
                          .contains(MaterialState.selected)) {
                        return Colors.blue.shade100;
                      }
                      return null;
                    },
                  ),
                  columnSpacing: 30,
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Bill No')),
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Bill Amount')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: List.generate(
                    billingProvider.heldOrders.length,
                        (index) {
                      final data =
                      billingProvider.heldOrders[index];

                      return DataRow(
                        selected:
                        selectedRowIndex == index,
                        onSelectChanged: (_) {
                          setState(() async {
                            selectedRowIndex = index;
                            await billingProvider
                                .releaseHeldBill(index,context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Bill released to main billing screen'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          });
                        },
                        cells: [
                          DataCell(Text(
                              data.createdTs.toString())),
                          DataCell(
                              Text(data.id.toString())),
                          DataCell(Text(
                            data.customerName.isEmpty
                                ? "-"
                                : data.customerName,
                          )),
                          DataCell(Text(
                              "₹${data.orderGrandTotal}")),
                          DataCell(
                            ElevatedButton(
                              style: ElevatedButton
                                  .styleFrom(
                                backgroundColor:
                                AppColors.primary,
                                shape:
                                const StadiumBorder(),
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                    horizontal:
                                    10),
                              ),
                              onPressed: () async {
                                await billingProvider
                                    .releaseHeldBill(
                                    index,context);
                                print("Billing items count: ${billingProvider.billingItems.length}");
                                ScaffoldMessenger.of(
                                    context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Bill released to main billing screen'),
                                    backgroundColor:
                                    Colors.green,
                                  ),
                                );

                                _closeAndFocusProduct(
                                    billingProvider);
                              },
                              child: const Text(
                                "Release",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
