import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:aruu_billing/data/local_data.dart';
import 'package:aruu_billing/models/order_details.dart';
import 'package:aruu_billing/repo/place_order_repo.dart';
import 'package:aruu_billing/repo/products_repo.dart';
import 'package:aruu_billing/utils/toast_messages.dart';
import 'package:provider/provider.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../models/bill_obj.dart';
import '../models/billing_product.dart';
import '../models/place_order.dart';
import '../models/products_response.dart';
import '../models/return_qty.dart';
import '../res/colors.dart';
import '../res/components/buttons.dart';
import '../res/components/esc.dart';
import '../res/components/k_text.dart';
import '../res/components/k_text_field.dart';
import '../res/components/keyboard_search.dart';
import '../utils/input_formatters.dart';
import '../utils/text_formats.dart';
import '../views/billing_view/new_billing_screen.dart';
import '../views/billing_view/printing_billing_screen.dart';
import '../views/orders/order_detail_page.dart';
import '../views/pdf/bill_pdf.dart';
import 'customer_provider.dart';

class BillingProvider with ChangeNotifier {
  final ProductsRepository _productsRepo = ProductsRepository();
  final PlaceOrderRepository _placeOrderRepo = PlaceOrderRepository();

  RoundedLoadingButtonController printAfterChangeButtonControllerHold = RoundedLoadingButtonController();
  final FocusNode dropdownFocusNode = FocusNode();
  Order? currentOrder;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _selectedDate = 'Today';

  String get selectedDate => _selectedDate;

  void changeDateFilter(String value) {
    _selectedDate = value;
    notifyListeners();
  }

  String stDate = '';
  String enDate = '';
  PickerDateRange? selectedRange;

  void setDateRange(PickerDateRange? range) {
    selectedRange = range;

    if (range != null) {
      final start = range.startDate!;
      final end = range.endDate ?? DateTime.now();

      stDate = _formatDate(start);
      enDate = _formatDate(end);

      final endForApi = end.add(const Duration(days: 0));
      getAllOrderDetails(start.toString(), endForApi.toString());
    } else {
      stDate = '';
      enDate = '';
    }

    notifyListeners();
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")}";
  }

  /// --------------- Cashier Tab ---------------------
  TextEditingController cashierNameController =
      TextEditingController(text: localData.userName);
  TextEditingController cashierCounter = TextEditingController();

  /// ------------- Fetch Products -------------------

  List<ProductData> _productsList = [];
  List<ProductData> get productsList => _productsList;

  // API Call For Products :
  Future<void> getProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _productsRepo.getProducts();

      if (response.responseCode == 200) {
        dropdownFocusNode.requestFocus();
        _productsList = response.productList ?? [];
        //print("products ${_productsList.length}");
        for (int i = 0; i < _productsList.length; i++) {
          //print("barcode ${_productsList[i].barcode} ${_productsList[i].pTitle} ${_productsList[i].pVariation}${_productsList[i].unit}");
        }
      } else {
        _productsList = [];
      }

      log("Products List : ${_productsList.length}");
    } catch (e) {
      Exception("getProducts Error : $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  ///-------------clear bill-------
  void clearBillingData(BuildContext context) {
    _billingItems = [];
    calculateTotalDiscount();
    quantityControllers.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dropdownFocusNode.requestFocus();
    });
    calculateTotalItems();
    calculatedGrandTotal();
    Provider.of<CustomersProvider>(context,listen: false).resetCustomerDetails();
    paymentReceived.clear();
  }
  /// ----------- Billing Calculations ---------------

  List<BillingItem> _billingItems = [];
  List<BillingItem> get billingItems => _billingItems;

  ProductData? selectedProduct;

  List<TextEditingController?> variationControllers = [];
  List<TextEditingController?> quantityControllers  = [];
  List<TextEditingController?> sizeControllers      = [];
  List<TextEditingController?> amountControllers    = [];
  List<TextEditingController?> gstControllers       = [];

  void initializeControllers(List<BillingItem> items) {
    variationControllers = List.generate(
      items.length,
      (_) => TextEditingController(),
    );
    quantityControllers = List.generate(
      items.length,
      (_) => TextEditingController(),
    );
  }

  void setBillingItems(List<BillingItem> items) {
    _billingItems = items;
    initializeControllers(items);
  }

  // final FocusNode productFocusNode = FocusNode();
  //
  // void showAddProductDialog(BuildContext context) {
  //   TextEditingController productController = TextEditingController();
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) {
  //       return EscBackWrapper(
  //         child: AlertDialog(
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //           title: const Text(
  //             "Add Product",
  //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //           ),
  //           content: TextField(
  //             // autofocus: true,
  //             focusNode: productFocusNode,
  //             controller: productController,
  //             decoration: const InputDecoration(
  //               labelText: "Enter Product Name",
  //               border: OutlineInputBorder(),
  //             ),
  //             onChanged: (value){
  //               if (value.toString().isNotEmpty) {
  //                 String newValue = value.toString()[0].toUpperCase() + value.toString().substring(1);
  //                 if (newValue != value) {
  //                   productController.value = productController.value.copyWith(
  //                     text: newValue,
  //                     selection: TextSelection.collapsed(offset: newValue.length),
  //                   );
  //                 }
  //               }
  //             },
  //           ),
  //           actions: [
  //             TextButton(
  //               onPressed: () {
  //                 Navigator.pop(context);
  //               },
  //               child: const Text("Cancel"),
  //             ),
  //             ElevatedButton(
  //               onPressed: () async {
  //                 if (productController.text.trim().isNotEmpty) {
  //                   Navigator.pop(context);
  //                   final response = await _placeOrderRepo.insertProduct(name: productController.text.trim(), context: context);
  //                   print("Insert Product Response:$response");
  //                   getProducts();
  //                 }
  //               },
  //               child: const Text("Add"),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  // Add Billing Items : (Add Billing Item From the Header)

  void showAddProductDialog(BuildContext context) {
    final TextEditingController productController = TextEditingController();
    final FocusNode productFocusNode = FocusNode();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!productFocusNode.hasFocus) {
            productFocusNode.requestFocus();
          }
        });
        return RawKeyboardListener(
          focusNode: FocusNode(),
          onKey: (event) {
            if (event is RawKeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.escape) {
              Navigator.pop(context);
              dropdownFocusNode.requestFocus(); // 🔹 Focus moves to dropdown
            }
          },
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text(
              "Add Product",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
             content: TextField(
            focusNode: productFocusNode,
            controller: productController,
            textInputAction: TextInputAction.done, // 👈 Enter = Done
            decoration: const InputDecoration(
              labelText: "Enter Product Name",
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                String newValue = value[0].toUpperCase() + value.substring(1);
                if (newValue != value) {
                  productController.value = productController.value.copyWith(
                    text: newValue,
                    selection: TextSelection.collapsed(offset: newValue.length),
                  );
                }
              }
            },
            onSubmitted: (value) async { // 👈 Enter press pannina idhu run aagum
              if (value.trim().isNotEmpty) {
                Navigator.pop(context);
                await _placeOrderRepo.insertProduct(
                  name: value.trim(),
                  context: context,
                );
                getProducts();
              }
            },
          ),
          actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  dropdownFocusNode.requestFocus();
                },
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (productController.text.trim().isNotEmpty) {
                    Navigator.pop(context);
                    await _placeOrderRepo.insertProduct(
                      name: productController.text.trim(),
                      context: context,
                    );
                    getProducts();
                    dropdownFocusNode.requestFocus();
                  }
                },
                child: const Text("Add"),
              ),
            ],
          ),
        );
      },
    );
  }

  // void addBillingItem(BillingItem newItem) {
  //   // Check if the product already exists in the list
  //   final existingIndex = _billingItems.indexWhere((item) => item.product.id == newItem.product.id);
  //
  //   // if (existingIndex != -1) {
  //   //   // Update the existing item
  //   //   final existingItem = _billingItems[existingIndex];
  //   //
  //   //   final updatedItem = BillingItem(
  //   //     id: existingItem.id,
  //   //     product: existingItem.product,
  //   //     productTitle: existingItem.productTitle,
  //   //     variation: existingItem.product.isLoose == '1'
  //   //         ? existingItem.variation + newItem.variation
  //   //         : 1,
  //   //     variationUnit: existingItem.variationUnit,
  //   //     quantity: existingItem.product.isLoose == '0'
  //   //         ? existingItem.quantity + newItem.quantity
  //   //         : 1,
  //   //       pouchQuantity: 1,
  //   //     lamination: 0
  //   //   );
  //   //
  //   //   _billingItems[existingIndex] = updatedItem; // Replace the old item
  //   //   variationControllers[existingIndex]?.text =
  //   //       updatedItem.variation.toString();
  //   //   quantityControllers[existingIndex]?.text =
  //   //       updatedItem.quantity.toString();
  //   // } else {
  //     // Add the new item if it doesn't exist
  //     _billingItems.add(newItem);
  //
  //     // Initialize controllers for the new item
  //     variationControllers
  //         .add(TextEditingController(text: newItem.variation.toString()));
  //     quantityControllers
  //         .add(TextEditingController(text: newItem.quantity.toString()));
  //   //}
  //
  //   notifyListeners(); // Notify listeners about the change
  // }

  // Update Temporary Variation or Quantity for a Product (Headers) :


  void addBillingItem(BillingItem newItem) {
    // Check if the product already exists in the list
    final existingIndex = _billingItems.indexWhere((item) => item.product.id == newItem.product.id);
    _billingItems.add(newItem);
    // Initialize controllers for the new item
    variationControllers
        .add(TextEditingController(text: newItem.variation.toString()));
    quantityControllers
        .add(TextEditingController(text: newItem.quantity.toString()));
    //}

    notifyListeners(); // Notify listeners about the change
  }


  double temporaryVariation = 1.0;
  int temporaryQuantity = 1;

  // Header Billing
  void updateTemporaryFields({double? variation, int? quantity}) {
    if (variation != null) temporaryVariation = variation;
    if (quantity != null) temporaryQuantity = quantity;
    notifyListeners();
  }

  String _variation = "";
  String get variation => _variation;
  void changeVariation(String value) {
    _variation = value;
    notifyListeners();
  }

  // Update Billing Items : (For Edit Option)
  void updateBillingItem(int index,
      {required String isLoose, double? variation, int? quantity}) {
    if (index < 0 || index >= billingItems.length) {
      log("Invalid index: $index");
      return; // Exit if index is invalid
    }

    if (variation != null && isLoose == '1') {
      billingItems[index].variation = variation;

      // Ensure the controller exists
      if (variationControllers[index] != null) {
        variationControllers[index]!.value = TextEditingValue(
          text: variation.toString(),
          selection:
              TextSelection.collapsed(offset: variation.toString().length),
        );
      } else {
        log("Variation controller for index $index is null");
      }
    }

    if (quantity != null && isLoose == '0') {
      billingItems[index].quantity = quantity;

      // Ensure the controller exists
      if (quantityControllers[index] != null) {
        quantityControllers[index]!.value = TextEditingValue(
          text: quantity.toString() == "0" ? "" : quantity.toString(),
          selection:
              TextSelection.collapsed(offset: quantity.toString().length),
        );
      } else {
        log("Quantity controller for index $index is null");
      }
    }
    notifyListeners();
  }

  // void updateGSTItem(int index, {required String isLoose, double? variation, int? gst}) {
  //   if (index < 0 || index >= billingItems.length) {
  //     log("Invalid index: $index");
  //     return; // Exit if index is invalid
  //   }
  //   if (gst != null && isLoose == '0') {
  //     billingItems[index].sgst = gst.toString();
  //
  //     if (gstControllers[index] != null) {
  //       gstControllers[index]!.value = TextEditingValue(
  //         text: gst.toString()=="0"?"":gst.toString(),
  //         selection:
  //         TextSelection.collapsed(offset: quantity.toString().length),
  //       );
  //     } else {
  //       log("Quantity controller for index $index is null");
  //     }
  //   }
  //
  //   notifyListeners();
  // }

  /// Remove a billing item
  void removeBillingItem({required int index}) {
    if (index < 0 || index >= billingItems.length) return;
    billingItems.removeAt(index);
    variationControllers.removeAt(index);
    quantityControllers.removeAt(index);
    calculatedMrpSubtotal();
    calculateTotalItems();
    calculateTotalDiscount();
    calculatedGrandTotal();
    notifyListeners();
  }

  /// Calculate the grand total
  double get grandTotal {
    return billingItems.fold(
        0.0, (sum, item) => sum + item.calculateSubtotal());
  }

  /// Total No of Billing Items :
  int calculateTotalItems() {
    return billingItems.fold(0, (total, item) => total + item.quantity);
  }

  // Total Discount of Billing Items :
  String calculateTotalDiscount() {
    return TextFormat.formattedAmount(billingItems.fold(
        0.0, (total, item) => total + item.calculateDiscount()));
  }

  // Grand Total of Billing Items :
  // double calculatedGrandTotal() {
  //   return billingItems.fold(
  //       0.0, (total, item) => total + item.calculateSubtotal());
  // }
  double calculatedGrandTotal() {
    // Step 1: Total from all products
    double productsTotal = billingItems.fold(
      0.0,
      (total, item) => total + item.calculatePouchSubtotal(),
    );
    double totalGst = calculateTotalGST();
    // Step 2: Get bill-level charges
    double cuttingPercent = double.tryParse(cuttingCharge.text) ?? 0.0;
    double loadingPercent = double.tryParse(loadingCharge.text) ?? 0.0;
    double freightPercent = double.tryParse(freightCharge.text) ?? 0.0;

    // Step 3: Calculate amounts
    double cuttingAmount = (productsTotal * cuttingPercent) / 100;
    double loadingAmount = (productsTotal * loadingPercent) / 100;
    double freightAmount = (productsTotal * freightPercent) / 100;

    // Step 4: Return final total
    return productsTotal +
        cuttingAmount +
        loadingAmount +
        freightAmount +
        totalGst;
  }

  // String calculatedMrpSubtotal() {
  //   return TextFormat.formattedAmount(billingItems.fold(
  //       0.0, (total, item) => total + item.calculateMrpSubtotal()));
  // }//aruu

  String calculatedMrpSubtotal() {
    double total = billingItems.fold(
      0.0,
          (sum, item) => sum + item.calculatePouchSubtotal(),
    );
    return total.toString(); // returns plain number, no ₹ symbol
  }
//print

  int calculatedTotalProducts() => billingItems.length;
  bool _isGstEnabled = false;
   bool get isGstEnabled => _isGstEnabled;
  void updateGstStatus(bool value) {
    _isGstEnabled = value;
    notifyListeners(); // refresh UI
  }
  //int calculatedTotalQuantity() => billingItems.fold(0, (total, item) => total + item.quantity);
  // int calculatedTotalQuantity() {
  //   return billingItems.fold<int>(0, (total, item) {
  //     if (item.product.isLoose == "1") {
  //       final double variation = item.variation;
  //       final double qty = item.quantity.toDouble();
  //       return total + (variation * qty).round();
  //     } else {
  //       return total + item.quantity;
  //     }
  //   });
  // }
  // double calculatedTotalQuantity() {
  //   return billingItems.fold<double>(0.0, (total, item) {
  //     if (item.product.isLoose == "1") {
  //       final double variation = item.variation;
  //       final double qty = item.quantity.toDouble();
  //       // convert grams to kg => 200 g = 0.2 kg
  //       return total + ((variation / 1000) * qty);
  //     } else {
  //       return total + item.quantity;
  //     }
  //   });
  // }
  double calculatedTotalQuantity() {
    double total = billingItems.fold<double>(0.0, (total, item) {
      if (item.product.isLoose == "1") {
        // Loose product counts as 1
        return total + 1;
      } else {
        // Normal product counts by its quantity
        return total + item.quantity.toDouble();
      }
    });

    return total; // no need to fix decimals for count
  }

  double getMrpSubtotalValue() {
    return billingItems.fold(
      0.0,
          (total, item) => total + item.calculatePouchSubtotal(),
    );
  }

  double getTotalSubtotal() {
    return billingItems.fold(
      0.0, (sum, item) => sum + item.calculateSubtotal(),
    );
  }

  double getTotalPouchSubtotal() {
    return billingItems.fold(
      0.0,
          (sum, item) => sum + item.calculatePouchSubtotal(),

    );

  }

  double getOnlyPouchAmount() {
    return billingItems.fold(
        0.0,
            (sum, item) => sum + item.calculatePouchAmount(item.pouchQuantity, item.product.pouchAmount.toString())
    ).roundToDouble();
  }
  // double getOnlyPouchAmount() {
  //   double subtotal = getTotalSubtotal();
  //   double  pouchtotal= getTotalPouchSubtotal();
  //   double pouchtotalamount = pouchtotal - subtotal;
  //   print("pouchtotal${pouchtotal}");
  //   print("subtotal${subtotal}");
  //   print("pouchtotalamount${pouchtotalamount}");
  //   return pouchtotalamount.roundToDouble();
  //
  // }

  // double getOnlyLaminationAmount() {
  //   return billingItems.fold(
  //       0.0, (sum, item) => sum + item.lamination.toDouble()
  //   ).roundToDouble();
  // }
  double getOnlyLaminationAmount() {
    double total = 0.0;

    for (final item in billingItems) {
      if (item.sizeController.text.isEmpty) continue;

      String cleaned =
      item.sizeController.text.replaceAll("X", "*").replaceAll("x", "*");
      List<String> parts = cleaned.split('*');

      if (parts.length < 2) continue;

      double l = double.tryParse(parts[0].trim()) ?? 0;
      double w = double.tryParse(parts[1].trim()) ?? 0;

      double sqft = l * w;

      double laminationCharge = item.lamination * sqft;

      total += laminationCharge;
    }

    return total;
  }


  double getGstAmount() {
    if (!isGstEnabled) return 0;
    double subtotal = getMrpSubtotalValue();
    double gst = subtotal * 0.18;
    return gst.roundToDouble();

  }

  double getFinalAmount() {
    double total = getMrpSubtotalValue() + getGstAmount();
    return double.parse(total.toStringAsFixed(2));
  }
  double calculateTotalGST() {
    return billingItems.fold(
      0.0,
      (sum, item) => sum + (double.tryParse(item.sgst) ?? 0.0),
    );
  }
  double calculateTotalGSTAmount() {
    if (!isGstEnabled) return 0;
    return billingItems.fold(
      0.0,
          (sum, item) => sum + (double.tryParse(item.sgst) ?? 0.0),
    );
  }


  List<BillingItem> items = [];



  // double getOnlyPouchAmount() {
  //   return billingItems.fold(
  //     0.0,
  //         (sum, item) {
  //       double itemSubtotal = item.calculateSubtotal();
  //       double pouchSubtotal = item.calculatePouchSubtotal();
  //       double pouchOnly = pouchSubtotal - itemSubtotal;
  //       print("itemSubtotal$itemSubtotal");
  //       print("pouchOnly$pouchOnly");
  //       return sum + pouchOnly;
  //     },
  //   );
  // }



  double calculateTotalCGST() {
    if (!isGstEnabled) return 0;
    return calculateTotalGST() / 2;
  }

  double calculateTotalSGST() {
    if (!isGstEnabled) return 0;
    return calculateTotalGST() / 2;
  }

  double calculateRoundOff() =>
      (calculatedGrandTotal().roundToDouble() - calculatedGrandTotal());

  /// --------- Print Bill / Place Order ---------------
  RoundedLoadingButtonController printButtonController =
      RoundedLoadingButtonController();
  RoundedLoadingButtonController paymentButtonController =
      RoundedLoadingButtonController();

  final BillPdf pdfService = BillPdf();

  Future<void> showPasswordDialog(BuildContext context) async {
    TextEditingController passwordController = TextEditingController();
    final FocusNode passwordFocusNode = FocusNode();
    bool isVisible = false;
    String? errorText;

    Future<void> submitPassword(StateSetter setState) async {
      if (passwordController.text == localData.password) {
        Navigator.pop(context);
        // 🔥 open OrderDetailPage and WAIT for result
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => const OrderDetailPage(),
          ),
        );
        // 🔥 OrderDetailPage close aana apram
        if (result == true) {
          Future.delayed(const Duration(milliseconds: 100), () {
            dropdownFocusNode.requestFocus();
          });
        }
      } else {
        setState(() {
          errorText = "Incorrect password";
        });
      }
    }

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          passwordFocusNode.requestFocus();
        });
        return StatefulBuilder(
          builder: (context, setState) {
            return RawKeyboardListener(
              focusNode: FocusNode(),
              onKey: (event) {
                if (event is RawKeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.escape) {
                  Navigator.pop(context);
                  dropdownFocusNode.requestFocus(); // 🔹 Focus moves to dropdown
                }
              },
              child: AlertDialog(
                title: const Text("Enter Password"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      focusNode: passwordFocusNode,
                      autofocus: true,
                      controller: passwordController,
                      obscureText: !isVisible,
                      textInputAction: TextInputAction.done, // 👈 important
                      onSubmitted: (_) {
                        submitPassword(setState); // 👈 Enter press
                      },
                      decoration: InputDecoration(
                        hintText: "Password",
                        errorText: errorText,
                        suffixIcon: IconButton(
                          icon: Icon(
                            isVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isVisible = !isVisible;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () { Navigator.pop(context);
                    Future.delayed(const Duration(milliseconds: 100), () {
                      dropdownFocusNode.requestFocus();
                    });
                    },
                    child: const Text("Cancel"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      submitPassword(setState); // 👈 Button click
                    },
                    child: const Text("Submit"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  void showReturnQuantityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final billingProvider = Provider.of<BillingProvider>(context, listen: false);

        bool isMultiple = false;
        List<String> scannedStocks = [];
        String? scannedProductName;
        String? scannedProductId;
        String? scannerBatchId;
        int quantity = 1;

        final quantityController = TextEditingController();
        final dropdownController = TextEditingController();
        final dropdownFocusNode = FocusNode();
        final fieldFocusNode = FocusNode();

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text(
                "Return Quantity",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          // Toggle between scan/search
                          IconButton(
                            tooltip: billingProvider.barcodeMode
                                ? 'Switch to Product Search'
                                : 'Switch to Barcode Scan',
                            icon: Icon(
                              billingProvider.barcodeMode
                                  ? Icons.search
                                  : Icons.qr_code_scanner,
                              color: Colors.grey[700],
                            ),
                            onPressed: () {
                              billingProvider.barcodeModeChange();
                              setDialogState(() {});
                            },
                          ),
                          const SizedBox(width: 8),
                          Text(
                            billingProvider.barcodeMode
                                ? "Barcode Scan Mode"
                                : "Product Search Mode",
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      /// 🔹 Barcode or Search Field
                      billingProvider.barcodeMode
                          ? MyTextField(
                        width: 350,
                        height: 45,
                        controller: billingProvider.barcodeScanner,
                        labelText: 'Scan barcode...',
                        autofocus: true,
                        onEditingComplete: () {
                          final barcode = billingProvider.barcodeScanner.text.trim();
                          if (barcode.isEmpty) return;

                          try {
                            final product = billingProvider.productsList.firstWhere(
                                  (p) => p.barcode == barcode,
                            );
                            billingProvider.selectedProduct = product;
                            setDialogState(() {
                              scannedProductName =
                              "${product.pTitle} - ${product.pVariation}${product.unit}";
                              scannedProductId = product.id.toString();
                              scannerBatchId = product.batchNo.toString();
                            });
                            billingProvider.barcodeScanner.clear();
                          } catch (e) {
                            Toasts.showToastBar(
                              context: context,
                              text: "Invalid barcode. Please scan correct one.",
                              color: Colors.red,
                            );
                          }
                        }, isOptional: false,
                      )
                          : KeyboardDropdownField<ProductData>(
                        focusNode: dropdownFocusNode,
                        items: billingProvider.productsList,
                        hintText: "Search Product...",
                        labelText: "Product",
                        borderRadius: 5,
                        borderColor:
                        Colors.grey.shade300,
                        textEditingController: dropdownController,
                        // labelBuilder: (product) => product.isLoose == '0'
                        //     ? '${product.pTitle} ${product.pVariation}${product.unit}'
                        //     : '${product.pTitle} (${product.pVariation})',
                        labelBuilder: (product) => '${product.pTitle}',
                        itemBuilder: (product) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${product.pTitle}',
                                // product.isLoose == '0'
                                //     ? '${product.pTitle} ${product.pVariation}${product.unit}'
                                //     : '${product.pTitle} (${product.pVariation})',
                                style: const TextStyle(fontSize: 14),
                              ),
                              // Text(
                              //   product.isLoose == '1'
                              //       ? "₹${(double.parse(product.mrp.toString()) / (double.parse(product.stockQty.toString()) / 1000)).toStringAsFixed(1)}/kg"
                              //       : "₹${double.parse(product.mrp.toString()).toStringAsFixed(1)}",
                              //   style: const TextStyle(
                              //     color: Colors.orange,
                              //     fontSize: 14,
                              //   ),
                              // ),
                            ],
                          ),
                        ),

                        onSelected: (product) {
                          billingProvider.selectedProduct = product;

                          setDialogState(() {
                            scannedProductName =
                            "${product.pTitle} - ${product.pVariation}${product.unit}";
                            scannedProductId = product.id.toString();
                            scannerBatchId = product.batchNo.toString();
                          });
                        },
                        onClear: () {
                          billingProvider.selectedProduct = null;
                          dropdownController.clear();
                        },

                      ),

                      const SizedBox(height: 15),

                      /// 🔹 Product Info
                      if (scannedProductName != null)
                        Container(
                          width: 350,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Product ID: $scannedProductId",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text("Product Name: $scannedProductName"),
                            ],
                          ),
                        ),

                      const SizedBox(height: 15),

                      /// 🔹 Quantity Field
                      MyTextField(
                        width: 350,
                        height: 45,
                        controller: quantityController,
                        labelText: 'Quantity',
                        keyboardType: TextInputType.number,
                        onChanged: (val) => quantity = int.tryParse(val) ?? 1, isOptional: true,
                      ),

                      const SizedBox(height: 20),

                      /// 🔹 Submit Button (no Snackbar / no Navigator.pop)
                      ElevatedButton(
                        onPressed: () {
                          if (quantityController.text.trim().isEmpty) {
                            Toasts.showToastBar(
                              context: context,
                              text: "Please enter quantity",
                              color: Colors.red,
                            );
                            return;
                          }

                          if (scannedProductId == null) {
                            Toasts.showToastBar(
                              context: context,
                              text: "Please scan or select a product first",
                              color: Colors.red,
                            );
                            return;
                          }

                          final stockProduct = StockProduct(
                            productId: int.parse(scannedProductId!),
                            batchNo: scannerBatchId ?? '',
                            quantity: int.tryParse(quantityController.text) ?? 1,
                          );

                          // ✅ Only call updateStock (no dialog pop / no snackbar)
                          billingProvider.updateStock([stockProduct], context);
                        },
                        child: const Text("Return Product"),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Place Order Api :
  Future<void> placeOrderAndPrintBill(context, {required Order order}) async {
    try {
      final response = await _placeOrderRepo.placeOrder(order: order, context: context);
      log("BIll:${order.customerId}");
      log("BIll:${order.products}");
      if (response.responseCode == 200) {
        log("BIll:$response");
        await pdfService.printBill(context,
            invoiceNo: response.invoiceNo ?? 0); // Prints Bill

        // Clear Billing Fields
        _billingItems = []; // Empty Billing items
        calculateTotalDiscount();
        calculateTotalItems();
        calculatedGrandTotal();


        // Clear Customer Fields
        order.customerName = '';
        order.customerMobile = '';
        order.customerAddress = '';
        paymentReceived.clear();
        upiPayment.clear();
        final customersProvider = Provider.of<CustomersProvider>(context, listen: false);
        customersProvider.clearCustomerData();
        fetchBill();
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const NewPrintingBillingScreen()));
      } else {
        Toasts.showToastBar(context: context, text: "Couldn't print receipts");
        printButtonController.reset();
        printAfterChangeButtonController.reset();
        notifyListeners();
      }
    } catch (e) {
      Toasts.showToastBar(
          context: context, text: 'Something went wrong. Try Again');
      throw Exception("placeOrder Provider Error : $e");
    } finally {
      printButtonController.reset();
      printAfterChangeButtonController.reset();
      notifyListeners();
    }
  }

  TextEditingController loadingCharge = TextEditingController(text: '0');
  TextEditingController freightCharge = TextEditingController(text: '0');
  TextEditingController cuttingCharge = TextEditingController(text: '0');

  final FocusNode loadingChargeFocusNode = FocusNode();
  final FocusNode freightChargeFocusNode = FocusNode();
  final FocusNode cuttingChargeFocusNode = FocusNode();

  bool _isFooterButtons = false;
  bool get isFooterButtons => _isFooterButtons;
  void updateFooterButtons() {
    _isFooterButtons = !_isFooterButtons;
    _isFooterButtons = !_isFooterButtons;
    notifyListeners();
  }

  bool _barcodeMode = false;
  bool get barcodeMode => _barcodeMode;

  void barcodeModeChange() {
    _barcodeMode = !_barcodeMode;
    notifyListeners();
  }

  void findProductByBarcode(BuildContext context, String barcode) {
    try {
      final product = productsList.firstWhere((p) => p.barcode == barcode);

      selectedProduct = product;
      print("selectedProduct ${selectedProduct!.pTitle}");
      barcodeScanner.text = selectedProduct!.pTitle.toString();
      updateTemporaryFields(
        variation: product.isLoose == '1' ? 1.0 : null,
        quantity: product.isLoose == '0' ? 1 : null,
      );

      notifyListeners();
    } catch (e) {
      Toasts.showToastBar(
          context: context,
          text: "Please scan correct barcode..",
          color: Colors.red);
      // Product not found — you can log or show a message if needed
    }
  }

  List<String> billMethods = ["Cash", "Money Transfer", "Cheque","Credit","Split Payment"];
  List<FocusNode> billMethodFocusNodes = List.generate(4, (_) => FocusNode());
  String? selectBillMethod = "Split Payment";
  TextEditingController upiPayment = TextEditingController();
  void changeBillMethod(String method) {
    selectBillMethod = method;
    notifyListeners();
  }
  void updateSplitAmounts() {
    double total = calculatedGrandTotal();

    double upi = double.tryParse(upiPayment.text.trim()) ?? 0.0;

    double cash = total - upi;

    paymentReceived.text = cash < 0 ? "0" : cash.toStringAsFixed(2);

    calculatePaymentBalance();
  }
  final List<String> billTypes = ["Invoice", "Tax Invoice"];
  String _selectedType = "Invoice";

  String get selectedType => _selectedType;

  void selectType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  final List<String> gst = ["Non GST Cash Invoice", "GST Cash Invoice"];

  String _selectedGst = "Non GST Cash Invoice";

  String get selectedGst => _selectedGst;

  void selectGst(String type) {
    if (_selectedGst != type) {
      _selectedGst = type;
      notifyListeners();
    }
  }

  List<String> sizes = ["A3", "A4", "A5", "Roll80"];
  String selectedSize = "A5";

  void selectSize(String size) {
    selectedSize = size;
    notifyListeners();
  }

  String billNo = "";
  List<BillObj> allBill = [];
  List<BillObj> get allBillList => allBill;
  Future<void> fetchBill() async {
    try {
      PreviousBillObj response = await _productsRepo.getBill();
      log("get billNo Response: $response");
      if (response.responseCode == "200") {
        allBill = response.data;
        var i = allBill[0].invoiceNo;
        billNo = i.toString();
      } else {
        billNo = '';
      }
    } catch (e) {
      log("get billNo Error: $e");
    } finally {
      await Future.delayed(
          const Duration(milliseconds: 10)); // let build complete
      notifyListeners(); // Now safe
    }
  }

  /// --------- Payment Box ----------------
  RoundedLoadingButtonController paymentBalanceButtonController =
      RoundedLoadingButtonController();
  RoundedLoadingButtonController printAfterChangeButtonController =
      RoundedLoadingButtonController();

  TextEditingController paymentReceived = TextEditingController();
  TextEditingController paymentBalance = TextEditingController();
  TextEditingController barcodeScanner = TextEditingController();

  String _paymentBalanceAmount = '';

  // Calculate Payment Balance
  // void calculatePaymentBalance() {
  //   try {
  //     if (paymentReceived.text.isEmpty) {
  //       _paymentBalanceAmount = '0';
  //       paymentBalance.text = '0';
  //     } else {
  //       int receivedAmount = int.tryParse(paymentReceived.text.trim()) ?? 0;
  //       int grandTotal = calculatedGrandTotal().toInt();
  //       _paymentBalanceAmount = (receivedAmount - grandTotal).toString();
  //       paymentBalance.text = _paymentBalanceAmount;
  //     }
  //   } catch (e) {
  //     _paymentBalanceAmount = '0';
  //     paymentBalance.text = '0';
  //   }
  // }  //aruu

  void calculatePaymentBalance() {
    try {
      if (paymentReceived.text.isEmpty) {
        _paymentBalanceAmount = '0';
        paymentBalance.text = '0';
      } else {
        int receivedAmount = int.tryParse(paymentReceived.text.trim()) ?? 0;
        int grandTotal = getFinalAmount().toInt();
        _paymentBalanceAmount = (receivedAmount - grandTotal).toString();
        paymentBalance.text = _paymentBalanceAmount;
      }
    } catch (e) {
      _paymentBalanceAmount = '0';
      paymentBalance.text = '0';
    }
  } //print

  final FocusNode keyboardListenerFocusNode = FocusNode();
  final billMethodFocusNode = FocusNode();
  // Show Payment Balance Dialog
  void showPaymentBalanceDialog(
    BuildContext context, {
    required void Function() onPressPrint,
  }) {
    paymentReceived.addListener(() {
      calculatePaymentBalance();
    });

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          titlePadding: EdgeInsets.zero,
          title: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: MyText(
                  text: 'Print Bill',
                  fontSize: TextFormat.responsiveFontSize(context, 23),
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: IconButton(
                  icon: SvgPicture.asset(
                    "assets/images/clear.svg",
                    width: 30,
                    height: 30,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
          // icon: IconButton(
          //     onPressed: () {
          //       Navigator.of(context).pop();
          //     },
          //     icon: const Icon(
          //       Icons.clear,
          //       color: Colors.red,
          //     )
          // ),
          // iconPadding: EdgeInsets.fromLTRB(300, 0, 1, 1),
          content: Container(
            alignment: Alignment.center,
            height: MediaQuery.of(context).size.height * 0.30,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Display Total Amount
                RichText(
                  text: TextSpan(
                    text: 'Total Amount : ',
                    style: GoogleFonts.lato(
                      fontSize: TextFormat.responsiveFontSize(context, 20),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    children: [
                      TextSpan(
                        text:
                            TextFormat.formattedAmount(calculatedGrandTotal()),
                        style: GoogleFonts.lato(
                          fontSize: TextFormat.responsiveFontSize(context, 20),
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                ),

                // Payment Received Input
                MyTextField(
                  height: null,
                  isOptional: true,
                  labelText: "Payment Received",
                  autofocus: true,
                  controller: paymentReceived,
                  inputFormatters: InputFormatters.mobileNumberInput,
                ),

                // Display Balance
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: paymentBalance,
                  builder: (context, value, child) {
                    return RichText(
                      text: TextSpan(
                        text: 'Balance:     ',
                        style: GoogleFonts.lato(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: value.text.contains('-')
                                ? value.text
                                : "₹ ${value.text}",
                            style: GoogleFonts.lato(
                              color: value.text.contains('-')
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const MyText(
                  text: 'Select Payment Method',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                KeyboardListener(
                  focusNode: keyboardListenerFocusNode,
                  onKeyEvent: (KeyEvent event) {
                    final currentIndex =
                        billMethods.indexOf(selectBillMethod ?? "");
                    if (event is KeyDownEvent) {
                      if (event.logicalKey == LogicalKeyboardKey.enter ||
                          event.logicalKey == LogicalKeyboardKey.arrowRight) {
                        int next = (currentIndex + 1) % billMethods.length;
                        changeBillMethod(billMethods[next]);
                        billMethodFocusNodes[next].requestFocus();
                      } else if (event.logicalKey ==
                          LogicalKeyboardKey.arrowLeft) {
                        int prev = (currentIndex - 1 + billMethods.length) %
                            billMethods.length;
                        changeBillMethod(billMethods[prev]);
                        billMethodFocusNodes[prev].requestFocus();
                      }
                    }
                  },
                  child: Row(
                    children: List.generate(billMethods.length, (index) {
                      final method = billMethods[index];
                      return Row(
                        children: [
                          Radio<String>(
                            value: method,
                            focusNode: billMethodFocusNode,
                            groupValue: selectBillMethod,
                            activeColor: AppColors.primary,
                            onChanged: (value) {
                              changeBillMethod(value!);
                              billMethodFocusNodes[index].requestFocus();
                            },
                          ),
                          MyText(text: method, fontSize: 14),
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          actions: [
            // ElevatedButton(
            //   onPressed: () {
            //     Navigator.pop(context);
            //   },
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: AppColors.white,
            //     side: BorderSide(
            //         color: AppColors.primary),
            //     shape: RoundedRectangleBorder(
            //       borderRadius:
            //       BorderRadius.circular(5),
            //     ),
            //   ),
            //   child: const Text(
            //     "Cancel",
            //     style: TextStyle(
            //       color: AppColors.primary,
            //       fontSize: 14,
            //       fontWeight: FontWeight.bold,
            //     ),
            //   ),
            // ),
            Buttons.loginButton(
              context: context,
              loadingButtonController: printAfterChangeButtonController,
              toolTip: 'Print Bill',
              height: 45,
              onPressed: onPressPrint,
              text: 'Print',
            ),
          ],
        );
      },
    );
  }

  bool _isRefresh = true;
  bool get isRefresh => _isRefresh;
  List<OrderData> _lastOrder = [];
  List<OrderData> _allOrders = [];
  List<OrderData> _searchAllOrders = [];
  List<OrderData> get allOrders => _allOrders;
  List<OrderData> get searchAllOrders => _searchAllOrders;
  List<OrderData> get lastOrder => _lastOrder;
  final TextEditingController searchName = TextEditingController();
  final TextEditingController searchAmount = TextEditingController();
  final TextEditingController searchProd = TextEditingController();
  Future<void> getAllOrderDetails(String stDate, String enDate) async {
    try {
      _isRefresh = false;
      _allOrders = [];
      _searchAllOrders = [];
      notifyListeners();

      final response =
          await _placeOrderRepo.getOrderDetails(stDate: stDate, enDate: enDate);

      if (response.responseCode == '200') {
        print("getAllOrderDetails Response: ${response.ordersList}");
        _allOrders = response.ordersList ?? [];
        _searchAllOrders = response.ordersList ?? [];
        _isRefresh = true;
      } else {
        _isRefresh = true;
        _allOrders = [];
        _searchAllOrders = [];
      }
    } catch (e) {
      _isRefresh = true;
      _allOrders = [];
      _searchAllOrders = [];
      throw Exception(e);
    } finally {
      _isRefresh = true;
      notifyListeners();
    }
  }

  Future<void> getLastOrderDetails(context) async {
    try {
      _lastOrder = [];
      notifyListeners();

      final response = await _placeOrderRepo.getLastOrderDetails();

      if (response.responseCode == '200') {
        _lastOrder = response.ordersList ?? [];

        log("_lastOrder: ${_lastOrder.toString()}");

        if (_lastOrder.isNotEmpty) {
          // PRINT ONLY THE LAST BILL
          await pdfService.printCustomBill(context, data: _lastOrder.last);
        } else {
          log("No orders to print!");
        }
      } else {
        _lastOrder = [];
        log("API returned error status");
      }
    } catch (e) {
      _lastOrder = [];
      log("Error in getLastOrderDetails: $e");
    } finally {
      _isRefresh = true;
      notifyListeners();
    }
  }


  String _nameQuery = '';
  String _totalQuery = '';
  String _productQuery = '';
  void setSearchQuery({String? name, String? total, String? product}) {
    if (name != null) _nameQuery = name.toLowerCase();
    if (total != null) _totalQuery = total.toLowerCase();
    if (product != null) _productQuery = product.toLowerCase();

    _filterOrders();
  }

  void _filterOrders() {
    _allOrders = _searchAllOrders.where((order) {
      final nameMatch = order.name?.toLowerCase().contains(_nameQuery) ?? false;

      bool totalMatch = true;
      if (_totalQuery.isNotEmpty) {
        String enteredClean = _totalQuery.replaceAll(',', '').trim();
        String rawAmount = order.oTotal?.replaceAll(',', '').trim() ?? '';
        final actualAmount = double.tryParse(rawAmount);

        if (actualAmount == null) {
          totalMatch = false;
        } else if (enteredClean.contains('-')) {
          // 🔹 Range match (200-700)
          final parts = enteredClean.split('-');
          if (parts.length == 2) {
            final min = double.tryParse(parts[0].trim());
            final max = double.tryParse(parts[1].trim());
            if (min != null && max != null) {
              totalMatch = actualAmount >= min && actualAmount <= max;
            } else {
              totalMatch = false;
            }
          }
        } else if (enteredClean.startsWith('>')) {
          // 🔹 Greater than
          final min = double.tryParse(enteredClean.substring(1).trim());
          if (min != null) {
            totalMatch = actualAmount > min;
          } else {
            totalMatch = false;
          }
        } else if (enteredClean.startsWith('<')) {
          // 🔹 Less than
          final max = double.tryParse(enteredClean.substring(1).trim());
          if (max != null) {
            totalMatch = actualAmount < max;
          } else {
            totalMatch = false;
          }
        } else {
          // 🔹 Single value → default range (value - 300 to value + 200)
          final value = double.tryParse(enteredClean);
          if (value != null) {
            double min = value - 300;
            double max = value + 200;
            totalMatch = actualAmount >= min && actualAmount <= max;
          } else {
            totalMatch = false;
          }
        }
      }

      final productMatch =
          order.productTitles?.toLowerCase().contains(_productQuery) ?? false;

      return (_nameQuery.isEmpty || nameMatch) &&
          (_totalQuery.isEmpty || totalMatch) &&
          (_productQuery.isEmpty || productMatch);
    }).toList();

    notifyListeners();
  }

  // void _filterOrders() {
  //   _allOrders = _searchAllOrders.where((order) {
  //     final nameMatch = order.name?.toLowerCase().contains(_nameQuery) ?? false;
  //
  //     bool totalMatch = true;
  //     if (_totalQuery.isNotEmpty) {
  //       final enteredAmount = int.tryParse(_totalQuery);
  //       String rawAmount = order.oTotal?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
  //       final actualAmount = int.tryParse(rawAmount);
  //
  //       if (enteredAmount != null && actualAmount != null) {
  //         totalMatch = actualAmount >= enteredAmount;
  //       } else {
  //         totalMatch = false;
  //       }
  //     }
  //
  //     final productMatch =
  //         order.productTitles?.toLowerCase().contains(_productQuery) ?? false;
  //
  //     return (_nameQuery.isEmpty || nameMatch) &&
  //         (_totalQuery.isEmpty || totalMatch) &&
  //         (_productQuery.isEmpty || productMatch);
  //   }).toList();
  //
  //   notifyListeners();
  // }

  // void _filterOrders() {
  //   _allOrders = _searchAllOrders.where((order) {
  //     final nameMatch = order.name?.toLowerCase().contains(_nameQuery) ?? false;
  //
  //     bool totalMatch = true;
  //     if (_totalQuery.isNotEmpty) {
  //       final enteredAmount = int.tryParse(_totalQuery);
  //       final actualAmount = int.tryParse(order.oTotal ?? '');
  //       if (enteredAmount != null && actualAmount != null) {
  //         totalMatch = (actualAmount >= enteredAmount - 100 &&
  //             actualAmount <= enteredAmount + 100);
  //       } else {
  //         totalMatch = false;
  //       }
  //     }
  //
  //     final productMatch =
  //         order.productTitles?.toLowerCase().contains(_productQuery) ?? false;
  //
  //     return (_nameQuery.isEmpty || nameMatch) &&
  //         (_totalQuery.isEmpty || totalMatch) &&
  //         (_productQuery.isEmpty || productMatch);
  //   }).toList();
  //
  //   notifyListeners();
  // }

  void searchOrders(String value) {
    final suggestions = _searchAllOrders.where((user) {
      final name = user.name?.toLowerCase() ?? '';
      final oTotal = user.oTotal?.toLowerCase() ?? '';
      final productTitles = user.productTitles?.toLowerCase() ?? '';

      // Format the oDate to dd-MM-yyyy
      String formattedDate = '';
      if (user.oDate != null && user.oDate!.isNotEmpty) {
        try {
          DateTime parsedDate = DateTime.parse(user.oDate!);
          formattedDate =
              DateFormat('dd-MM-yyyy').format(parsedDate).toLowerCase();
        } catch (e) {
          // If parse fails, fallback to raw string
          formattedDate = user.oDate!.toLowerCase();
        }
      }

      final input = value.toLowerCase();

      return name.contains(input) ||
          formattedDate.contains(input) ||
          oTotal.contains(input) ||
          productTitles.contains(input);
    }).toList();

    _allOrders = suggestions;
    notifyListeners();
  }

  String formatDate(String dateString) {
    DateTime date = DateTime.parse(dateString);
    String formatted = DateFormat('dd-MM-yyyy').format(date);
    return formatted;
  }

  // 👇 இங்கே function add பண்ணுங்க
  Map<String, dynamic> buildOrderPayload(BillingItem item) {
    double qtyToSend;
    double outPriceToSend;

    if (item.variationUnit == "UMOKg") {
      qtyToSend = item.quantity / 1000;
      outPriceToSend = (double.tryParse(item.outPrice.toString()) ?? 0) * 1000;
    } else {
      qtyToSend = item.quantity.toDouble();
      outPriceToSend = double.tryParse(item.outPrice.toString()) ?? 0;
    }

    return {
      "id": item.id,
      "title": item.productTitle,
      "quantity": qtyToSend.toStringAsFixed(2),
      "out_price": outPriceToSend.toStringAsFixed(2),
      "unit": item.variationUnit,
    };
  }

  void updateExistingBillingItem(BillingItem updatedItem) {
    final index = _billingItems.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      _billingItems[index] = updatedItem;
      notifyListeners();
    }
  }

  Future<void> updateBillStatus(BuildContext context, String invoiceNo,{required OrderData data}) async {
    _isLoading = true;
    notifyListeners();

    final response = await _placeOrderRepo.updateBillStatus(invoiceNo);

    _isLoading = false;
    notifyListeners();

    if (response['status'] == true) {
      final BillPdf pdfService = BillPdf();
      await pdfService.printCustomBill(context, data: data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Update successful')),
      );
      DateTime today = DateTime.now();
      DateTime tomorrow = today.add(const Duration(days: 1));
      String todayStr = DateFormat('yyyy-MM-dd').format(today);
      String tomorrowStr = DateFormat('yyyy-MM-dd').format(tomorrow);
      getAllOrderDetails(todayStr,tomorrowStr);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Update failed')),
      );
    }
  }

  String message = '';
  Map<int, int> updatedQuantities = {}; // productId -> updated qty

  Future<void> updateStock(List<StockProduct> products,BuildContext context) async {
    try {
      // isLoading = true;
      notifyListeners();

      final result = await _placeOrderRepo.updateStock(products: products);
      print("response2: ${result['responseCode'] == 200}");
      if (result['result'] == "Success") {
        Navigator.pop(context);
        snackBar(context: context, msg: "Return Quantity added successfully", color: Colors.green);
        if (result['updated_qty'] != null) {
          updatedQuantities = Map<int, int>.from(result['updated_qty']);
        }
      } else {
        message = result['responseMsg'] ?? 'Failed to update stock';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      message = e.toString();
    } finally {
      //  isLoading = false;
      notifyListeners();
    }
  }
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> snackBar(
      {required BuildContext context,
        required String msg,
        required Color color}) {
    var snack = SnackBar(
        width: 500,
        content: Center(child: Text(msg)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        backgroundColor: color,
        //margin: const EdgeInsets.all(50),
        elevation: 30,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20))));
    return ScaffoldMessenger.of(context).showSnackBar(
      snack,
    );
  }
  // Setter
  set billingItems(List<BillingItem> items) {
    _billingItems = items;
    notifyListeners();
  }

  // Optional: helper method


  // Future<void> saveHoldBillDetails({required Order order}) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final orderData = jsonEncode(order.toJson());
  //   await prefs.setString('holdBill', orderData);
  //   print("Hold Bill saved successfully");
  // }
  // Future<void> loadHoldBillDetails() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final data = prefs.getString('holdBill');
  //
  //   if (data != null && data.isNotEmpty) {
  //     final order = Order.fromJson(jsonDecode(data));
  //     // ✅ Restore data into your provider’s fields
  //     selectBillMethod = order.paymentMethod;
  //     paymentReceived.text = order.receivedAmt;
  //     billingItems = order.products;
  //     // ...assign other fields like customer details, etc.
  //     notifyListeners();
  //   }
  // }

  List<List<BillingItem>> heldBills = [];


  List<Order> heldOrders = [];

  // ✅ Save (Hold) current order
  Future<void> saveHoldBillDetails({required Order order,required BuildContext context}) async {
    final prefs = await SharedPreferences.getInstance();
    final existingData = prefs.getStringList('heldOrders') ?? [];

    final newOrderJson = jsonEncode(order.toJson());

    existingData.add(newOrderJson);
    await prefs.setStringList('heldOrders', existingData);
    print("data 1$existingData");
    heldOrders.add(order);
    print("heldorder${heldOrders}");
    for (final c in quantityControllers) {
      c?.dispose(); // nullable irundhaal safe
    }
    quantityControllers.clear();

    billingItems.clear();

    // quantityControllers.clear();
    dropdownFocusNode.requestFocus();
    final customersProvider =
    Provider.of<CustomersProvider>(context, listen: false);
    customersProvider.clearCustomerData();
    notifyListeners();
  }




  Future<void> holdBill(Order order) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> holdBills =
        prefs.getStringList('HOLD_BILLS') ?? [];
    holdBills.add(jsonEncode(order.toJson()));
    await prefs.setStringList('HOLD_BILLS', holdBills);
  }

  Future<List<Order>> getHoldBills() async {
    final prefs = await SharedPreferences.getInstance();

    final list = prefs.getStringList('HOLD_BILLS') ?? [];

    return list
        .map((e) => Order.fromJson(jsonDecode(e)))
        .toList();
  }

  Future<void> releaseBill(Order order) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> holdBills =
        prefs.getStringList('HOLD_BILLS') ?? [];

    holdBills.removeWhere((e) {
      final o = Order.fromJson(jsonDecode(e));
      return o.id == order.id;
    });

    await prefs.setStringList('HOLD_BILLS', holdBills);
  }

  void loadFromHold(Order order) {
    currentOrder = order;
    billingItems = order.products;

    // totals restore
    // grandTotal = double.parse(order.orderGrandTotal);

    notifyListeners();
  }
  // void clearBilling() {
  //   billingItems.clear();
  //   currentOrder = null;
  //   notifyListeners();
  // }
  void clearBilling() {
    // Dispose each item's controllers & focus nodes
    for (final item in billingItems) {
      item.dispose();
    }
    billingItems.clear();       // remove all items
    currentOrder = null;        // optional, as you had it
    notifyListeners();          // update UI
  }
  // bill products store panra variables (example)
  String productTitles = "";
  String productUnit = "";
  String productQuantity = "";
  String productMrp = "";

  // 🔥 STEP 1.1 → CLEAR METHOD
  void clearCurrentBillProducts() {
    productTitles = "";
    productUnit = "";
    productQuantity = "";
    productMrp = "";
    notifyListeners();
  }

  // Future<void> saveHoldBillDetails({required Order order}) async {
  //   final prefs = await SharedPreferences.getInstance();
  //
  //   // Load existing held orders
  //   final existingData = prefs.getStringList('heldOrders') ?? [];
  //
  //   // Add new order JSON
  //   final newOrderJson = jsonEncode(order.toJson());
  //   existingData.add(newOrderJson);
  //
  //   // Save back to prefs
  //   await prefs.setStringList('heldOrders', existingData);
  //
  //   // Update local list
  //   heldOrders.add(order);
  //   billingItems.clear(); // clear current bill after holding
  //   notifyListeners();
  // }




  // ✅ Load held bills from SharedPreferences (called on app start)
  Future<void> loadHeldBillsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = prefs.getStringList('heldOrders') ?? [];
    heldOrders = storedList.map((billString) => Order.fromJson(jsonDecode(billString))).toList();
    notifyListeners();
  }

  // ✅ Release a held bill (move back to main screen)
  // Future<void> releaseBill(int index) async {
  //   if (index >= 0 && index < heldOrders.length) {
  //     final order = heldOrders[index];
  //
  //     // Restore products from that order
  //     billingItems = List.from(order.products);
  //
  //     // Remove from held list
  //     heldOrders.removeAt(index);
  //
  //     // Update prefs
  //     await _updateHeldBillsPrefs();
  //     notifyListeners();
  //   }
  // }

  // ✅ Delete a held bill (if user cancels it)
  Future<void> deleteHeldBill(int index) async {
    if (index >= 0 && index < heldOrders.length) {
      heldOrders.removeAt(index);
      await _updateHeldBillsPrefs();
      notifyListeners();
    }
  }

  // ✅ Save current heldOrders list back to SharedPreferences
  Future<void> _updateHeldBillsPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList =
    heldOrders.map((order) => jsonEncode(order.toJson())).toList();
    await prefs.setStringList('heldOrders', encodedList);
  }

  // ✅ Clear all held bills
  Future<void> clearAllHeldBills() async {
    heldOrders.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('heldOrders');
    notifyListeners();
  }

  // ✅ Check if any held bills exist
  bool hasHeldBills() => heldOrders.isNotEmpty;

// Remove held bill safely
  Future<void> removeHeldBill(int index) async {
    if (index < 0 || index >= heldOrders.length) return; // prevent index error
    heldOrders.removeAt(index);

    final prefs = await SharedPreferences.getInstance();
    final updatedList = heldOrders.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('heldOrders', updatedList);

    notifyListeners(); // refresh UI
  }

// Release bill (restore to billing screen)

  // Future<void> releaseHeldBill(int index,BuildContext context) async {
  //   if (index < 0 || index >= heldOrders.length) return;
  //
  //   final order = heldOrders[index];
  //
  //   // restore products + customer info in main billing
  //   billingItems = List.from(order.products);
  //   paymentReceived.text = order.receivedAmt;
  //   selectBillMethod = order.paymentMethod;
  //   final customersProvider = Provider.of<CustomersProvider>(context, listen: false);
  //   customersProvider.setCustomerDetails(
  //     customerId: order.customerId.toString(),
  //     customerName: order.customerName.toString(),
  //     customerMobile: order.customerMobile.toString(),
  //     customerAddress: order.customerAddress.toString(),
  //     deliveryAddress: order.customerAddress.toString(),
  //   );
  //   // remove from heldOrders
  //   heldOrders.removeAt(index);
  //
  //   final prefs = await SharedPreferences.getInstance();
  //   final updatedList = heldOrders.map((e) => jsonEncode(e.toJson())).toList();
  //   await prefs.setStringList('heldOrders', updatedList);
  //
  //   notifyListeners(); // rebuild UI safely
  // }



  // Future<void> releaseHeldBill(int index,BuildContext context) async {
  //   if (index < 0 || index >= heldOrders.length) return;
  //
  //   final order = heldOrders[index];
  //
  //   // 🔥 CLEAR CURRENT BILL
  //   billingItems.clear();
  //
  //   // 🔥 DEEP COPY + CONTROLLER SYNC
  //   for (final p in order.products) {
  //     final item = p.copyWith();
  //
  //     item.sizeController.text = p.size; // 🔥 NOW WORKS
  //     item.rateController.text = p.rate.toString();
  //     item.pouchController.text = p.pouchQuantity.toString();
  //     item.laminationController.text = p.lamination.toString();
  //     billingItems.add(item);
  //   }
  //   // 🔥 PAYMENT DETAILS
  //   paymentReceived.text = order.receivedAmt;
  //   selectBillMethod = order.paymentMethod;
  //   final customersProvider = Provider.of<CustomersProvider>(context, listen: false);
  //   customersProvider.setCustomerDetails(
  //     customerId: order.customerId.toString(),
  //     customerName: order.customerName.toString(),
  //     customerMobile: order.customerMobile.toString(),
  //     customerAddress: order.customerAddress.toString(),
  //     deliveryAddress: order.customerAddress.toString(),
  //   );
  //
  //   // 🔥 REMOVE FROM HOLD LIST
  //   heldOrders.removeAt(index);
  //   // 🔥 SAVE UPDATED HOLD LIST
  //   final prefs = await SharedPreferences.getInstance();
  //   final updatedList =
  //   heldOrders.map((e) => jsonEncode(e.toJson())).toList();
  //   await prefs.setStringList('heldOrders', updatedList);
  //   // 🔥 UI FOCUS
  //   dropdownFocusNode.requestFocus();
  //   notifyListeners();
  // }

  Future<void> releaseHeldBill(int index, BuildContext context) async {
    if (index < 0 || index >= heldOrders.length) return;

    final order = heldOrders[index];

    // clear controllers
    for (final c in quantityControllers) {
      c?.dispose();
    }
    quantityControllers.clear();
    billingItems.clear();

    // rebuild items + controllers
    for (final p in order.products) {
      final item = p.copyWith();

      item.sizeController.text = p.size; // 🔥 NOW WORKS
      item.rateController.text = p.rate.toString();
      item.pouchController.text = p.pouchQuantity.toString();
      item.laminationController.text = p.lamination.toString();
      billingItems.add(item);



      quantityControllers.add(
        TextEditingController(text: item.quantity.toString()),
      );
    }

    paymentReceived.text = order.receivedAmt;
    selectBillMethod = order.paymentMethod;

    final customersProvider =
    Provider.of<CustomersProvider>(context, listen: false);

    customersProvider.setCustomerDetails(
      customerId: order.customerId.toString(),
      customerName: order.customerName.toString(),
      customerMobile: order.customerMobile.toString(),
      customerAddress: order.customerAddress.toString(),
      deliveryAddress: order.customerAddress.toString(),
    );

    heldOrders.removeAt(index);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'heldOrders',
      heldOrders.map((e) => jsonEncode(e.toJson())).toList(),
    );

    dropdownFocusNode.requestFocus();

    // 🔥 THIS IS THE KEY FIX
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }





  // void restoreBill(Order  order) {
  //   billingItems = List<BillingItem>.from(order.products);
  //   selectBillMethod = order.paymentMethod;
  //   paymentReceived.text = order.receivedAmt;
  //
  //   notifyListeners(); // 🔥 THIS updates homepage UI
  // }
  // Future<void> releaseHeldBill(int index, BuildContext context) async {
  //   if (index < 0 || index >= heldOrders.length) return;
  //
  //   final order = heldOrders[index];
  //
  //   // 🔹 Get providers
  //   final billingProvider =
  //   Provider.of<BillingProvider>(context, listen: false);
  //
  //   final customersProvider =
  //   Provider.of<CustomersProvider>(context, listen: false);
  //
  //   // 🔹 Restore billing data
  //   billingProvider.restoreBill(order);
  //
  //   // 🔹 Restore customer details
  //   customersProvider.setCustomerDetails(
  //     customerId: order.customerId.toString(),
  //     customerName: order.customerName.toString(),
  //     customerMobile: order.customerMobile.toString(),
  //     customerAddress: order.customerAddress.toString(),
  //     deliveryAddress: order.customerAddress.toString(),
  //   );
  //
  //   // 🔹 Remove from held list
  //   heldOrders.removeAt(index);
  //
  //   // 🔹 Save updated held orders
  //   final prefs = await SharedPreferences.getInstance();
  //   final updatedList =
  //   heldOrders.map((e) => jsonEncode(e.toJson())).toList();
  //   await prefs.setStringList('heldOrders', updatedList);
  //
  //   notifyListeners(); // rebuild held orders list UI
  // }

  Future<void> loadOrderByCustomerName(String selectedCustomer) async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = prefs.getStringList('heldOrders') ?? [];
    heldOrders = storedList.map((billString) => Order.fromJson(jsonDecode(billString))).toList();
    int index = heldOrders.indexWhere((order) =>
    order.customerName == selectedCustomer.trim());
    if (index != -1) {
      final order = heldOrders[index];
      // Restore billing items
      print("Products ${order.products}");
      _billingItems = List.from(order.products);
      print(_billingItems.length);
      notifyListeners();
      print("Restored ${order.products.length} products for customer: ${order.customerName}");
      paymentReceived.text = order.receivedAmt;
      selectBillMethod = order.paymentMethod;
      heldOrders.removeAt(index);
      final prefs = await SharedPreferences.getInstance();
      final updatedList = heldOrders.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList('heldOrders', updatedList);
      notifyListeners();
    } else {
      print("No matching customer order found");
    }
  }


  int? creditDays;

  // existing focus nodes & methods already in your code
  //List<FocusNode> billMethodFocusNodes = [];

  void changeCreditDays(int days) {
    creditDays = days;
    notifyListeners();
  }

  int selectedIndex = 0;

  void moveSelectionUp() {
    if (selectedIndex > 0) {
      selectedIndex--;
      notifyListeners();
    }
  }

  void moveSelectionDown() {
    if (selectedIndex < items.length - 1) {
      selectedIndex++;
      notifyListeners();
    }
  }




}
