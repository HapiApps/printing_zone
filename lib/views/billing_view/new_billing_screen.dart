import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:aruu_billing/data/local_data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aruu_billing/models/products_response.dart';
import 'package:aruu_billing/res/colors.dart';
import 'package:aruu_billing/res/components/buttons.dart';
import 'package:aruu_billing/res/components/k_loadings.dart';
import 'package:aruu_billing/res/components/k_text.dart';
import 'package:aruu_billing/res/components/screen_widgtes.dart';
import 'package:aruu_billing/utils/input_formatters.dart';
import 'package:aruu_billing/utils/sized_box.dart';
import 'package:aruu_billing/utils/text_formats.dart';
import 'package:aruu_billing/utils/toast_messages.dart';
import 'package:aruu_billing/view_models/billing_provider.dart';
import 'package:aruu_billing/view_models/credentials_provider.dart';
import 'package:aruu_billing/view_models/customer_provider.dart';
import 'package:provider/provider.dart';
import '../../data/project_data.dart';
import '../../models/billing_product.dart';
import '../../models/customers_response.dart';
import '../../models/place_order.dart';
import '../../models/return_qty.dart';
import '../../res/components/customer_widgets.dart';
import '../../res/components/k_dropdown_menu.dart';
import '../../res/components/k_text_field.dart';
import '../../res/components/keyboard_search.dart';
import '../../res/components/privacy_dialog.dart';
import '../../res/widgets/hint.dart';
import '../create_customer_screen.dart';
import '../orders/hold_order_details.dart';
import '../orders/order_detail_page.dart';

class NextPageIntent extends Intent {
  const NextPageIntent();
}

class ActivateIntent extends Intent {
  const ActivateIntent();
}
class ResetIntent extends Intent {
  const ResetIntent();
}


class LastBillIntent extends Intent {
  const LastBillIntent();
}

class AltOnlyIntent extends Intent {
  const AltOnlyIntent();
}
class F1Intent extends Intent {
  const F1Intent();
}
class F2Intent extends Intent {
  const F2Intent();
}


class F6Intent extends Intent {
  const F6Intent();
}
class AddCustomerIntent extends Intent {
  const AddCustomerIntent();
}

class RefreshIntent extends Intent {
  const RefreshIntent();
}

class HelpIntent extends Intent {
  const HelpIntent();
}
class HoldIntent extends Intent {
  const HoldIntent();
}
class ReturnIntent extends Intent {
  const ReturnIntent();
}

class LogoutIntent extends Intent {
  const LogoutIntent();
}


class NewBillingScreen extends StatefulWidget {
  const NewBillingScreen({super.key});

  @override
  State<NewBillingScreen> createState() => _NewBillingScreenState();
}

class _NewBillingScreenState extends State<NewBillingScreen> {

  final FocusNode fieldFocusNode = FocusNode();
  final TextEditingController dropdownController = TextEditingController();
  final TextEditingController quantityVariationController =
      TextEditingController();
  bool _isPaymentDialogOpen = false;
  BuildContext? _dialogContext;

  // For Scrolling Billing Table :
  ScrollController scrollController = ScrollController();

  void scrollDown() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent + kBottomNavigationBarHeight,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      log("ScrollController is not attached to any scroll view.");
    }
  }

  FocusNode _focusNode = FocusNode();
  FocusNode _focusNodeSearch = FocusNode();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _focusNode.requestFocus();
    _focusNodeSearch.requestFocus();
    log("${localData.userId}user");
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await Provider.of<UserDataProvider>(context, listen: false)
          .initializeUserData(); // Fetch all Products & Stocks
      Provider.of<BillingProvider>(context, listen: false)
          .getProducts(); // Fetch all Products & Stocks
      Provider.of<CustomersProvider>(context, listen: false)
          .getAllCustomers(context); // Fetch all Products & Stocks
      Provider.of<CustomersProvider>(context, listen: false)
          .resetCustomerDetails(); // Reset Customer details
      Provider.of<BillingProvider>(context, listen: false).fetchBill();
      Provider.of<BillingProvider>(context, listen: false).setBillingItems([]);
      final userProvider =
          Provider.of<UserDataProvider>(context, listen: false);
      userProvider.currentVersion(context);

     //  userProvider.checkPrivacy(
     //      mobileNo: localData.userMobile,
     //      password: localData.password,
     //      context: context);
      // showDialog(
      //   context: context,
      //   barrierDismissible: false,
      //   builder: (ctx) => const PrivacyPolicyDialog(),
      // ); // Set Billing Items with Empty Table
    }
    );
  }

  @override
  void dispose() {
    _focusNodeSearch.dispose();
     // dropdownFocusNode.dispose();
    fieldFocusNode.dispose();
    dropdownController.dispose();
    quantityVariationController.dispose();
    scrollController.dispose();
    super.dispose();
  }
  void showReturnQuantityDialog() {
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
        // final dropdownFocusNode = FocusNode();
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
                        focusNode: billingProvider.dropdownFocusNode,
                        items: billingProvider.productsList,
                        hintText: "Search Product...",
                        labelText: "Product",
                        borderRadius: 5,
                        borderColor:
                        Colors.grey.shade300,
                        textEditingController: dropdownController,
                        labelBuilder: (product) => product.isLoose == '0'
                            ? '${product.pTitle} ${product.pVariation}${product.unit}'
                            : '${product.pTitle} (${product.pVariation})',
                        itemBuilder: (product) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                product.isLoose == '0'
                                    ? '${product.pTitle} ${product.pVariation}${product.unit}'
                                    : '${product.pTitle} (${product.pVariation})',
                                style: const TextStyle(fontSize: 14),
                              ),
                              Text(
                                product.isLoose == '1'
                                    ? "₹${(double.parse(product.mrp.toString()) / (double.parse(product.stockQty.toString()) / 1000)).toStringAsFixed(1)}/kg"
                                    : "₹${double.parse(product.mrp.toString()).toStringAsFixed(1)}",
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 14,
                                ),
                              ),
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
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return Consumer3<UserDataProvider, CustomersProvider, BillingProvider>(
        builder:
            (context, userDataProvider, customerProvider, billingProvider, _) {
      return Shortcuts(
          shortcuts: <LogicalKeySet, Intent>{
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyP): const ActivateIntent(),//alt +P  (Current Bill)
            LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyP): const ActivateIntent(), //stop
            LogicalKeySet(LogicalKeyboardKey.shift, LogicalKeyboardKey.tab,): const ResetIntent(), // shift+tab clear bill
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyS): const NextPageIntent(), //alt + S  (search bill)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyR): const LastBillIntent(),  //alt+ R (Last bill)
            LogicalKeySet(LogicalKeyboardKey.f1): const F1Intent(),//F1 (Current Bill)
            LogicalKeySet(LogicalKeyboardKey.f2): const F2Intent(),//F2 (Hold Bill)
            LogicalKeySet(LogicalKeyboardKey.f6): const F6Intent(),//F6  (Last bill)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyC): const AddCustomerIntent(),// Alt + C  (Add Customer)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyL): const RefreshIntent(),// Alt + L  (Refresh Page)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyK): const HelpIntent(),// Alt + K (Shortcut key List)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyR): const ReturnIntent(),// Alt + R (Return Quantity)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyH): const HoldIntent(),// Alt + H  (Search Hold bills)
            LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyO): const LogoutIntent(), // Alt + O (Log out Screen)
            LogicalKeySet(LogicalKeyboardKey.alt): const AltOnlyIntent(),

          },
          child: Actions(
            actions: {

              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (intent) {
                  if(billingProvider.billingItems.isNotEmpty){

                    showPaymentBalanceDialog(
                      context,
                      onPressPrint: (){
                        final paymentMap = {
                          'UPI': '1',
                          'Money Transfer': '2',
                          'Cheque': '2',
                          'Cash': '2',
                          'Credit': '3',
                        };
                        final selectedMethod = billingProvider.selectBillMethod.toString();
                        final paymentId = paymentMap[selectedMethod] ?? '0';
                        print("Payment Method: $selectedMethod, Payment ID: $paymentId");
                        final billStatus = billingProvider.selectBillMethod.toString() == 'Credit' ? 0 : 1;// default 0 if not found
                        if(customerProvider.selectedCustomerId.isEmpty){
                          customerProvider.setCustomerDetails(
                              customerId: ProjectData.cashId, customerName: customerProvider.selectedCustomerName,
                              customerMobile: customerProvider.selectedCustomerMobile,
                              customerAddress: customerProvider.customerAddressController.text, deliveryAddress: '');
                        }
                        billingProvider.placeOrderAndPrintBill(
                          context,
                          order: Order(
                              customerMobile: customerProvider.selectedCustomerMobile,
                              customerId: customerProvider.selectedCustomerId,
                              customerName: customerProvider.selectedCustomerName,
                              customerAddress: customerProvider.customerAddressController.text,
                              cashier: billingProvider.cashierNameController.text.trim(),
                              paymentMethod: billingProvider.selectBillMethod.toString(),
                              splitAmount: billingProvider.upiPayment.text,
                              //paymentId: billingProvider.selectBillMethod.toString()=="Cash"?'2':'1',
                              paymentId: paymentId,
                              creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                  ? (billingProvider.creditDays ?? 0)
                                  : 0,

                              products: billingProvider.billingItems,
                              orderGrandTotal: billingProvider.calculatedGrandTotal().toString(),
                              orderSubTotal: billingProvider.calculatedGrandTotal().toString(),
                              receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                              payBackAmt:(((billingProvider.paymentReceived.text.isEmpty? 0.0:double.parse(billingProvider.paymentReceived.text))
                                  -billingProvider.calculatedGrandTotal()).abs().toStringAsFixed(2)),
                              savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
                              billStatus: billStatus,salesmanId: localData.userId.toString(),
                            gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                              pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                              laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                          ),
                        );
                      },
                      onPressPrintHold: () async {
                        final paymentMap = {
                          'UPI': '1',
                          'Money Transfer': '2',
                          'Cheque': '2',
                          'Cash': '2',
                          'Credit': '3',
                        };
                        final selectedMethod = billingProvider.selectBillMethod.toString();
                        final paymentId = paymentMap[selectedMethod] ?? '0';

                        if (customerProvider.selectedCustomerId.isEmpty) {
                          customerProvider.setCustomerDetails(
                            customerId: ProjectData.cashId,
                            customerName: "",
                            customerMobile: "",
                            customerAddress: "", deliveryAddress: '',
                          );
                        }

                        final now = DateTime.now();
                        final billNo = 'BILL${now.millisecondsSinceEpoch % 10000}';
                        final formattedDate = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';

                        await billingProvider.saveHoldBillDetails(
                          order: Order(
                            id: billNo,                  // ✅ Bill No
                            createdTs: formattedDate,    // ✅ Date
                            customerMobile: customerProvider.selectedCustomerMobile,
                            customerId: customerProvider.selectedCustomerId,
                              splitAmount: billingProvider.upiPayment.text,
                            customerName: customerProvider.selectedCustomerName,
                            customerAddress: customerProvider.customerAddressController.text,
                            cashier: billingProvider.cashierNameController.text.trim(),
                            paymentMethod: billingProvider.selectBillMethod.toString(),
                            paymentId: paymentId,
                            creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                ? (billingProvider.creditDays ?? 0)
                                : 0,
                            products: billingProvider.billingItems,
                            orderGrandTotal: billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                            orderSubTotal: billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                            receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                ? "0.0"
                                : double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                            payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                ? 0.0
                                : double.parse(billingProvider.paymentReceived.text)) -
                                billingProvider.calculatedGrandTotal())
                                .abs())
                                .toStringAsFixed(2),
                            savings: '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                            billStatus: 0,
                            salesmanId: localData.userId.toString(),
                            gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                              pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                              laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                          ),
                            context: context
                        );


                        // ✅ Show confirmation SnackBar / Toast
                        Toasts.showToastBar(
                          context: context,
                          text: 'Bill saved to Hold successfully',
                          color: Colors.green,
                        );

                        // ✅ Reset loading button
                        billingProvider.printAfterChangeButtonControllerHold.reset();

                        // ✅ Go back to main billing screen
                        Navigator.pop(context, true);
                      },
                    );
                  }
                  else{
                    billingProvider.printButtonController.reset();
                    Toasts.showToastBar(context: context, text: 'Bill List is empty',color: Colors.red);
                  }
                  return null;
                },
              ),
              ResetIntent: CallbackAction<ResetIntent>(
                onInvoke: (intent) {
                  // Show logout confirm dialog
                  billingProvider.clearBillingData(context);
                },
              ),
              NextPageIntent: CallbackAction<NextPageIntent>(
                onInvoke: (intent) {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context)=>const OrderDetailPage()));
                  return null;
                },
              ),
              LastBillIntent: CallbackAction<LastBillIntent>(
                onInvoke: (intent) {
                  billingProvider.getLastOrderDetails(context);
                  return null;
                },
              ),
              AltOnlyIntent: CallbackAction<Intent>(
                onInvoke: (intent) {
                  print('Alt alone pressed!');
                  return null;
                },
              ),
              F1Intent: CallbackAction<F1Intent>(
                onInvoke: (intent) {
                  final billingProvider = Provider.of<BillingProvider>(context, listen: false);
                  final customerProvider = Provider.of<CustomersProvider>(context, listen: false);

                  // Toggle dialog
                  print("_isPaymentDialogOpen:$_isPaymentDialogOpen");
                  if (_isPaymentDialogOpen) {
                    if (_dialogContext != null) {
                      setState(() {
                        Navigator.of(_dialogContext!).pop(); // Close dialog
                        _isPaymentDialogOpen = false;
                        _dialogContext = null;
                      });
                    }
                    return;
                  }

                  if (billingProvider.billingItems.isEmpty) {
                    billingProvider.printButtonController.reset();
                    Toasts.showToastBar(
                      context: context,
                      text: 'Bill List is empty',
                      color: Colors.red,
                    );
                    return;
                  }
                  // Open dialog
                  showPaymentBalanceDialog(
                    context,
                    onPressPrint: (){
                      final paymentMap = {
                        'UPI': '1',
                        'Money Transfer': '2',
                        'Cheque': '2',
                        'Cash': '2',
                        'Credit': '3',
                      };
                      final selectedMethod = billingProvider.selectBillMethod.toString();
                      final paymentId = paymentMap[selectedMethod] ?? '0';
                      print("Payment Method: $selectedMethod, Payment ID: $paymentId");
                      final billStatus = billingProvider.selectBillMethod.toString() == 'Credit' ? 0 : 1;// default 0 if not found
                      if(customerProvider.selectedCustomerId.isEmpty){
                        customerProvider.setCustomerDetails(
                            customerId: ProjectData.cashId, customerName: customerProvider.selectedCustomerName,
                            customerMobile: customerProvider.selectedCustomerMobile,
                            customerAddress: customerProvider.customerAddressController.text, deliveryAddress: '');
                      }
                      billingProvider.placeOrderAndPrintBill(
                        context,
                        order: Order(
                            customerMobile: customerProvider.selectedCustomerMobile,
                            customerId: customerProvider.selectedCustomerId,
                            customerName: customerProvider.selectedCustomerName,
                            customerAddress: customerProvider.customerAddressController.text,
                            cashier: billingProvider.cashierNameController.text.trim(),
                            paymentMethod: billingProvider.selectBillMethod.toString(),
                            //paymentId: billingProvider.selectBillMethod.toString()=="Cash"?'2':'1',
                            paymentId: paymentId,
                            splitAmount: billingProvider.upiPayment.text,
                            creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                ? (billingProvider.creditDays ?? 0)
                                : 0,
                            products: billingProvider.billingItems,
                            orderGrandTotal: billingProvider.calculatedGrandTotal().toString(),
                            orderSubTotal: billingProvider.calculatedGrandTotal().toString(),
                            receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                            payBackAmt:(((billingProvider.paymentReceived.text.isEmpty? 0.0:double.parse(billingProvider.paymentReceived.text))
                                -billingProvider.calculatedGrandTotal()).abs().toStringAsFixed(2)),
                            savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
                            billStatus: billStatus,
                            salesmanId: localData.userId.toString(),
                          gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                            pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                            laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                        ),
                      );
                    },
                    onPressPrintHold: () async {
                      final paymentMap = {
                        'UPI': '1',
                        'Money Transfer': '2',
                        'Cheque': '2',
                        'Cash': '2',
                        'Credit': '3',
                      };
                      final selectedMethod = billingProvider.selectBillMethod.toString();
                      final paymentId = paymentMap[selectedMethod] ?? '0';

                      if (customerProvider.selectedCustomerId.isEmpty) {
                        customerProvider.setCustomerDetails(
                          customerId: ProjectData.cashId,
                          customerName: "",
                          customerMobile: "",
                          customerAddress: "", deliveryAddress: '',
                        );
                      }

                      final now = DateTime.now();
                      final billNo = 'BILL${now.millisecondsSinceEpoch % 10000}';
                      final formattedDate = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';

                      await billingProvider.saveHoldBillDetails(
                        order: Order(
                          id: billNo,                  // ✅ Bill No
                          createdTs: formattedDate,    // ✅ Date
                          customerMobile: customerProvider.selectedCustomerMobile,
                          customerId: customerProvider.selectedCustomerId,
                          customerName: customerProvider.selectedCustomerName,
                          customerAddress: customerProvider.customerAddressController.text,
                          cashier: billingProvider.cashierNameController.text.trim(),
                          paymentMethod: billingProvider.selectBillMethod.toString(),
                          paymentId: paymentId,
                            splitAmount: billingProvider.upiPayment.text,
                          creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                              ? (billingProvider.creditDays ?? 0)
                              : 0,
                          products: billingProvider.billingItems,
                          orderGrandTotal: billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                          orderSubTotal: billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                          receivedAmt: billingProvider.paymentReceived.text.isEmpty
                              ? "0.0"
                              : double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                          payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                              ? 0.0
                              : double.parse(billingProvider.paymentReceived.text)) -
                              billingProvider.calculatedGrandTotal())
                              .abs())
                              .toStringAsFixed(2),
                          savings: '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                          billStatus: 0,
                          salesmanId: localData.userId.toString(),
                          gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                            pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                            laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                        ),
                          context: context
                      );

                      // ✅ Show confirmation SnackBar / Toast
                      Toasts.showToastBar(
                        context: context,
                        text: 'Bill saved to Hold successfully',
                        color: Colors.green,
                      );

                      // ✅ Reset loading button
                      billingProvider.printAfterChangeButtonControllerHold.reset();

                      // ✅ Go back to main billing screen
                      Navigator.pop(context, true);
                    },

                  ).then((_) {
                    // Reset state when dialog closes
                    setState(() {
                      _isPaymentDialogOpen = false;
                      _dialogContext = null;
                    });
                  });

                  setState(() {
                    _isPaymentDialogOpen = true;
                    _dialogContext = context;
                  }); // Save context to close later
                },
              ),
              F2Intent: CallbackAction<F2Intent>(
                onInvoke: (intent) async {
                  print("👉 F2 Pressed");
                  {
                    if (billingProvider.billingItems.isEmpty) {
                      billingProvider.printButtonController.reset();
                      Toasts.showToastBar(
                        context: context,
                        text: 'Bill List is empty',
                        color: Colors.red,
                      );
                      return;
                    }

                    // ✅ Directly hold the bill without payment dialog
                    final paymentMap = {
                      'UPI': '1',
                      'Money Transfer': '2',
                      'Cheque': '2',
                      'Cash': '2',
                      'Credit': '3',
                    };
                    final selectedMethod = billingProvider
                        .selectBillMethod ?? "Cash"; // default Cash
                    final paymentId = paymentMap[selectedMethod] ?? '0';

                    if (customerProvider.selectedCustomerId.isEmpty) {
                      customerProvider.setCustomerDetails(
                        customerId: ProjectData.cashId,
                        customerName: "",
                        customerMobile: "",
                        customerAddress: "", deliveryAddress: '',
                      );
                    }

                    final now = DateTime.now();
                    final billNo = 'BILL${now.millisecondsSinceEpoch %
                        10000}';
                    final formattedDate = '${now.day}/${now.month}/${now
                        .year} ${now.hour}:${now.minute}';

                    await billingProvider.saveHoldBillDetails(
                      order: Order(
                        id: billNo,
                        // ✅ Bill No
                        createdTs: formattedDate,
                        // ✅ Date
                        customerMobile: customerProvider
                            .selectedCustomerMobile,
                        customerId: customerProvider.selectedCustomerId,
                        customerName: customerProvider.selectedCustomerName,
                        customerAddress: customerProvider
                            .customerAddressController.text,
                        cashier: billingProvider.cashierNameController.text
                            .trim(),
                          splitAmount: billingProvider.upiPayment.text,
                        paymentMethod: billingProvider.selectBillMethod
                            .toString(),
                        paymentId: paymentId,
                        creditDays: billingProvider.selectBillMethod
                            .toString() == "Credit"
                            ? (billingProvider.creditDays ?? 0)
                            : 0,
                        products: billingProvider.billingItems,
                        orderGrandTotal: billingProvider
                            .calculatedGrandTotal().toStringAsFixed(2),
                        orderSubTotal: billingProvider
                            .calculatedGrandTotal().toStringAsFixed(2),
                        receivedAmt: billingProvider.paymentReceived.text
                            .isEmpty
                            ? "0.0"
                            : double
                            .parse(
                            billingProvider.paymentReceived.text)
                            .toStringAsFixed(1),
                        payBackAmt: (((billingProvider.paymentReceived.text
                            .isEmpty
                            ? 0.0
                            : double.parse(
                            billingProvider.paymentReceived.text)) -
                            billingProvider.calculatedGrandTotal())
                            .abs())
                            .toStringAsFixed(2),
                        savings: '${billingProvider.billingItems.fold(
                            0.0, (t, i) => t + i.calculateDiscount())}',
                        billStatus: 0,
                        salesmanId: localData.userId.toString(),
                        gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                          pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                          laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                      ),
                        context: context
                    );


                    Toasts.showToastBar(
                      context: context,
                      text: 'Bill saved to Hold successfully',
                      color: Colors.green,
                    );

                    billingProvider.printAfterChangeButtonControllerHold
                        .reset();
                    // ✅ Optionally, clear current billing items after hold
                    billingProvider.billingItems.clear();
                    billingProvider.quantityControllers.clear();
                    billingProvider.notifyListeners();
                  }
                },   //F6 last bill
              ),
              F6Intent: CallbackAction<F6Intent>(
                onInvoke: (intent) {
                  print("👉 F3 Pressed");
                  billingProvider.getLastOrderDetails(context);
                  return null;
                },   //F6 last bill
              ),
              AddCustomerIntent: CallbackAction<AddCustomerIntent>(
                onInvoke: (intent) {
                  // Open AddCustomerDialog on Alt + C
                  // showDialog(
                  //   context: context,
                  //   builder: (context) => AddCustomerDialog(),
                  // );
                  // return null;
                  showDialog(
                    context: context,
                    builder: (context) => AddCustomerDialog(),
                  );
                },
              ),
              RefreshIntent: CallbackAction<RefreshIntent>(
                onInvoke: (intent) {
                  // Call getProducts() on Alt + L
                  billingProvider.getProducts();
                  return null;
                },
              ),
              HelpIntent: CallbackAction<HelpIntent>(
                onInvoke: (intent) {
                  ShortcutHelpDialog.show(context); // Help dialog open
                  return null;
                },
              ),
              ReturnIntent: CallbackAction<ReturnIntent>(
                onInvoke: (intent) {
                  showReturnQuantityDialog();
                  return null;
                },
              ),
              HoldIntent: CallbackAction<HoldIntent>(
                  onInvoke: (intent) async {
                    // ✅ Wait for result from HoldBillsScreen
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HoldBillsScreen()),
                    );

                    // ✅ If user released a bill, rebuild the screen
                    if (result == true) {
                      setState(() {}); // refreshes UI to show restored products
                    }
                  }

              ),
              LogoutIntent: CallbackAction<LogoutIntent>(
                onInvoke: (intent) {
                  // Show logout confirm dialog
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        backgroundColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Do you want to log out?",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.white,
                                    side: BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  child: const Text(
                                    "No",
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () async {
                                    userDataProvider.logout(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    side:
                                    BorderSide(color: AppColors.secondary),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  child: const Text(
                                    "Yes",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                  return null;
                },
              ),
              //         F1Intent: CallbackAction<F1Intent>(
              //           onInvoke: (intent) => {
              //             print("👉 F1 Pressed"),
              //             if(billingProvider.billingItems.isNotEmpty){
              //               billingProvider.paymentReceived.clear(),
              //             billingProvider.paymentBalance.clear(),
              //         showPaymentBalanceDialog(
              //         context,
              //         onPressPrint: (){
              //           final paymentMap = {
              //                                 'UPI': '1',
              //                                 'Money Transfer': '2',
              //                                 'Cheque': '2',
              //                                 'Cash': '2',
              //                                 'Credit': '3',
              //                               };
              //           final selectedMethod = billingProvider.selectBillMethod.toString();
              //           final paymentId = paymentMap[selectedMethod] ?? '0';
              //           final billStatus = billingProvider.selectBillMethod.toString() == 'Credit' ? 0 : 1;// default 0 if not found
              //           if(customerProvider.selectedCustomerId.isEmpty){
              //             customerProvider.setCustomerDetails(
              //                 customerId: ProjectData.cashId, customerName: customerProvider.selectedCustomerName,
              //                 customerMobile: customerProvider.selectedCustomerMobile,
              //                 customerAddress: customerProvider.customerAddressController.text);
              //           }
              //           billingProvider.placeOrderAndPrintBill(
              //             context,
              //             order: Order(
              //                 customerMobile: customerProvider.selectedCustomerMobile,
              //                 customerId: customerProvider.selectedCustomerId,
              //                 customerName: customerProvider.selectedCustomerName,
              //                 customerAddress: customerProvider.customerAddressController.text,
              //                 cashier: billingProvider.cashierNameController.text.trim(),
              //                 paymentMethod: billingProvider.selectBillMethod.toString(),
              //                 //paymentId: billingProvider.selectBillMethod.toString()=="Cash"?'2':'1',
              //                 paymentId: paymentId,
              //                 creditDays: billingProvider.selectBillMethod.toString() == "Credit"
              //                     ? (billingProvider.creditDays ?? 0)
              //                     : 0,
              //                 products: billingProvider.billingItems,
              //                 orderGrandTotal: billingProvider.calculatedGrandTotal().toString(),
              //                 orderSubTotal: billingProvider.calculatedGrandTotal().toString(),
              //                 receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
              //                 payBackAmt:(((billingProvider.paymentReceived.text.isEmpty? 0.0:double.parse(billingProvider.paymentReceived.text))
              //                     -billingProvider.calculatedGrandTotal()).abs().toStringAsFixed(2)),
              //                 savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
              //                 billStatus: billStatus
              //             ),
              //           );
              //         },
              //             onPressPrintHold: (){
              //              final paymentMap = {
              //                                 'UPI': '1',
              //                                 'Money Transfer': '2',
              //                                 'Cheque': '2',
              //                                 'Cash': '2',
              //                                 'Credit': '3',
              //                               };
              //               final selectedMethod = billingProvider.selectBillMethod.toString();
              //               final paymentId = paymentMap[selectedMethod] ?? '0';
              //               final billStatus = billingProvider.selectBillMethod.toString() == 'Credit' ? 0 : 1;// default 0 if not found
              //               if(customerProvider.selectedCustomerId.isEmpty){
              //                 customerProvider.setCustomerDetails(
              //                     customerId: ProjectData.cashId,
              //                     customerName: customerProvider.selectedCustomerName,
              //                     customerMobile: customerProvider.selectedCustomerMobile,
              //                     customerAddress: customerProvider.customerAddressController.text);
              //               }
              //               billingProvider.placeOrderAndPrintBill(
              //                 context,
              //                 order: Order(
              //                     customerMobile: customerProvider.selectedCustomerMobile,
              //                     customerId: customerProvider.selectedCustomerId,
              //                     customerName: customerProvider.selectedCustomerName,
              //                     customerAddress: customerProvider.customerAddressController.text,
              //                     cashier: billingProvider.cashierNameController.text.trim(),
              //                     paymentMethod: billingProvider.selectBillMethod.toString(),
              //                     // paymentId: billingProvider.selectBillMethod.toString()=="Cash"?'2':'1',
              //                      paymentId: paymentId,
              //                     creditDays: billingProvider.selectBillMethod.toString() == "Credit"
              //                         ? (billingProvider.creditDays ?? 0)
              //                         : 0,
              //                     products: billingProvider.billingItems,
              //                     orderGrandTotal: billingProvider.calculatedGrandTotal().toString(),
              //                     orderSubTotal: billingProvider.calculatedGrandTotal().toString(),
              //                     receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
              //                     payBackAmt:(((billingProvider.paymentReceived.text.isEmpty? 0.0:double.parse(billingProvider.paymentReceived.text))
              //                         -billingProvider.calculatedGrandTotal()).abs().toStringAsFixed(2)),
              //                     savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}', billStatus: 0
              //                 ),
              //               );
              //             }
              //     ),
              //   }
              //   else{
              // billingProvider.printButtonController.reset(),
              // Toasts.showToastBar(context: context, text: 'Bill List is empty',color: Colors.red),
              // }
              //           },
              //         ),


            },
            child: Focus(
              focusNode: _focusNode,
              autofocus: true,
              child: PopScope(
                canPop: false,
                child: Scaffold(
                  backgroundColor: Color(0xffffffff),
                  appBar: AppBar(
                    backgroundColor: Color(0xffffffff),
                    toolbarHeight: 60,
                    leadingWidth: 380,
                    leading: Row(
                      children: [
                        Image.asset(
                          'assets/logo/app_logo.png',
                          width: 90,
                          height: 80,
                        ),
                        10.width,
                        Text.rich(
                          TextSpan(
                            text: '  Bill No :  ',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text: billingProvider.billNo ?? '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        10.width,
                        Text.rich(
                          TextSpan(
                            text: 'Cashier Name:  ',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text: localData.userName,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MyText(
                            text: "ARUU Billing Portal",
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                        MyText(
                          text: " v${ProjectData.version}",
                          color: Colors.grey,
                          fontSize: 14,
                          textAlign: TextAlign.end,
                        ),
                      ],
                    ),
                    centerTitle: true,
                    actions: [
                      CustomerFieldWidgets.iconButton(
                        context: context,
                        toolTip: ' Bill Details',
                        icon: 'assets/images/bill.svg',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const OrderDetailPage()),
                          );
                        },
                      ),

                      CustomerFieldWidgets.iconButton(
                        context: context,
                        toolTip: 'Add Customer',
                        icon: 'assets/images/customer.svg',
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AddCustomerDialog(),
                          );
                          //customerProvider.addCustomerDialog(context);
                        },
                      ),
                      CustomerFieldWidgets.iconButton(
                        context: context,
                        toolTip: 'Return Quantity',
                        icon: 'assets/images/return.svg',
                        onPressed: () {
                          showReturnQuantityDialog();

                        },
                      ),
                      CustomerFieldWidgets.iconButton(
                          context: context,
                          toolTip: 'Search Release bill',
                          icon: 'assets/images/release.svg',
                          onPressed: () async {
                            // ✅ Wait for result from HoldBillsScreen
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const HoldBillsScreen()),
                            );

                            // ✅ If user released a bill, rebuild the screen
                            if (result == true) {
                              setState(() {}); // refreshes UI to show restored products
                            }
                          }
                      ),
                      CustomerFieldWidgets.iconButton(
                        context: context,
                        toolTip: 'Refresh Stock Status',
                        icon: 'assets/images/Refresh.svg',
                        onPressed: () {
                          billingProvider.getProducts();
                        },
                      ),
                      Tooltip(
                        message: "Shortcut Keys Help",
                        child: IconButton(
                          onPressed: () {
                            ShortcutHelpDialog.show(context);
                          },
                          icon: Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.primary,
                            size: 35,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
                        child: CustomerFieldWidgets.iconButton(
                          context: context,
                          toolTip: 'Logout',
                          icon: 'assets/images/logout.svg',
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  backgroundColor: AppColors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 20, horizontal: 24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Do you want to log out?",
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.white,
                                              side: BorderSide(
                                                  color: AppColors.primary),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                            ),
                                            child: const Text(
                                              "No",
                                              style: TextStyle(
                                                color: AppColors.primary,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton(
                                            onPressed: () async {
                                              userDataProvider.logout(context);
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              side: BorderSide(
                                                  color: AppColors.secondary),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                            ),
                                            child: const Text(
                                              "Yes",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  body: GestureDetector(
                    onTap: () {
                      _focusNode.requestFocus();
                    },
                    child: billingProvider.isLoading
                        ? LoadingWidgets.circleLoading()
                        : SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                5.height,
                                Container(
                                  width: screenWidth,
                                  height: 70,
                                  //alignment: Alignment.center,
                                  padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                                  color: Color(0xfffdfafa),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Customer Address
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            0, 0, 10, 0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            MyText(
                                                text: 'Customer',
                                                fontSize: 13,
                                                color: Color(0xff9E9E9E)),
                                            SizedBox(
                                              width: screenWidth * 0.25,
                                              height: 50,
                                              child: KeyboardDropdownField<
                                                  Customer>(
                                                items: customerProvider
                                                    .allCustomersList,
                                                borderRadius: 5,
                                                borderColor:
                                                    Colors.grey.shade300,
                                                hintText: "Cust. Contact",
                                                labelText: "",
                                                labelBuilder: (customer) =>
                                                    '${customer.name} - ${customer.mobile}',
                                                itemBuilder: (customer) =>
                                                    Container(
                                                  width: screenWidth * 0.20,
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          10, 5, 10, 5),
                                                  child: MyText(
                                                    text:
                                                        '${customer.name} - ${customer.mobile}',
                                                    color: Colors.black,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                textEditingController:
                                                    customerProvider
                                                        .cusController,
                                                // onSelected: (value) {
                                                //   String formatAddress(
                                                //       AddressDetail? value) {
                                                //     if (value == null)
                                                //       return '';
                                                //     return "${value.addressLine1} ${value.area} ${value.city} ${value.state}-${value.pincode}"
                                                //         .replaceAll(',,', ',');
                                                //   }
                                                //
                                                //   AddressDetail? homeAddress;
                                                //   List<AddressDetail>
                                                //       deliveryAddresses = [];
                                                //
                                                //   // Get Home address (only one)
                                                //   try {
                                                //     homeAddress = value
                                                //         .addressDetails!
                                                //         .firstWhere(
                                                //       (e) =>
                                                //           e.type!
                                                //               .toLowerCase() ==
                                                //           'home',
                                                //     );
                                                //   } catch (_) {}
                                                //   deliveryAddresses = value
                                                //       .addressDetails!
                                                //       .where((e) =>
                                                //           e.type!
                                                //               .toLowerCase() ==
                                                //           'delivery')
                                                //       .toList();
                                                //   List<String>
                                                //       deliveryFormattedList =
                                                //       deliveryAddresses
                                                //           .map((addr) =>
                                                //               formatAddress(
                                                //                   addr))
                                                //           .toList();
                                                //   String deliveryFormatted =
                                                //       deliveryFormattedList
                                                //               .isNotEmpty
                                                //           ? deliveryFormattedList
                                                //               .first
                                                //           : '';
                                                //   customerProvider
                                                //       .setDeliveryAddressList(
                                                //           deliveryFormattedList);
                                                //   customerProvider
                                                //       .setSelectedDeliveryAddress(
                                                //           deliveryFormattedList
                                                //                   .isEmpty
                                                //               ? ""
                                                //               : deliveryFormattedList
                                                //                   .first);
                                                //   customerProvider
                                                //           .deliveryAddressController
                                                //           .text =
                                                //       deliveryFormattedList
                                                //           .first;
                                                //   customerProvider
                                                //       .setCustomerDetails(
                                                //           customerId: value
                                                //               .userId
                                                //               .toString(),
                                                //           customerName: value
                                                //               .name
                                                //               .toString(),
                                                //           customerMobile: value
                                                //               .mobile
                                                //               .toString(),
                                                //           customerAddress:
                                                //               formatAddress(
                                                //                   homeAddress),
                                                //           deliveryAddress:
                                                //               deliveryFormatted);
                                                //   _focusNode.requestFocus();
                                                // },
                                                onSelected: (value) {
                                                  String formatAddress(
                                                      AddressDetail? value) {
                                                    if (value == null)
                                                      return '';
                                                    return "${value.addressLine1 ?? ''} ${value.area ?? ''} ${value.city ?? ''} ${value.state ?? ''}-${value.pincode ?? ''}"
                                                        .replaceAll(',,', ',')
                                                        .trim();
                                                  }

                                                  AddressDetail? homeAddress;
                                                  List<AddressDetail>
                                                      deliveryAddresses = [];
                                                  try {
                                                    homeAddress = value
                                                        .addressDetails
                                                        ?.firstWhere(
                                                      (e) =>
                                                          (e.type ?? '')
                                                              .toLowerCase() ==
                                                          'home',
                                                      orElse: () =>
                                                          AddressDetail(), // prevent crash
                                                    );
                                                  } catch (_) {}

                                                  print(
                                                      "Delivery  ${value.addressDetails}");

                                                  deliveryAddresses = value
                                                          .addressDetails
                                                          ?.where((e) =>
                                                              (e.type ?? '')
                                                                  .toLowerCase() ==
                                                              'delivery')
                                                          .toList() ??
                                                      [];

                                                  List<String>
                                                      deliveryFormattedList =
                                                      deliveryAddresses
                                                          .map((addr) =>
                                                              formatAddress(
                                                                  addr))
                                                          .toList();

                                                  String deliveryFormatted =
                                                      deliveryFormattedList
                                                              .isNotEmpty
                                                          ? deliveryFormattedList
                                                              .first
                                                          : '';
                                                  // Update provider
                                                  customerProvider
                                                      .setDeliveryAddressList(
                                                          deliveryFormattedList);
                                                  customerProvider
                                                      .setSelectedDeliveryAddress(
                                                          deliveryFormatted);
                                                  customerProvider
                                                      .deliveryAddressController
                                                      .text = deliveryFormatted;

                                                  customerProvider
                                                      .setCustomerDetails(
                                                    customerId:
                                                        value.userId.toString(),
                                                    customerName:
                                                        value.name.toString(),
                                                    customerMobile:
                                                        value.mobile.toString(),
                                                    customerAddress:
                                                        formatAddress(
                                                            homeAddress),
                                                    deliveryAddress:
                                                        deliveryFormatted,
                                                  );

                                                  _focusNode.requestFocus();
                                                },
                                                onClear: () {
                                                  customerProvider
                                                      .setCustomerDetails(
                                                    customerId: "",
                                                    customerName: "",
                                                    customerMobile: "",
                                                    customerAddress: "",
                                                    deliveryAddress: "",
                                                  );
                                                  customerProvider
                                                      .setSelectedDeliveryAddress(
                                                          "");
                                                  //quantityVariationController.clear();
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          MyText(
                                              text: 'Customer Address',
                                              fontSize: 13,
                                              color: Color(0xff9E9E9E)),
                                          MyTextField(
                                            width: screenWidth * 0.25,
                                            height: 50,
                                            isOptional: true,
                                            controller: customerProvider
                                                .customerAddressController,
                                            hintText: "",
                                            labelText: '',
                                            focusedBorderColor:
                                                AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 5,
                                            //maxLines: null,
                                            //minLines: 2,
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              MyText(
                                                text: "Delivery Address",
                                                fontSize: 13,
                                                color: Color(0xff9E9E9E),
                                              ),
                                              SizedBox(
                                                width: screenWidth * 0.20,
                                                height: 40,
                                                child:
                                                    Consumer<CustomersProvider>(
                                                  builder:
                                                      (context, provider, _) {
                                                    return MyDropdownMenu<
                                                        String>(
                                                      width: screenWidth * 0.20,
                                                      enableSearch: true,
                                                      enableFilter: true,
                                                      menuHeight: 350,
                                                      initialSelection: provider
                                                          .selectedDeliveryAddress,
                                                      controller: provider
                                                          .deliveryAddressController,
                                                      dropdownMenuEntries:
                                                          provider
                                                              .deliveryAddressList
                                                              .map((address) {
                                                        return MyDropdownMenuEntry<
                                                            String>(
                                                          value: address,
                                                          label: address,
                                                        );
                                                      }).toList(),
                                                      onSelected:
                                                          (selectedAddress) {
                                                        provider
                                                            .setSelectedDeliveryAddress(
                                                                selectedAddress ??
                                                                    "");
                                                      },
                                                    );
                                                  },
                                                ),
                                              )
                                            ],
                                          ),
                                          Container(
                                            height: 70,
                                            alignment: Alignment.center,
                                            child: IconButton(
                                                tooltip: "Add Delivery Address",
                                                onPressed: () {
                                                  if (customerProvider
                                                      .cusController.text
                                                      .toString()
                                                      .isEmpty) {
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text:
                                                          'Please Select Customer',
                                                      color: AppColors
                                                          .errorMessage,
                                                    );
                                                  } else {
                                                    customerProvider
                                                        .changeState(
                                                            "Tamil Nadu");
                                                    customerProvider
                                                        .addDeliveryAddressDialog(
                                                            context,
                                                            customerProvider
                                                                .selectedCustomerId);
                                                  }
                                                },
                                                icon: Icon(
                                                  Icons.add_circle,
                                                  color: AppColors.primary,
                                                  size: 40,
                                                )),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                10.height,

                                /// Fixed Header:
                                // Row containing Search Dropdown and Variation/Quantity field
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 20, right: 20),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      /// Searchable DropdownMenu (Header)
                                      Row(
                                        children: [
                                          billingProvider.barcodeMode
                                              ? MyTextField(
                                                  width: screenWidth * 0.55,
                                                  height: 45,
                                                  isOptional: true,
                                                  controller: billingProvider
                                                      .barcodeScanner,
                                                  labelText: 'Barcode ...',
                                                  hintText: 'Scan Barcode...',
                                                  maxLines: null,
                                                  minLines: 2,
                                                  focusedBorderColor:
                                                      AppColors.primary,
                                                  enabledBorderColor:
                                                      Color(0xff9e9e9e),
                                                  //textAlign: TextAlign.left,
                                                  autofocus: true,
                                                  onChanged: (value) {
                                                    print(
                                                        "Barcode value $value");
                                                    //billingProvider.findProductByBarcode(value);
                                                  },
                                                  onEditingComplete: () {
                                                    //billingProvider.findProductByBarcode(context,billingProvider.barcodeScanner.text);
                                                    try {
                                                      final enteredBarcode =
                                                          billingProvider
                                                              .barcodeScanner
                                                              .text
                                                              .trim();

                                                      // Debug print to check scanned value
                                                      log("Scanned Barcode: $enteredBarcode");

                                                      final product =
                                                          billingProvider
                                                              .productsList
                                                              .firstWhere((p) {
                                                        log("Checking product barcode: ${p.barcode}"); // 🔑 print each product barcode
                                                        return p.barcode ==
                                                            enteredBarcode;
                                                      });

                                                      billingProvider
                                                              .selectedProduct =
                                                          product;

                                                      billingProvider
                                                              .barcodeScanner
                                                              .text =
                                                          "${product.pTitle.toString()} ${product.pVariation.toString()}${product.unit.toString()}";

                                                      fieldFocusNode
                                                          .requestFocus();
                                                    } catch (e) {
                                                      Toasts.showToastBar(
                                                        context: context,
                                                        text:
                                                            "Please scan correct barcode..",
                                                        color: Colors.red,
                                                      );
                                                    }
                                                  },
                                                )
                                              : SizedBox(
                                                  width: screenWidth * 0.55,
                                                  child: KeyboardDropdownField<
                                                      ProductData>(
                                                    borderRadius: 20,
                                                    borderColor:
                                                        Color(0xff9E9E9E),
                                                    focusNode:
                                                    billingProvider.dropdownFocusNode,
                                                    items: billingProvider
                                                        .productsList,
                                                    hintText:
                                                        "Search Product...",
                                                    labelText: " Product",
                                                    labelBuilder: (product) => product
                                                                .isLoose ==
                                                            '0'
                                                        ? '${product.pTitle} ${product.pVariation ?? ""}${product.unit ?? ""}'
                                                        : '${product.pTitle} (${product.pVariation ?? ""})',
                                                    itemBuilder: (product) =>
                                                        Container(
                                                      width: screenWidth * 0.60,
                                                      padding: const EdgeInsets
                                                          .fromLTRB(
                                                          10, 5, 10, 5),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          MyText(
                                                            text: product
                                                                        .isLoose ==
                                                                    '0'
                                                                ? '${product.pTitle} ${product.pVariation ?? ""}${product.unit ?? ""}'
                                                                : '${product.pTitle} (${product.pVariation ?? ""})',
                                                            color: Colors.black,
                                                            fontSize: 14,
                                                          ),
                                                          SizedBox(
                                                            width: 70,
                                                            child: MyText(
                                                              text: product
                                                                          .isLoose ==
                                                                      '1'
                                                                  ? "₹${(double.parse(product.mrp.toString()) / (double.parse(product.stockQty.toString()) / 1000)).toStringAsFixed(1)}/kg"
                                                                  : "₹${double.parse(product.mrp.toString()).toStringAsFixed(1)}",
                                                              fontSize: 14,
                                                              color:
                                                                  Colors.orange,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    textEditingController:
                                                        dropdownController,
                                                    onSelected: (product) {
                                                      billingProvider
                                                              .selectedProduct =
                                                          product;
                                                      billingProvider
                                                          .updateTemporaryFields(
                                                        variation:
                                                            product.isLoose ==
                                                                    '1'
                                                                ? 1.0
                                                                : null,
                                                        quantity:
                                                            product.isLoose ==
                                                                    '0'
                                                                ? 1
                                                                : null,
                                                      );
                                                      fieldFocusNode
                                                          .requestFocus();
                                                    },
                                                    onClear: () {
                                                      billingProvider
                                                              .selectedProduct =
                                                          null;
                                                      billingProvider
                                                          .updateTemporaryFields(
                                                        quantity: 0,
                                                        variation: 0.0,
                                                      );
                                                      //quantityVariationController.clear();
                                                    },
                                                  ),
                                                ),
                                          10.width,
                                          // IconButton(
                                          //     tooltip:
                                          //         billingProvider.barcodeMode
                                          //             ? 'Search Products'
                                          //             : 'Scan Products',
                                          //     onPressed: () {
                                          //       //controller.barcodeMode.value = !controller.barcodeMode.value;
                                          //       if (billingProvider
                                          //           .barcodeMode) {
                                          //         dropdownFocusNode
                                          //             .requestFocus();
                                          //       }
                                          //       billingProvider
                                          //           .barcodeModeChange();
                                          //       print(
                                          //           "scan ${billingProvider.barcodeMode}");
                                          //     },
                                          //     icon: billingProvider.barcodeMode
                                          //         ? const Icon(Icons.search,
                                          //             color: Colors.grey)
                                          //         : const Icon(
                                          //             Icons.barcode_reader,
                                          //             color: Colors.grey)),

                                          IconButton(
                                              tooltip: billingProvider.barcodeMode ? 'Search Products' : 'Scan Products',
                                              onPressed: (){
                                                //controller.barcodeMode.value = !controller.barcodeMode.value;
                                                billingProvider.barcodeModeChange();
                                                print("scan ${billingProvider.barcodeMode}");
                                              },
                                              icon: billingProvider.barcodeMode ?  const Icon(Icons.search,color: Colors.grey) :
                                              const Icon(Icons.barcode_reader,color: Colors.grey)
                                          ),
                                          30.width,

                                          /// Variation/Quantity field (Header)
                                          Container(
                                            width: screenWidth * 0.10,
                                            alignment: Alignment.center,
                                            child: TextFormField(
                                              focusNode: fieldFocusNode,
                                              decoration: InputDecoration(
                                                filled: true,
                                                fillColor: AppColors
                                                    .textFieldBackground,
                                                labelText: billingProvider
                                                            .selectedProduct
                                                            ?.isLoose ==
                                                        '1'
                                                    ? "Variation(kg)"
                                                    : "Quantity",
                                                labelStyle: GoogleFonts.lato(),
                                                contentPadding:
                                                    const EdgeInsets.fromLTRB(
                                                        10, 30, 5, 0),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  borderSide: BorderSide(
                                                    width: 0,
                                                    color: AppColors
                                                        .textFieldBackground,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  borderSide: BorderSide(
                                                    width: 0,
                                                    color: Color(0xff9e9e9e),
                                                  ),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  borderSide: BorderSide(
                                                    width: 0,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              controller:
                                                  quantityVariationController,
                                              keyboardType:
                                                  TextInputType.number,
                                              inputFormatters: billingProvider
                                                          .selectedProduct
                                                          ?.isLoose ==
                                                      '1'
                                                  ? InputFormatters
                                                      .variationInput
                                                  : InputFormatters
                                                      .quantityInput,
                                              //     : [
                                              //   StrictNonZeroIntFormatter(),
                                              // ],
                                              onChanged: (value) {
                                                if (billingProvider.selectedProduct != null) {
                                                  if (billingProvider.selectedProduct!.isLoose == '1') {
                                                    // Loose product → default 1kg if empty or 0
                                                    final entered = double.tryParse(value);
                                                    billingProvider.updateTemporaryFields(
                                                      variation: ((entered == null || entered <= 0 ? 1.0 : entered) * 1000),
                                                    );
                                                  } else {
                                                    // Normal product → default 1 if empty or 0
                                                    final qty = int.tryParse(value);
                                                    billingProvider.updateTemporaryFields(
                                                      quantity: (qty == null || qty <= 0 ? 1 : qty),
                                                    );
                                                  }
                                                }
                                              },

                                              // onFieldSubmitted: (value) {
                                              //   if (billingProvider.selectedProduct == null) {
                                              //     Toasts.showToastBar(
                                              //       context: context,
                                              //       text: "Please add product",
                                              //       color: Colors.red,
                                              //     );
                                              //     return;
                                              //   }
                                              //
                                              //   final product = billingProvider.selectedProduct!;
                                              //   BillingItem? existingItem;
                                              //   try {
                                              //     existingItem = billingProvider.billingItems.firstWhere(
                                              //           (it) => it.id == product.id.toString(),
                                              //     );
                                              //   } catch (_) {
                                              //     existingItem = null;
                                              //   }
                                              //
                                              //   if (product.isLoose == '1') {
                                              //     final parsed = double.tryParse(value);
                                              //     final double enteredKg =
                                              //     (parsed == null || parsed <= 0) ? 1.0 : parsed;
                                              //     final double enteredQty = enteredKg * 1000; // in grams
                                              //     final int stockQty = int.tryParse(product.stockQty.toString()) ?? 0;
                                              //     final double alreadyQty = existingItem?.variation ?? 0.0;
                                              //
                                              //     if (enteredQty + alreadyQty > stockQty) {
                                              //       Toasts.showToastBar(
                                              //         context: context,
                                              //         text:
                                              //         "Entered weight is more than stock (${stockQty}g, already added ${alreadyQty.toInt()}g).",
                                              //         color: Colors.red,
                                              //       );
                                              //       fieldFocusNode.requestFocus();
                                              //       return;
                                              //     }
                                              //
                                              //     if (existingItem != null) {
                                              //       existingItem.variation += enteredQty;
                                              //       billingProvider.updateExistingBillingItem(existingItem);
                                              //     } else {
                                              //       billingProvider.addBillingItem(
                                              //         BillingItem(
                                              //           id: product.id.toString(),
                                              //           product: product,
                                              //           productTitle: "${product.pTitle} ${enteredKg} kg",
                                              //           variation: enteredQty,
                                              //           variationUnit: "${product.pVariation}${product.unit}",
                                              //           quantity: 1,
                                              //         ),
                                              //       );
                                              //     }
                                              //   } else {
                                              //     final int enteredQty = int.tryParse(value) == null || int.tryParse(value)! <= 0
                                              //         ? 1
                                              //         : int.parse(value);
                                              //     final int stockQty = int.tryParse(product.stockQty.toString()) ?? 0;
                                              //     final int alreadyQty = existingItem?.quantity ?? 0;
                                              //
                                              //     if (enteredQty + alreadyQty > stockQty) {
                                              //       Toasts.showToastBar(
                                              //         context: context,
                                              //         text:
                                              //         "Entered quantity is more than stock ($stockQty, already added $alreadyQty).",
                                              //         color: Colors.red,
                                              //       );
                                              //       fieldFocusNode.requestFocus();
                                              //       return;
                                              //     }
                                              //
                                              //     if (existingItem != null) {
                                              //       existingItem.quantity += enteredQty;
                                              //       billingProvider.updateExistingBillingItem(existingItem);
                                              //     } else {
                                              //       billingProvider.addBillingItem(
                                              //         BillingItem(
                                              //           id: product.id.toString(),
                                              //           product: product,
                                              //           productTitle: product.pTitle ?? '',
                                              //           variation: 1,
                                              //           variationUnit: "${product.pVariation}${product.unit}",
                                              //           quantity: enteredQty,
                                              //         ),
                                              //       );
                                              //     }
                                              //   }
                                              //
                                              //   // Clear fields
                                              //   billingProvider.barcodeScanner.clear();
                                              //   billingProvider.selectedProduct = null;
                                              //   scrollDown();
                                              //   dropdownFocusNode.requestFocus();
                                              //   dropdownController.clear();
                                              //   quantityVariationController.clear();
                                              // },
                                              onFieldSubmitted: (value) {
                                                if (billingProvider.selectedProduct == null) {
                                                  Toasts.showToastBar(
                                                    context: context,
                                                    text: "Please add product",
                                                    color: Colors.red,
                                                  );
                                                  return;
                                                }

                                                final product = billingProvider.selectedProduct!;
                                                final enteredValue = value.trim().isEmpty ? "1" : value.trim();

                                                // 🔒 Step 1: Check if product already exists
                                                final alreadyExists = billingProvider.billingItems.any(
                                                      (item) => item.id == product.id.toString(),
                                                );

                                                if (alreadyExists) {
                                                  Toasts.showToastBar(
                                                    context: context,
                                                    text: "This product is already added!",
                                                    color: Colors.red,
                                                  );
                                                  billingProvider.dropdownFocusNode.requestFocus();
                                                  dropdownController.clear();
                                                  quantityVariationController.clear();
                                                  billingProvider.selectedProduct = null;
                                                  return; // 🚫 Stop further processing
                                                }

                                                // ✅ Step 2: Normal product adding logic
                                                if (product.isLoose == '1') {
                                                  final parsed = double.tryParse(enteredValue) ?? 1.0;
                                                  final double enteredKg = parsed <= 0 ? 1.0 : parsed;
                                                  final int stockQty = int.tryParse(product.qtyLeft.toString()) ?? 0;
                                                  final double enteredQty = enteredKg * 1000.0;

                                                  if (enteredQty > stockQty) {
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text: "Entered weight exceeds available stock (${stockQty}g).",
                                                      color: Colors.red,
                                                    );
                                                    fieldFocusNode.requestFocus();
                                                    return;
                                                  }

                                                  billingProvider.addBillingItem(
                                                    BillingItem(
                                                      id: product.id!.toString(),
                                                      product: product,
                                                      productTitle: "${product.pTitle} ${enteredKg} kg",
                                                      variation: enteredQty,
                                                      variationUnit: "${product.pVariation}${product.unit}",
                                                      quantity: 1,
                                                        pouchQuantity: 1,
                                                      lamination: 0
                                                    ),
                                                  );
                                                } else {
                                                  final int enteredQty = int.tryParse(enteredValue) ?? 1;
                                                  final int finalQty = enteredQty <= 0 ? 1 : enteredQty;
                                                  final int stockQty = int.tryParse(product.qtyLeft.toString()) ?? 0;

                                                  if (finalQty > stockQty) {
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text: "Entered quantity exceeds available stock ($stockQty).",
                                                      color: Colors.red,
                                                    );
                                                    fieldFocusNode.requestFocus();
                                                    return;
                                                  }

                                                  billingProvider.addBillingItem(
                                                    BillingItem(
                                                      id: product.id!.toString(),
                                                      product: product,
                                                      productTitle: product.pTitle ?? '',
                                                      variation: 1,
                                                      variationUnit: "${product.pVariation}${product.unit}",
                                                      quantity: finalQty,
                                                      pouchQuantity: 1,
                                                      lamination: 0
                                                    ),
                                                  );
                                                }

                                                // ✅ Step 3: Clear input + reset UI
                                                billingProvider.barcodeScanner.clear();
                                                billingProvider.selectedProduct = null;
                                                scrollDown();
                                                billingProvider.dropdownFocusNode.requestFocus();
                                                dropdownController.clear();
                                                quantityVariationController.clear();
                                              },

                                              // onFieldSubmitted: (value) {
                                              //   if (billingProvider
                                              //           .selectedProduct ==
                                              //       null) {
                                              //     Toasts.showToastBar(
                                              //         context: context,
                                              //         text:
                                              //             "Please add product",
                                              //         color: Colors.red);
                                              //     return;
                                              //   }
                                              //
                                              //   final product = billingProvider
                                              //       .selectedProduct!;
                                              //   // find existing safely
                                              //   BillingItem? existingItem;
                                              //   try {
                                              //     existingItem = billingProvider
                                              //         .billingItems
                                              //         .firstWhere(
                                              //       (it) =>
                                              //           it.id ==
                                              //           product.id.toString(),
                                              //     );
                                              //   } catch (e) {
                                              //     existingItem = null;
                                              //   }
                                              //
                                              //   if (product.isLoose == '1') {
                                              //     final parsed =
                                              //         double.tryParse(value);
                                              //     if (parsed == null ||
                                              //         parsed <= 0) {
                                              //       Toasts.showToastBar(
                                              //           context: context,
                                              //           text:
                                              //               'Please enter valid weight',
                                              //           color: Colors.red);
                                              //       return;
                                              //     }
                                              //     final int stockQty =
                                              //         int.tryParse(product
                                              //                 .stockQty
                                              //                 .toString()) ??
                                              //             0; // grams
                                              //     final double enteredQty =
                                              //         parsed * 1000.0; // grams
                                              //     final double alreadyQty =
                                              //         existingItem?.variation ??
                                              //             0.0;
                                              //
                                              //     if (enteredQty + alreadyQty >
                                              //         stockQty) {
                                              //       Toasts.showToastBar(
                                              //         context: context,
                                              //         text:
                                              //             "Entered weight is more than available stock (${stockQty}g, already added ${alreadyQty.toInt()}g).",
                                              //         color: Colors.red,
                                              //       );
                                              //       fieldFocusNode
                                              //           .requestFocus();
                                              //       return;
                                              //     }
                                              //
                                              //     if (existingItem != null) {
                                              //       existingItem.variation =
                                              //           existingItem.variation +
                                              //               enteredQty;
                                              //       billingProvider
                                              //           .updateExistingBillingItem(
                                              //               existingItem); // implement this to notify
                                              //     } else {
                                              //       billingProvider
                                              //           .addBillingItem(
                                              //         BillingItem(
                                              //           id: product.id!
                                              //               .toString(),
                                              //           product: product,
                                              //           productTitle:
                                              //               "${product.pTitle} ${parsed} kg",
                                              //           variation: enteredQty,
                                              //           variationUnit:
                                              //               "${product.pVariation}${product.unit}",
                                              //           quantity: 1,
                                              //         ),
                                              //       );
                                              //     }
                                              //   } else {
                                              //     final int enteredQty =
                                              //         int.tryParse(value) ?? 0;
                                              //     if (enteredQty <= 0) {
                                              //       Toasts.showToastBar(
                                              //           context: context,
                                              //           text:
                                              //               'Please enter valid quantity',
                                              //           color: Colors.red);
                                              //       return;
                                              //     }
                                              //     final int stockQty =
                                              //         int.tryParse(product
                                              //                 .stockQty
                                              //                 .toString()) ??
                                              //             0;
                                              //     final int alreadyQty =
                                              //         existingItem?.quantity ??
                                              //             0;
                                              //
                                              //     if (enteredQty + alreadyQty >
                                              //         stockQty) {
                                              //       Toasts.showToastBar(
                                              //         context: context,
                                              //         text:
                                              //             "Entered quantity is more than the available stock ($stockQty, already added $alreadyQty).",
                                              //         color: Colors.red,
                                              //       );
                                              //       fieldFocusNode
                                              //           .requestFocus();
                                              //       return;
                                              //     }
                                              //
                                              //     if (existingItem != null) {
                                              //       existingItem.quantity =
                                              //           existingItem.quantity +
                                              //               enteredQty;
                                              //       billingProvider
                                              //           .updateExistingBillingItem(
                                              //               existingItem);
                                              //     } else {
                                              //       billingProvider
                                              //           .addBillingItem(
                                              //         BillingItem(
                                              //           id: product.id!
                                              //               .toString(),
                                              //           product: product,
                                              //           productTitle:
                                              //               product.pTitle ??
                                              //                   '',
                                              //           variation: 1,
                                              //           variationUnit:
                                              //               "${product.pVariation}${product.unit}",
                                              //           quantity: enteredQty,
                                              //         ),
                                              //       );
                                              //     }
                                              //   }
                                              //
                                              //   // clear & reset UI
                                              //   billingProvider.barcodeScanner
                                              //       .clear();
                                              //   billingProvider
                                              //       .selectedProduct = null;
                                              //   scrollDown();
                                              //   dropdownFocusNode
                                              //       .requestFocus();
                                              //   dropdownController.clear();
                                              //   quantityVariationController
                                              //       .clear();
                                              // },
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ElevatedButton(
                                              onPressed: () {
                                                billingProvider
                                                    .getLastOrderDetails(
                                                        context);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  side: BorderSide(
                                                    color: Color(0xff0055989),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                minimumSize:
                                                    const Size(120, 48),
                                              ),
                                              child: MyText(
                                                text: 'Reprint',
                                                color: AppColors.secondary,
                                                fontSize: 14,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ElevatedButton(
                                              onPressed: () async {
                                                if (billingProvider.billingItems.isNotEmpty) {
                                                  // ✅ Payment map
                                                  final paymentMap = {
                                                    'UPI': '1',
                                                    'Money Transfer': '2',
                                                    'Cheque': '2',
                                                    'Cash': '2',
                                                    'Credit': '3',
                                                  };
                                                  final selectedMethod = billingProvider.selectBillMethod ?? "Cash";
                                                  final paymentId = paymentMap[selectedMethod] ?? '0';

                                                  // ✅ Assign default Cash customer if not selected
                                                  if (customerProvider.selectedCustomerId.isEmpty) {
                                                    customerProvider.setCustomerDetails(
                                                      customerId: ProjectData.cashId,
                                                      customerName: "",
                                                      customerMobile: "",
                                                      customerAddress: "",
                                                      deliveryAddress: '',
                                                    );
                                                  }

                                                  // ✅ Bill basic details
                                                  final now = DateTime.now();
                                                  final billNo = 'BILL${now.millisecondsSinceEpoch % 10000}';
                                                  final formattedDate =
                                                      '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';

                                                  // ✅ Save to Hold
                                                  await billingProvider.saveHoldBillDetails(
                                                    order: Order(
                                                      id: billNo,
                                                      createdTs: formattedDate,
                                                      customerMobile: customerProvider.selectedCustomerMobile,
                                                      customerId: customerProvider.selectedCustomerId,
                                                      customerName: customerProvider.selectedCustomerName,
                                                      customerAddress: customerProvider.customerAddressController.text,
                                                      cashier: billingProvider.cashierNameController.text.trim(),
                                                      paymentMethod: billingProvider.selectBillMethod.toString(),
                                                      paymentId: paymentId,
                                                        splitAmount: billingProvider.upiPayment.text,
                                                      creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                                          ? (billingProvider.creditDays ?? 0)
                                                          : 0,
                                                      products: billingProvider.billingItems,
                                                      orderGrandTotal:
                                                      billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                                                      orderSubTotal:
                                                      billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                                                      receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                                          ? "0.0"
                                                          : double.parse(billingProvider.paymentReceived.text)
                                                          .toStringAsFixed(1),
                                                      payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                                          ? 0.0
                                                          : double.parse(billingProvider.paymentReceived.text)) -
                                                          billingProvider.calculatedGrandTotal())
                                                          .abs())
                                                          .toStringAsFixed(2),
                                                      savings:
                                                      '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                                                      billStatus: 0,
                                                      salesmanId: localData.userId.toString(),
                                                      gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                                                        pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                                                        laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                                                    ),
                                                      context: context
                                                  );

                                                  // ✅ Success message
                                                  Toasts.showToastBar(
                                                    context: context,
                                                    text: 'Bill saved to Hold successfully',
                                                    color: Colors.green,
                                                  );

                                                  // ✅ Reset and clear after Hold
                                                  billingProvider.printAfterChangeButtonControllerHold.reset();
                                                  billingProvider.billingItems.clear();
                                                  billingProvider.quantityControllers.clear();
                                                  billingProvider.notifyListeners();
                                                } else {
                                                  billingProvider.printButtonController.reset();
                                                  Toasts.showToastBar(
                                                    context: context,
                                                    text: 'Bill List is empty',
                                                    color: Colors.red,
                                                  );
                                                }
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primary,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(6),
                                                  side: BorderSide(
                                                    color: Color(0xff0055989),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                minimumSize: const Size(120, 48),
                                              ),
                                              child: MyText(
                                                text: 'Hold Bill',
                                                color: AppColors.secondary,
                                                fontSize: 14,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ElevatedButton(
                                              onPressed: () {
                                                if (billingProvider
                                                    .billingItems.isNotEmpty) {
                                                  billingProvider
                                                      .paymentReceived
                                                      .clear();
                                                  billingProvider.paymentBalance
                                                      .clear();
                                                  showPaymentBalanceDialog(
                                                      context,
                                                      onPressPrint: () {
                                                    if (customerProvider.selectedCustomerId.isEmpty) {
                                                      customerProvider
                                                          .setCustomerDetails(
                                                              customerId:
                                                                  ProjectData
                                                                      .cashId,
                                                              customerName:
                                                                  "Cash",
                                                              customerMobile:
                                                                  "1212121212",
                                                              customerAddress:
                                                                  "Chennai",
                                                              deliveryAddress:
                                                                  "");
                                                    }
                                                    final paymentMap = {
                                                      'UPI': '1',
                                                      'Money Transfer': '2',
                                                      'Cheque': '2',
                                                      'Cash': '2',
                                                      'Credit': '3',
                                                    };
                                                    final selectedMethod = billingProvider.selectBillMethod.toString();
                                                    final paymentId = paymentMap[selectedMethod] ?? '0';
                                                    print("Payment Method: $selectedMethod, Payment ID: $paymentId");
                                                    final billStatus = billingProvider.selectBillMethod.toString() == 'Credit' ? 0 : 1;// default 0 if not found
                                                    if(customerProvider.selectedCustomerId.isEmpty){
                                                      customerProvider.setCustomerDetails(
                                                          customerId: ProjectData.cashId, customerName: customerProvider.selectedCustomerName,
                                                          customerMobile: customerProvider.selectedCustomerMobile,
                                                          customerAddress: customerProvider.customerAddressController.text, deliveryAddress: '');
                                                    }
                                                    billingProvider.placeOrderAndPrintBill(
                                                      context,
                                                      order: Order(
                                                          customerMobile: customerProvider.selectedCustomerMobile,
                                                          customerId: customerProvider.selectedCustomerId,
                                                          customerName: customerProvider.selectedCustomerName,
                                                          customerAddress: customerProvider.customerAddressController.text,
                                                          cashier: billingProvider.cashierNameController.text.trim(),
                                                          paymentMethod: billingProvider.selectBillMethod.toString(),
                                                          //paymentId: billingProvider.selectBillMethod.toString()=="Cash"?'2':'1',
                                                          paymentId: paymentId,
                                                          splitAmount: billingProvider.upiPayment.text,
                                                          creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                                              ? (billingProvider.creditDays ?? 0)
                                                              : 0,

                                                          products: billingProvider.billingItems,
                                                          orderGrandTotal: billingProvider.calculatedGrandTotal().toString(),
                                                          orderSubTotal: billingProvider.calculatedGrandTotal().toString(),
                                                          receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                                                          payBackAmt:(((billingProvider.paymentReceived.text.isEmpty? 0.0:double.parse(billingProvider.paymentReceived.text))
                                                              -billingProvider.calculatedGrandTotal()).abs().toStringAsFixed(2)),
                                                          savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
                                                          billStatus: billStatus,salesmanId: localData.userId.toString(),
                                                          gstAmount:billingProvider.calculateTotalGSTAmount().toString(),
                                                          pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                                                          laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                                                      ),
                                                    );
                                                  },   onPressPrintHold: () async {
                                                    final paymentMap = {
                                                      'UPI': '1',
                                                      'Money Transfer': '2',
                                                      'Cheque': '2',
                                                      'Cash': '2',
                                                      'Credit': '3',
                                                    };
                                                    final selectedMethod = billingProvider.selectBillMethod.toString();
                                                    final paymentId = paymentMap[selectedMethod] ?? '0';

                                                    if (customerProvider.selectedCustomerId.isEmpty) {
                                                      customerProvider.setCustomerDetails(
                                                        customerId: ProjectData.cashId,
                                                        customerName: "",
                                                        customerMobile: "",
                                                        customerAddress: "",
                                                        deliveryAddress: '',
                                                      );
                                                    }

                                                    final now = DateTime.now();
                                                    final billNo = 'BILL${now.millisecondsSinceEpoch % 10000}';
                                                    final formattedDate = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';

                                                    await billingProvider.saveHoldBillDetails(
                                                      order: Order(
                                                        id: billNo,                  // ✅ Bill No
                                                        createdTs: formattedDate,    // ✅ Date
                                                        customerMobile: customerProvider.selectedCustomerMobile,
                                                        customerId: customerProvider.selectedCustomerId,
                                                        customerName: customerProvider.selectedCustomerName,
                                                        customerAddress: customerProvider.customerAddressController.text,
                                                        cashier: billingProvider.cashierNameController.text.trim(),
                                                        paymentMethod: billingProvider.selectBillMethod.toString(),
                                                        paymentId: paymentId,
                                                          splitAmount: billingProvider.upiPayment.text,
                                                        creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                                            ? (billingProvider.creditDays ?? 0)
                                                            : 0,
                                                        products: billingProvider.billingItems,
                                                        orderGrandTotal: billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                                                        orderSubTotal: billingProvider.calculatedGrandTotal().toStringAsFixed(2),
                                                        receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                                            ? "0.0"
                                                            : double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                                                        payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                                            ? 0.0
                                                            : double.parse(billingProvider.paymentReceived.text)) -
                                                            billingProvider.calculatedGrandTotal())
                                                            .abs())
                                                            .toStringAsFixed(2),
                                                        savings: '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                                                        billStatus: 0,
                                                        salesmanId: localData.userId.toString(),
                                                        gstAmount:billingProvider.getGstAmount().toString(),
                                                          pouchAmount:" ${billingProvider.getOnlyPouchAmount()}",
                                                          laminationAmount:" ${billingProvider.getOnlyLaminationAmount()}"
                                                      ),
                                                      context: context
                                                    );

                                                    // ✅ Show confirmation SnackBar / Toast
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text: 'Bill saved to Hold successfully',
                                                      color: Colors.green,
                                                    );

                                                    // ✅ Reset loading button
                                                    billingProvider.printAfterChangeButtonControllerHold.reset();

                                                    // ✅ Go back to main billing screen
                                                    Navigator.pop(context, true);
                                                  },);
                                                } else {
                                                  billingProvider
                                                      .printButtonController
                                                      .reset();
                                                  Toasts.showToastBar(
                                                      context: context,
                                                      text:
                                                          'Bill List is empty',
                                                      color: Colors.red);
                                                }
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  side: BorderSide(
                                                    color: Color(0xff0055989),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                minimumSize:
                                                    const Size(120, 48),
                                              ),
                                              child: MyText(
                                                text: 'Print Bill',
                                                color: AppColors.secondary,
                                                fontSize: 14,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                10.height,

                                ///  Billing Table :
                                billingProvider.billingItems.isEmpty
                                    ? SizedBox(
                                        width: 200,
                                        child: Column(
                                          children: [
                                            ScreenWidgets.emptyAlert(context,
                                                image:
                                                    'assets/images/noproduct.svg',
                                                text: 'No Product Found'),
                                          ],
                                        ),
                                      )
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(0),
                                        child: Container(
                                          width: screenWidth * 0.98,
                                          height: 420,
                                          decoration: BoxDecoration(
                                            color: Color(0xffF3F3F2),
                                            borderRadius:
                                                BorderRadius.circular(0),
                                            // border: Border.all(
                                            //   color: Color(0xfff3f3f2),
                                            //   width: 2.0,
                                            // ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey.withOpacity(
                                                    0.8), // darker shadow
                                                spreadRadius:
                                                    0, // no side spread
                                                blurRadius:
                                                    12, // softer & bigger shadow
                                                offset: const Offset(0,
                                                    8), // more downward distance
                                              ),
                                            ],
                                          ),
                                          child: Container(
                                            width: screenWidth * 0.98,
                                            color: Color(0xffF3F3F2),
                                            height: 420,
                                            child: Column(
                                              children: [
                                                Container(
                                                  color:
                                                      const Color(0xffF3F3F2),
                                                  //padding: const EdgeInsets.symmetric(vertical: 12),
                                                  child: Column(
                                                    children: [
                                                      Container(
                                                        width:
                                                            screenWidth * 0.98,
                                                        height: 60,
                                                        color:
                                                            AppColors.primary,
                                                        child: Row(
                                                          children: const [
                                                            SizedBox(
                                                                width: 100,
                                                                child: Center(
                                                                    child: Text(
                                                                        "Change\nName",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            SizedBox(
                                                                width: 60,
                                                                child: Center(
                                                                    child: Text(
                                                                        "S.No",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                flex: 2,
                                                                child: Center(
                                                                    child: Text(
                                                                        "Product",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "Variation",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "Quantity",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "Available Stock",
                                                                        style: TextStyle(
                                                                            color:
                                                                            Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "GST",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "MRP",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "Our Price",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "Discount",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "SubTotal",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                            VerticalDivider(),
                                                            Expanded(
                                                                child: Center(
                                                                    child: Text(
                                                                        "Remove",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)))),
                                                          ],
                                                        ),
                                                      ),
                                                      Container(
                                                        height: 355,
                                                        color: const Color(
                                                            0xffF0F9FF),
                                                        child: ListView.builder(
                                                          controller:
                                                              scrollController,
                                                          shrinkWrap: true,
                                                          physics:
                                                              const AlwaysScrollableScrollPhysics(),
                                                          itemCount:
                                                              billingProvider
                                                                  .billingItems
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            final billProduct =
                                                                billingProvider
                                                                        .billingItems[
                                                                    index];
                                                            final productData = billingProvider.productsList.firstWhere(
                                                                  (p) => p.id == billProduct.product.id,
                                                              orElse: () => billProduct.product,
                                                            );
                                                            return Container(
                                                              height: 60,
                                                              color: index %
                                                                          2 ==
                                                                      0
                                                                  ? Colors.white
                                                                  : const Color(
                                                                      0xffD9EEFF),
                                                              //padding: const EdgeInsets.symmetric(vertical: 10),
                                                              child: Row(
                                                                children: [
                                                                  SizedBox(
                                                                    width: 100,
                                                                    child:
                                                                        Center(
                                                                      child: IconButton(
                                                                          icon: SvgPicture.asset(
                                                                            "assets/images/edit.svg",
                                                                            width:
                                                                                20,
                                                                            height:
                                                                                20,
                                                                          ),
                                                                          tooltip: 'Edit Product Name',
                                                                          onPressed: () {
                                                                            if (billProduct.product.pTitle.toString().isNotEmpty) {
                                                                              billProduct.proController.clear();
                                                                              billProduct.proFocusNode.requestFocus();

                                                                              customerProvider.showInputDialog(
                                                                                context: context,
                                                                                width: screenWidth * 0.20,
                                                                                height: screenHeight * 0.07,
                                                                                controller: billProduct.proController,
                                                                                focus: billProduct.proFocusNode,
                                                                                onChanged: () {
                                                                                  final text = billProduct.proController.text;
                                                                                  if (text.isNotEmpty) {
                                                                                    setState(() {
                                                                                      // Keep original product name and append new
                                                                                      billProduct.product.pTitle = "${billProduct.product.pTitle}/$text";
                                                                                    });
                                                                                    Navigator.of(context).pop();
                                                                                  } else {
                                                                                    Toasts.showToastBar(
                                                                                      context: context,
                                                                                      text: 'Please Fill Product Name',
                                                                                    );
                                                                                  }
                                                                                },
                                                                                onSubmitted: (_) {
                                                                                  final text = billProduct.proController.text;
                                                                                  if (text.isNotEmpty) {
                                                                                    setState(() {
                                                                                      billProduct.product.pTitle = "${billProduct.product.pTitle}/$text";
                                                                                    });
                                                                                  }
                                                                                  Navigator.pop(context);
                                                                                },
                                                                              );
                                                                            } else {
                                                                              Toasts.showToastBar(
                                                                                context: context,
                                                                                text: 'Please Select Product Name',
                                                                              );
                                                                            }
                                                                          }),
                                                                    ),
                                                                  ),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  SizedBox(
                                                                      width: 60,
                                                                      child: Center(
                                                                          child: Text(
                                                                        "${index + 1}",
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                      ))),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                      flex: 2,
                                                                      child:
                                                                          Center(
                                                                        child:
                                                                            Text(
                                                                          billProduct.product.isLoose == '1'
                                                                              ? "${billProduct.product.pTitle}"
                                                                              // : "${billProduct.product.pTitle} ${billProduct.product.pVariation ?? ""}${billProduct.product.unit ?? ""}",
                                                                              : "${billProduct.product.pTitle ?? " "}",
                                                                          textAlign:
                                                                              TextAlign.center,
                                                                        ),
                                                                      )),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(

                                                                    child: billProduct.product.isLoose ==
                                                                            '1'
                                                                        ? (billProduct.variationUnit == null ||
                                                                                billProduct.variation == null ||
                                                                                billProduct.variationUnit.isEmpty)
                                                                            ? const SizedBox.shrink() // null or empty -> show nothing
                                                                            : Center(
                                                                                child: Text(
                                                                                  billProduct.variationUnit ?? "",
                                                                                ),
                                                                              )
                                                                        : (billProduct.variationUnit == null || billProduct.variation == null || billProduct.variationUnit.isEmpty)
                                                                            ? const SizedBox.shrink() // null or empty -> show nothing
                                                                            : Center(
                                                                                child: Text(billProduct.variationUnit),
                                                                              ),
                                                                  ),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                      child: billProduct.product.isLoose ==
                                                                              '0'
                                                                          ? SizedBox(
                                                                              height: 40,
                                                                              child: TextFormField(
                                                                                  controller: billingProvider.quantityControllers[index] ??
                                                                                      TextEditingController(
                                                                                        text: "${billProduct.quantity}",
                                                                                      ),
                                                                                  decoration: const InputDecoration(
                                                                                    border: InputBorder.none,
                                                                                    isDense: true,
                                                                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                                  ),
                                                                                  textAlign: TextAlign.center,
                                                                                  keyboardType: TextInputType.number,
                                                                                  inputFormatters: [
                                                                                    LengthLimitingTextInputFormatter(3),
                                                                                    FilteringTextInputFormatter.allow(RegExp("[0-9]"))
                                                                                  ],
                                                                                  // onFieldSubmitted: (value){
                                                                                  //   if(value=="0"){
                                                                                  //     Toasts.showToastBar(
                                                                                  //       context: context,
                                                                                  //       text: "Please enter valid quantity",
                                                                                  //       color: Colors.red,
                                                                                  //     );
                                                                                  //   }
                                                                                  //   else{
                                                                                  //     billingProvider.updateBillingItem(
                                                                                  //       index,
                                                                                  //       isLoose: '0',
                                                                                  //       quantity: int.tryParse(value) ?? billProduct.quantity,
                                                                                  //     );
                                                                                  //   }
                                                                                  // },
                                                                                  onChanged: (value) {
                                                                                    if (value == "0" || value.isEmpty) {
                                                                                      Toasts.showToastBar(
                                                                                        context: context,
                                                                                        text: "Please enter valid quantity",
                                                                                        color: Colors.red,
                                                                                      );
                                                                                      return;
                                                                                    }

                                                                                    final selectedProduct = billProduct.product;

                                                                                    if (selectedProduct.stockQty == null) {
                                                                                      Toasts.showToastBar(
                                                                                        context: context,
                                                                                        text: "No product selected or stock missing",
                                                                                        color: Colors.red,
                                                                                      );
                                                                                      return;
                                                                                    }

                                                                                    int stockQty = int.tryParse(selectedProduct.stockQty.toString()) ?? 0;
                                                                                    int enteredQty = int.tryParse(value) ?? billProduct.quantity ?? 0;

                                                                                    if (enteredQty > stockQty) {
                                                                                      Toasts.showToastBar(
                                                                                        context: context,
                                                                                        text: "Entered quantity is more than the available stock ($stockQty).",
                                                                                        color: Colors.red,
                                                                                      );
                                                                                    } else {
                                                                                      billingProvider.updateBillingItem(
                                                                                        index,
                                                                                        isLoose: '0',
                                                                                        quantity: enteredQty,
                                                                                      );
                                                                                    }
                                                                                  }),
                                                                            )
                                                                          : SizedBox(
                                                                              height: 40,
                                                                              child: TextFormField(
                                                                                controller: TextEditingController(
                                                                                  text: "${billProduct.variation / 1000}",
                                                                                ),
                                                                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                                                                inputFormatters: [
                                                                                  LengthLimitingTextInputFormatter(3),
                                                                                  FilteringTextInputFormatter.allow(RegExp("[0-9 .]"))
                                                                                ],
                                                                                onChanged: (value) {
                                                                                  // optional: validation / preview only
                                                                                },
                                                                                textAlign: TextAlign.center,
                                                                                decoration: const InputDecoration(
                                                                                  border: InputBorder.none, // Removes underline
                                                                                  isDense: true, // Reduces padding
                                                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                                ),
                                                                                onFieldSubmitted: (value) {
                                                                                  final parsed = double.tryParse(value);
                                                                                  if (parsed != null && parsed > 0) {
                                                                                    billingProvider.updateBillingItem(
                                                                                      index,
                                                                                      isLoose: '1',
                                                                                      variation: parsed * 1000, // store in grams
                                                                                    );
                                                                                  } else {
                                                                                    Toasts.showToastBar(
                                                                                      context: context,
                                                                                      text: 'Please enter valid weight',
                                                                                    );
                                                                                  }
                                                                                },
                                                                              ),
                                                                              // child: TextFormField(
                                                                              //   controller: TextEditingController(
                                                                              //     text: "${billProduct.variation / 1000}",
                                                                              //   ),
                                                                              //   onChanged: (value) {
                                                                              //     billingProvider.updateBillingItem(
                                                                              //       index,
                                                                              //       isLoose: '1',
                                                                              //       variation: double.tryParse(value) ?? billProduct.variation * 1000,
                                                                              //     );
                                                                              //   },
                                                                              // ),
                                                                            )
                                                                      //   : Align(
                                                                      // alignment: Alignment.center,
                                                                      //     child: Text(
                                                                      //         "${billProduct.quantity}"),
                                                                      //   ),
                                                                      ),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                    flex: 1,
                                                                    child: _buildCell(
                                                                      "${productData.qtyLeft ?? 0}",
                                                                    ),
                                                                  ),

                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Align(
                                                                      alignment:
                                                                          Alignment
                                                                              .center,
                                                                      child: Text(
                                                                          "${billProduct.sgst}%"),
                                                                    ),
                                                                  ),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Align(
                                                                      alignment:
                                                                          Alignment
                                                                              .centerRight,
                                                                      child:
                                                                          Text(
                                                                        TextFormat.formattedAmount(
                                                                            billProduct.mrpPerProduct()),
                                                                        textAlign:
                                                                            TextAlign.end,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child: Text(billProduct.product.isLoose ==
                                                                            '1'
                                                                        ? TextFormat.formattedAmount(billProduct
                                                                            .calculateOutPrice())
                                                                        : TextFormat.formattedAmount(
                                                                            billProduct.calculateOutPrice())),
                                                                  )),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child: Text(billProduct
                                                                        .calculateDiscount()
                                                                        .toStringAsFixed(
                                                                            2)),
                                                                  )),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child: Text(
                                                                        TextFormat
                                                                            .formattedAmount(
                                                                      billProduct
                                                                          .calculateSubtotal(),
                                                                    )),
                                                                  )),
                                                                  VerticalDivider(
                                                                    color: Color(
                                                                        0xff9E9E9E),
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Center(
                                                                      child:
                                                                          IconButton(
                                                                        tooltip:
                                                                            'Delete ${billProduct.product.isLoose == '1' ? "${billProduct.product.pTitle} ${billProduct.variation / 1000}kg" : "${billProduct.product.pTitle} ${billProduct.variationUnit}"}',
                                                                        icon: SvgPicture
                                                                            .asset(
                                                                          "assets/images/delete.svg",
                                                                          width:
                                                                              20,
                                                                          height:
                                                                              20,
                                                                        ),
                                                                        // onPressed: () =>
                                                                        //     billingProvider.removeBillingItem(
                                                                        //         index:
                                                                        //             index),
                                                                        onPressed:
                                                                            () {
                                                                          String itemName = billProduct.product.isLoose == '1'
                                                                              ? "${billProduct.product.pTitle}"
                                                                                  "${(billProduct.variation != null && billProduct.variation != 0) ? " ${billProduct.variation / 1000}kg" : ""}"
                                                                              : "${billProduct.product.pTitle}"
                                                                                  "${(billProduct.variationUnit != null && billProduct.variationUnit.isNotEmpty && billProduct.variationUnit.toLowerCase() != "null") ? " ${billProduct.variationUnit}" : ""}";

                                                                          showDialog(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (BuildContext context) {
                                                                              return AlertDialog(
                                                                                backgroundColor: Colors.white,
                                                                                contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                                                                                shape: RoundedRectangleBorder(
                                                                                  borderRadius: BorderRadius.circular(8),
                                                                                ),
                                                                                content: Column(
                                                                                  mainAxisSize: MainAxisSize.min,
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Text(
                                                                                      "Are you sure you want to delete $itemName?",
                                                                                      style: const TextStyle(
                                                                                        fontSize: 17,
                                                                                        fontWeight: FontWeight.bold,
                                                                                        color: AppColors.primary,
                                                                                      ),
                                                                                    ),
                                                                                    const SizedBox(height: 20),
                                                                                    Row(
                                                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                                                      children: [
                                                                                        ElevatedButton(
                                                                                          onPressed: () {
                                                                                            Navigator.pop(context);
                                                                                          },
                                                                                          style: ElevatedButton.styleFrom(
                                                                                            backgroundColor: Colors.grey.shade200,
                                                                                            side: BorderSide(color: AppColors.secondary),
                                                                                            shape: RoundedRectangleBorder(
                                                                                              borderRadius: BorderRadius.circular(5),
                                                                                            ),
                                                                                          ),
                                                                                          child: const Text(
                                                                                            "No",
                                                                                            style: TextStyle(
                                                                                              color: AppColors.primary,
                                                                                              fontSize: 14,
                                                                                              fontWeight: FontWeight.bold,
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        const SizedBox(width: 10),
                                                                                        ElevatedButton(
                                                                                          onPressed: () {
                                                                                            billingProvider.removeBillingItem(index: index);
                                                                                            Navigator.pop(context);
                                                                                          },
                                                                                          style: ElevatedButton.styleFrom(
                                                                                            backgroundColor: AppColors.primary,
                                                                                            side: BorderSide(color: AppColors.secondary),
                                                                                            shape: RoundedRectangleBorder(
                                                                                              borderRadius: BorderRadius.circular(5),
                                                                                            ),
                                                                                          ),
                                                                                          child: const Text(
                                                                                            "Yes",
                                                                                            style: TextStyle(
                                                                                              color: Colors.white,
                                                                                              fontSize: 14,
                                                                                              fontWeight: FontWeight.bold,
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              );
                                                                            },
                                                                          );
                                                                        },
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                screenHeight >= 700
                                    ? 0.height
                                    : billingProvider.isLoading
                                        ? 0.height
                                        : SizedBox(
                                            height: 180,
                                            width: screenWidth,
                                            child: Column(
                                              children: [
                                                Container(
                                                    color: Colors.white,
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 20,
                                                            left: 12,
                                                            right: 12,
                                                            bottom: 0),
                                                    height: 90,
                                                    width: screenWidth,
                                                    child: DataTable(
                                                      headingRowHeight:
                                                          40, // Height for header
                                                      dataRowHeight:
                                                          40, // Height for data
                                                      headingTextStyle:
                                                          const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 14,
                                                      ),
                                                      border: const TableBorder(
                                                        // left: BorderSide(width: 1, color: Color(0xff9E9E9E)),
                                                        // right: BorderSide(width: 1, color: Color(0xff9E9E9E)),
                                                        verticalInside:
                                                            BorderSide(
                                                                width: 1,
                                                                color: Color(
                                                                    0xff9E9E9E)),
                                                        top: BorderSide.none,
                                                        bottom: BorderSide.none,
                                                        horizontalInside:
                                                            BorderSide.none,
                                                      ),
                                                      headingRowColor:
                                                          MaterialStateProperty
                                                              .resolveWith(
                                                        (states) =>
                                                            Color(0xff0078D7),
                                                      ),
                                                      columns: const [
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'Items',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'Qty',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'Subtotal',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'Discount',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'SGST',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'CGST',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'GST',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataColumn(
                                                          label: Expanded(
                                                            child: Center(
                                                              child: Text(
                                                                'Grand Total',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],

                                                      rows: [
                                                        DataRow(
                                                          cells: [
                                                            DataCell(Center(
                                                              child: Text(
                                                                  billingProvider
                                                                      .calculatedTotalProducts()
                                                                      .toString()),
                                                            )),
                                                            DataCell(Center(
                                                              child: Text(
                                                                  billingProvider
                                                                      .calculatedTotalQuantity()
                                                                      .toString()),
                                                            )),
                                                            DataCell(Center(
                                                              child: MyText(
                                                                  text: billingProvider
                                                                      .calculatedMrpSubtotal()
                                                                      .toString()),
                                                            )),
                                                            DataCell(Center(
                                                              child: Text(
                                                                  billingProvider
                                                                      .calculateTotalDiscount()
                                                                      .toString()),
                                                            )),
                                                            DataCell(Center(
                                                                child: Text(
                                                                    '${billingProvider.calculateTotalSGST()}%'))),
                                                            DataCell(Center(
                                                                child: Text(
                                                                    '${billingProvider.calculateTotalCGST()}%'))),
                                                            DataCell(Center(
                                                                child: Text(
                                                                    '${billingProvider.calculateTotalGST()}%'))),
                                                            DataCell(Center(
                                                              child: Text(TextFormat
                                                                  .formattedAmount(
                                                                      billingProvider
                                                                          .calculatedGrandTotal())),
                                                            )),
                                                          ],
                                                        ),
                                                      ],
                                                    )),
                                                Container(
                                                  height: 90,
                                                  width: screenWidth,
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 10,
                                                          left: 12,
                                                          right: 12,
                                                          bottom: 0),
                                                  decoration: BoxDecoration(
                                                    border: const Border(
                                                      left: BorderSide(
                                                          color: Colors.black,
                                                          width:
                                                              1), // Outer left border
                                                      right: BorderSide(
                                                          color: Colors.black,
                                                          width:
                                                              1), // Outer right border
                                                    ),
                                                  ),
                                                  child: DataTable(
                                                    headingRowHeight: 40,
                                                    dataRowHeight: 40,
                                                    dividerThickness:
                                                        0, // No horizontal dividers
                                                    headingTextStyle:
                                                        const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                    border: const TableBorder(
                                                      verticalInside: BorderSide(
                                                          color:
                                                              Color(0xff9E9E9E),
                                                          width:
                                                              1), // Column dividers
                                                      // left: BorderSide(color: Colors.black, width: 1),   // Left border
                                                      // right: BorderSide(color: Colors.black, width: 1),  // Right border
                                                    ),
                                                    headingRowColor:
                                                        MaterialStateProperty
                                                            .resolveWith(
                                                      (states) =>
                                                          Color(0xffD9EEFF),
                                                    ),
                                                    columns: const [
                                                      DataColumn(
                                                        label: Expanded(
                                                          child: Center(
                                                            child: Text(
                                                              'Loading Charge',
                                                              style: TextStyle(
                                                                  color: Color(
                                                                      0xff0078D7)),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataColumn(
                                                        label: Expanded(
                                                          child: Center(
                                                            child: Text(
                                                              'Cutting Charge',
                                                              style: TextStyle(
                                                                  color: Color(
                                                                      0xff0078D7)),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataColumn(
                                                        label: Expanded(
                                                          child: Center(
                                                            child: Text(
                                                              'Freight Charge',
                                                              style: TextStyle(
                                                                  color: Color(
                                                                      0xff0078D7)),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],

                                                    rows: [
                                                      DataRow(
                                                        cells: [
                                                          DataCell(Center(
                                                            child: TextField(
                                                              controller:
                                                                  billingProvider
                                                                      .loadingCharge,
                                                              focusNode:
                                                                  billingProvider
                                                                      .loadingChargeFocusNode,
                                                              onSubmitted: (_) {
                                                                billingProvider
                                                                    .updateFooterButtons();
                                                                billingProvider
                                                                    .cuttingChargeFocusNode
                                                                    .requestFocus();
                                                              },
                                                              onChanged:
                                                                  (value) {
                                                                billingProvider
                                                                    .updateFooterButtons();
                                                              },
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: GoogleFonts
                                                                  .lato(
                                                                      fontSize:
                                                                          15),
                                                              decoration: const InputDecoration(
                                                                  border:
                                                                      InputBorder
                                                                          .none,
                                                                  contentPadding:
                                                                      EdgeInsets
                                                                          .fromLTRB(
                                                                              0,
                                                                              0,
                                                                              0,
                                                                              5)),
                                                            ),
                                                          )),
                                                          DataCell(Center(
                                                            child: TextField(
                                                              controller:
                                                                  billingProvider
                                                                      .cuttingCharge,
                                                              focusNode:
                                                                  billingProvider
                                                                      .cuttingChargeFocusNode,
                                                              onChanged:
                                                                  (value) {
                                                                billingProvider
                                                                    .updateFooterButtons();
                                                              },
                                                              onSubmitted: (_) {
                                                                billingProvider
                                                                    .updateFooterButtons();
                                                                billingProvider
                                                                    .freightChargeFocusNode
                                                                    .requestFocus();
                                                              },
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: GoogleFonts
                                                                  .lato(
                                                                      fontSize:
                                                                          15),
                                                              decoration: const InputDecoration(
                                                                  border:
                                                                      InputBorder
                                                                          .none,
                                                                  contentPadding:
                                                                      EdgeInsets
                                                                          .fromLTRB(
                                                                              0,
                                                                              0,
                                                                              0,
                                                                              5)),
                                                            ),
                                                          )),
                                                          DataCell(Center(
                                                            child: TextField(
                                                              controller:
                                                                  billingProvider
                                                                      .freightCharge,
                                                              focusNode:
                                                                  billingProvider
                                                                      .freightChargeFocusNode,
                                                              onChanged:
                                                                  (value) {
                                                                billingProvider
                                                                    .updateFooterButtons();
                                                              },
                                                              onSubmitted: (_) {
                                                                billingProvider
                                                                    .updateFooterButtons();
                                                              },
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: GoogleFonts
                                                                  .lato(
                                                                      fontSize:
                                                                          15),
                                                              decoration: const InputDecoration(
                                                                  border:
                                                                      InputBorder
                                                                          .none,
                                                                  contentPadding:
                                                                      EdgeInsets
                                                                          .fromLTRB(
                                                                              0,
                                                                              0,
                                                                              0,
                                                                              5)),
                                                            ),
                                                          )),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                              ],
                            ),
                          ),
                  ),
                  bottomNavigationBar: screenHeight <= 700
                      ? 0.height
                      : billingProvider.isLoading
                          ? 0.height
                          : SizedBox(
                              height: 180,
                              width: screenWidth,
                              child: Column(
                                children: [
                                  Container(
                                      color: Colors.white,
                                      padding: const EdgeInsets.only(
                                          top: 20,
                                          left: 12,
                                          right: 12,
                                          bottom: 0),
                                      height: 90,
                                      width: screenWidth,
                                      child: DataTable(
                                        headingRowHeight:
                                            40, // Height for header
                                        dataRowHeight: 40, // Height for data
                                        headingTextStyle: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        border: const TableBorder(
                                          // left: BorderSide(width: 1, color: Color(0xff9E9E9E)),
                                          // right: BorderSide(width: 1, color: Color(0xff9E9E9E)),
                                          verticalInside: BorderSide(
                                              width: 1,
                                              color: Color(0xff9E9E9E)),
                                          top: BorderSide.none,
                                          bottom: BorderSide.none,
                                          horizontalInside: BorderSide.none,
                                        ),
                                        headingRowColor:
                                            MaterialStateProperty.resolveWith(
                                          (states) => Color(0xff0078D7),
                                        ),
                                        columns: const [
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'Items',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'Qty',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'Subtotal',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'Discount',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'SGST',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'CGST',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'GST',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Expanded(
                                              child: Center(
                                                child: Text(
                                                  'Grand Total',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],

                                        rows: [
                                          DataRow(
                                            cells: [
                                              DataCell(Center(
                                                child: Text(billingProvider
                                                    .calculatedTotalProducts()
                                                    .toString()),
                                              )),
                                              DataCell(Center(
                                                child: Text(billingProvider
                                                    .calculatedTotalQuantity()
                                                    .toString()),
                                              )),
                                              DataCell(Center(
                                                child: MyText(
                                                    text: billingProvider
                                                        .calculatedMrpSubtotal()
                                                        .toString()),
                                              )),
                                              DataCell(Center(
                                                child: Text(billingProvider
                                                    .calculateTotalDiscount()
                                                    .toString()),
                                              )),
                                              DataCell(Center(
                                                  child: Text(
                                                      '${billingProvider.calculateTotalSGST()}%'))),
                                              DataCell(Center(
                                                  child: Text(
                                                      '${billingProvider.calculateTotalCGST()}%'))),
                                              DataCell(Center(
                                                  child: Text(
                                                      '${billingProvider.calculateTotalGST()}%'))),
                                              DataCell(Center(
                                                child: Text(
                                                    TextFormat.formattedAmount(
                                                        billingProvider
                                                            .calculatedGrandTotal())),
                                              )),
                                            ],
                                          ),
                                        ],
                                      )),
                                  Container(
                                    height: 90,
                                    width: screenWidth,
                                    padding: const EdgeInsets.only(
                                        top: 10,
                                        left: 12,
                                        right: 12,
                                        bottom: 0),
                                    decoration: BoxDecoration(
                                      border: const Border(
                                        left: BorderSide(
                                            color: Colors.black,
                                            width: 1), // Outer left border
                                        right: BorderSide(
                                            color: Colors.black,
                                            width: 1), // Outer right border
                                      ),
                                    ),
                                    child: DataTable(
                                      headingRowHeight: 40,
                                      dataRowHeight: 40,
                                      dividerThickness:
                                          0, // No horizontal dividers
                                      headingTextStyle: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      border: const TableBorder(
                                        verticalInside: BorderSide(
                                            color: Color(0xff9E9E9E),
                                            width: 1), // Column dividers
                                        // left: BorderSide(color: Colors.black, width: 1),   // Left border
                                        // right: BorderSide(color: Colors.black, width: 1),  // Right border
                                      ),
                                      headingRowColor:
                                          MaterialStateProperty.resolveWith(
                                        (states) => Color(0xffD9EEFF),
                                      ),
                                      columns: const [
                                        DataColumn(
                                          label: Expanded(
                                            child: Center(
                                              child: Text(
                                                'Loading Charge',
                                                style: TextStyle(
                                                    color: Color(0xff0078D7)),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Expanded(
                                            child: Center(
                                              child: Text(
                                                'Cutting Charge',
                                                style: TextStyle(
                                                    color: Color(0xff0078D7)),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Expanded(
                                            child: Center(
                                              child: Text(
                                                'Freight Charge',
                                                style: TextStyle(
                                                    color: Color(0xff0078D7)),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],

                                      rows: [
                                        DataRow(
                                          cells: [
                                            DataCell(Center(
                                              child: TextField(
                                                controller: billingProvider
                                                    .loadingCharge,
                                                focusNode: billingProvider
                                                    .loadingChargeFocusNode,
                                                onSubmitted: (_) {
                                                  billingProvider
                                                      .updateFooterButtons();
                                                  billingProvider
                                                      .cuttingChargeFocusNode
                                                      .requestFocus();
                                                },
                                                onChanged: (value) {
                                                  billingProvider
                                                      .updateFooterButtons();
                                                },
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.lato(
                                                    fontSize: 15),
                                                decoration:
                                                    const InputDecoration(
                                                        border:
                                                            InputBorder.none,
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                0, 0, 0, 5)),
                                              ),
                                            )),
                                            DataCell(Center(
                                              child: TextField(
                                                controller: billingProvider
                                                    .cuttingCharge,
                                                focusNode: billingProvider
                                                    .cuttingChargeFocusNode,
                                                onChanged: (value) {
                                                  billingProvider
                                                      .updateFooterButtons();
                                                },
                                                onSubmitted: (_) {
                                                  billingProvider
                                                      .updateFooterButtons();
                                                  billingProvider
                                                      .freightChargeFocusNode
                                                      .requestFocus();
                                                },
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.lato(
                                                    fontSize: 15),
                                                decoration:
                                                    const InputDecoration(
                                                        border:
                                                            InputBorder.none,
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                0, 0, 0, 5)),
                                              ),
                                            )),
                                            DataCell(Center(
                                              child: TextField(
                                                controller: billingProvider
                                                    .freightCharge,
                                                focusNode: billingProvider
                                                    .freightChargeFocusNode,
                                                onChanged: (value) {
                                                  billingProvider
                                                      .updateFooterButtons();
                                                },
                                                onSubmitted: (_) {
                                                  billingProvider
                                                      .updateFooterButtons();
                                                },
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.lato(
                                                    fontSize: 15),
                                                decoration:
                                                    const InputDecoration(
                                                        border:
                                                            InputBorder.none,
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                0, 0, 0, 5)),
                                              ),
                                            )),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                ),
              ),
            ),
          ));
    });
  }

  Future<void> showPaymentBalanceDialog(
    BuildContext context, {
    required void Function() onPressPrint,
    required void Function() onPressPrintHold
  }) async {
    final FocusNode amountFocusNode = FocusNode();
    final billingProvider =
        Provider.of<BillingProvider>(context, listen: false);
    billingProvider.paymentReceived.addListener(() {
      billingProvider.calculatePaymentBalance();
    });
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          amountFocusNode.requestFocus();
        });

        return StatefulBuilder(
          builder: (context, setState) {
            return Consumer<BillingProvider>(
                builder: (context, billingProvider, _) {
              return AlertDialog(
                backgroundColor: Colors.white,
                titlePadding: EdgeInsets.zero,
                title: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                      // bottomLeft and bottomRight will be zero by default, so no radius
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      MyText(
                        text: 'Print Bill',
                        fontSize: TextFormat.responsiveFontSize(context, 20),
                        fontWeight: FontWeight.bold,
                        textAlign: TextAlign.center,
                        color: Colors.white,
                      ),
                      400.width,
                      IconButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          icon: Icon(
                            Icons.clear,
                            color: Colors.white,
                          ))
                    ],
                  ),
                ),
                // icon: InkWell(onTap: (){
                //   Navigator.of(context).pop();
                // }, child: const Icon(Icons.clear,color: Colors.red,)),
                // iconPadding: const EdgeInsets.fromLTRB(400, 0, 1, 1),
                content: Container(
                  color: Colors.white,
                  alignment: Alignment.centerLeft,
                  height: MediaQuery.of(context).size.height * 0.47,
                  child: SingleChildScrollView(
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Display Total Amount
                        Align(
                          alignment: Alignment.center,
                          child: RichText(
                            text: TextSpan(
                              text: 'Total Amount : ',
                              style: GoogleFonts.lato(
                                fontSize:
                                    TextFormat.responsiveFontSize(context, 20),
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              children: [
                                TextSpan(
                                  text: TextFormat.formattedAmount(
                                      billingProvider.calculatedGrandTotal()),
                                  style: GoogleFonts.lato(
                                    fontSize: TextFormat.responsiveFontSize(
                                        context, 20),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        20.height,
                        // Payment Received Input
                        Text(
                          "Payment Received",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        10.height,
                        MyTextField(
                          height: null,
                          width: 500,
                          borderRadius: 2,
                          labelText: "Enter amount",
                          enabledBorderColor: Color(0xff9E9E9E),
                          focusNode: amountFocusNode, // attach here
                          autofocus: false,

                          isOptional: true,
                          controller: billingProvider.paymentReceived,
                          inputFormatters: InputFormatters.mobileNumberInput,
                          onEditingComplete: () {
                            // User pressed Enter/Done on keyboard:
                            billingProvider.keyboardListenerFocusNode
                                .requestFocus();
                            onPressPrint(); // Print action call
                            Navigator.of(context)
                                .pop(); // optional dialog close
                          },
                        ),
                        30.height,
                        // Display Balance
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: billingProvider.paymentBalance,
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
                                        : "₹ ${value.text.isEmpty ? "0" : value.text}",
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
                        26.height,
                        const MyText(
                          text: 'Select Payment Method',
                          fontSize: 13,
                        ),
                        8.height,
                        KeyboardListener(
                          focusNode: billingProvider.keyboardListenerFocusNode,
                          onKeyEvent: (KeyEvent event) {
                            final currentIndex = billingProvider.billMethods.indexOf(billingProvider.selectBillMethod ?? "");
                            if (event is KeyDownEvent) {
                              if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                                int next = (currentIndex + 1) % billingProvider.billMethods.length;
                                billingProvider.changeBillMethod(billingProvider.billMethods[next]);
                                billingProvider.billMethodFocusNodes[next].requestFocus();
                              } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                                int prev = (currentIndex - 1 + billingProvider.billMethods.length) % billingProvider.billMethods.length;
                                billingProvider.changeBillMethod(billingProvider.billMethods[prev]);
                                billingProvider.billMethodFocusNodes[prev].requestFocus();
                              } else if (event.logicalKey == LogicalKeyboardKey.enter) {
                                billingProvider.printAfterChangeButtonController.start();
                                onPressPrint;
                              }
                            }
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 🔹 Bill Method Selection
                              Row(
                                children: List.generate(billingProvider.billMethods.length, (index) {
                                  final method = billingProvider.billMethods[index];
                                  return Row(
                                    children: [
                                      Radio<String>(
                                        value: method,
                                        focusNode: billingProvider.billMethodFocusNode,
                                        groupValue: billingProvider.selectBillMethod,
                                        onChanged: (value) {
                                          billingProvider.changeBillMethod(value!);
                                          billingProvider.billMethodFocusNodes[index].requestFocus();
                                        },
                                      ),
                                      MyText(text: method, fontSize: 14),
                                    ],
                                  );
                                }),
                              ),

                              // 🔹 Credit sub-options (with SQUARE checkboxes)
                              if (billingProvider.selectBillMethod == "Credit") ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Checkbox(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                                      value: billingProvider.creditDays == 3,
                                      onChanged: (_) => billingProvider.changeCreditDays(3),
                                    ),
                                    const Text("3 Days"),

                                    Checkbox(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                                      value: billingProvider.creditDays == 7,
                                      onChanged: (_) => billingProvider.changeCreditDays(7),
                                    ),
                                    const Text("7 Days"),

                                    Checkbox(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                                      value: billingProvider.creditDays == 15,
                                      onChanged: (_) => billingProvider.changeCreditDays(15),
                                    ),
                                    const Text("15 Days"),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        10.height,
                        const MyText(
                          text: 'Select Bill Type',
                          fontSize: 13,
                        ),
                        8.height,
                        Row(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize
                                  .min, // prevents row from taking full width
                              children: List.generate(
                                  billingProvider.billTypes.length, (index) {
                                final type = billingProvider.billTypes[index];
                                final bool isSelected =
                                    billingProvider.selectedType == type;
                                return GestureDetector(
                                  onTap: () => billingProvider.selectType(type),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          18, // smaller left/right padding
                                      vertical: 8, // smaller top/bottom padding
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.blue
                                          : Colors.white,
                                      border: Border.all(
                                          color: Colors.grey, width: 1),
                                      borderRadius: BorderRadius.horizontal(
                                        left: index == 0
                                            ? const Radius.circular(6)
                                            : Radius.zero,
                                        right: index ==
                                                billingProvider
                                                        .billTypes.length -
                                                    1
                                            ? const Radius.circular(6)
                                            : Radius.zero,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      type,
                                      style: TextStyle(
                                        fontSize: 13, // smaller text
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            10.width,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                  billingProvider.gst.length, (index) {
                                final type = billingProvider.gst[index];
                                final bool isSelected =
                                    billingProvider.selectedGst == type;
                                return GestureDetector(
                                  onTap: () => billingProvider.selectGst(type),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.blue
                                          : Colors.white,
                                      border: Border.all(
                                          color: Colors.grey, width: 1),
                                      borderRadius: BorderRadius.horizontal(
                                        left: index == 0
                                            ? const Radius.circular(6)
                                            : Radius.zero,
                                        right: index ==
                                                billingProvider.gst.length - 1
                                            ? const Radius.circular(6)
                                            : Radius.zero,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      type,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                        8.height,
                        const MyText(
                          text: 'Select Paper Size',
                          fontSize: 13,
                        ),
                        8.height,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: billingProvider.sizes.map((size) {
                            final bool isSelected =
                                billingProvider.selectedSize == size;
                            return Row(
                              children: [
                                GestureDetector(
                                  onTap: () => billingProvider.selectSize(size),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8), // smaller buttons
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.blue
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.blue
                                            : Colors.grey,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      size,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                    width: 10), // spacing between buttons
                              ],
                            );
                          }).toList(),
                        )
                      ],
                    ),
                  ),
                ),
                actions: [
                  Buttons.loginButton(
                    context: context,
                    loadingButtonController:
                        billingProvider.printAfterChangeButtonController,
                    toolTip: 'Print Bill',
                    height: 45,
                    onPressed: onPressPrint,
                    text: 'Print',
                  ),
                ],
              );
            });
          },
        );
      },
    );
  }

  /// Table Header Widget :
  Widget _buildHeaderCell(String text) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: MyText(
        text: text,
        fontStyle: FontStyle.normal,
        isBold: true,
        textAlign: TextAlign.center,
        color: AppColors.white,
        fontSize: 14,
      ),
    );
  }

  /// Billing Products Widget :
  Widget _buildCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: MyText(
        text: text == "null" ? "" : text,
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Editable Cell :
  Widget _buildEditableCell(
      {required int index,
      required TextEditingController controller,
      required void Function(String) onChanged,
      required List<TextInputFormatter> inputFormatters,
      required void Function()? onEditingComplete}) {
    final bool isEven = index % 2 == 0;

    return MyTextField(
      controller: controller,
      isOptional: true,
      hintText: "",
      labelText: "",
      borderRadius: 5,
      inputFormatters: inputFormatters,
      textAlign: TextAlign.center,
      enabledBorderColor: isEven ? Color(0xffFFFFFF) : Color(0xffD9EEFF),
      focusedBorderColor: isEven ? Color(0xffFFFFFF) : Color(0xffD9EEFF),
      onChanged: onChanged,
      fillColor: isEven ? Color(0xffF5F5F5) : Color(0xffC5E5FF),
      onEditingComplete: onEditingComplete,
    );
  }
}

DataColumn _buildHeader(String text, double width) {
  return DataColumn(
    label: SizedBox(
      width: width,
      child: Center(
        child: Text(
          text,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

DataCell _buildCell(String text, double width, Alignment alignment) {
  return DataCell(
    SizedBox(
      width: width,
      child: Align(
        alignment: alignment,
        child: Text(text),
      ),
    ),
  );
}

/// Product Dropdown (Deprecated) :

// MyDropdownMenu<ProductData>(
//   enableSearch: true,
//   enableFilter: true,
//   menuHeight: 300,
//   controller: TextEditingController(
//     text: billProduct.product.isLoose == '1'
//         ? "${billProduct.productTitle} ${billProduct.variation}g"
//         : "${billProduct.productTitle} ${billProduct.variationUnit}",
//   ),
//   dropdownMenuEntries: billingProvider.productsList.map((product) {
//     return MyDropdownMenuEntry<ProductData>(
//       value: product,
//       label: product.isLoose == '1'
//           ? "${product.pTitle}"
//           : "${product.pTitle} ${product.pVariation}${product.unit}",
//       trailingIcon: Row(
//         children: [
//           MyText(
//             text : product.isLoose == '1'
//                 ? "₹${product.outPrice} (₹${product.pricePerG}/g)"
//                 : "₹${product.outPrice}",
//           ),
//         ],
//       ),
//     );
//   }).toList(),
//   // hintText: "Search product...",
//   onSelected: (selectedProduct) {
//     if (selectedProduct != null) {
//       billingProvider.updateBillingItem(
//         index,
//         isLoose: selectedProduct.isLoose.toString(),
//         variation: selectedProduct.isLoose == '1' ? 1 : 0, // Reset variation for loose
//         quantity: selectedProduct.isLoose == '0' ? 1 : 0,  // Reset quantity for non-loose
//       );
//       billProduct.product = selectedProduct; // Update product
//     }
//   },
// ),
