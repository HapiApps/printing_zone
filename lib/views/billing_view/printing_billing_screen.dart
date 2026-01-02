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
import '../../res/widgets/hint.dart';
import '../create_customer_screen.dart';
import '../orders/hold_order_details.dart';
import '../orders/order_detail_page.dart';

class NextPageIntent extends Intent {
  const NextPageIntent();
}
class ClearBillIntent extends Intent {
  const ClearBillIntent();
}


class AddProductIntent extends Intent {
  const AddProductIntent();
}

class ActivateIntent extends Intent {
  const ActivateIntent();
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
class EscapeIntent extends Intent {
  const EscapeIntent();
}


class NewPrintingBillingScreen extends StatefulWidget {
  const NewPrintingBillingScreen({super.key});

  @override
  State<NewPrintingBillingScreen> createState() => _NewPrintingBillingScreenState();
}

class _NewPrintingBillingScreenState extends State<NewPrintingBillingScreen> {
  int selectedIndex = -1;
  late FocusNode dropdownFocus;


  int selectedColumn = 0;
  final FocusNode fieldFocusNode = FocusNode();
  late FocusNode keyboardFocusNode;
  final TextEditingController dropdownController = TextEditingController();
  final TextEditingController quantityVariationController =
  TextEditingController();
  bool _isPaymentDialogOpen = false;
  BuildContext? _dialogContext;

  ScrollController scrollController = ScrollController();
  void _requestFocus() {
    final item = context.read<BillingProvider>().billingItems[selectedIndex];
    if (selectedColumn >= item.focusOrder.length) {
      selectedColumn = item.focusOrder.length - 1; }
    item.focusOrder[selectedColumn].requestFocus(); }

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
    // _focusNode.requestFocus();
    // _focusNodeSearch.requestFocus();
    keyboardFocusNode = FocusNode();
    dropdownFocus = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      keyboardFocusNode.requestFocus();
    });
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await Provider.of<UserDataProvider>(context, listen: false).initializeUserData(); // Fetch all Products & Stocks
      Provider.of<BillingProvider>(context, listen: false).getProducts(); // Fetch all Products & Stocks
      Provider.of<CustomersProvider>(context, listen: false).getAllCustomers(context); // Fetch all Products & Stocks
      Provider.of<CustomersProvider>(context, listen: false).resetCustomerDetails(); // Reset Customer details
      Provider.of<BillingProvider>(context, listen: false).fetchBill();
      Provider.of<BillingProvider>(context, listen: false).setBillingItems([]);
      final userProvider = Provider.of<UserDataProvider>(context, listen: false);
      userProvider.currentVersion(context);
    }
    );
  }
  void _scrollToIndex() {
    scrollController.animateTo(
      selectedIndex * 60.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeInOut,
    );
  }



  @override
  void dispose() {
    keyboardFocusNode.dispose();
    _focusNodeSearch.dispose();
    fieldFocusNode.dispose();
    dropdownController.dispose();
    dropdownFocus.dispose();
    quantityVariationController.dispose();
    scrollController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final FocusNode dialogFocusNode = FocusNode();
    return Consumer3<UserDataProvider, CustomersProvider, BillingProvider>(
        builder: (context, userDataProvider, customerProvider, billingProvider, _) {
          return Shortcuts(
              shortcuts: <LogicalKeySet, Intent>{
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyP): const ActivateIntent(),//alt +P  (Current Bill)
                LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyP): const ActivateIntent(), //stop
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyB): const NextPageIntent(), //alt + S  (search bill)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyR): const LastBillIntent(),  //alt+ R (Last bill)
                LogicalKeySet(LogicalKeyboardKey.f1): const F1Intent(),
                LogicalKeySet(LogicalKeyboardKey.f2): const F2Intent(),//F2 (Hold Bill)
                LogicalKeySet(LogicalKeyboardKey.f6): const F6Intent(),//F6  (Last bill)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyC): const AddCustomerIntent(),// Alt + C  (Add Customer)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyL): const RefreshIntent(),// Alt + L  (Refresh Page)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyK): const HelpIntent(),// Alt + K (Shortcut key List)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyR): const ReturnIntent(),// Alt + R (Return Quantity)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyH): const HoldIntent(),// Alt + H  (Search Hold bills)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyO): const LogoutIntent(), // Alt + O (Log out Screen)
                LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyP): const AddProductIntent(),// Alt + P  (Add Product)
                LogicalKeySet(LogicalKeyboardKey.f4): const ClearBillIntent(),LogicalKeySet(
                  LogicalKeyboardKey.alt,
                  LogicalKeyboardKey.keyD,
                ): const ClearBillIntent(),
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
                            final billing = Provider.of<BillingProvider>(context, listen: false);
                            double pouchOnlyTotal = billing.getOnlyPouchAmount();
                            double laminationOnlyTotal = billing.getOnlyLaminationAmount();
                            print("Pouch Only Total = $pouchOnlyTotal");// ✔ correct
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
                                  orderGrandTotal: billingProvider.getFinalAmount().toString(),
                                  orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                                  receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                                  payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                      ? 0.0
                                      : double.parse(billingProvider.paymentReceived.text)) -
                                      billingProvider.getFinalAmount())
                                      .abs())
                                      .toStringAsFixed(2),
                                  savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
                                  billStatus: billStatus,
                                  salesmanId: localData.userId.toString(),
                                  gstAmount:billingProvider.getGstAmount().toString(),
                                  pouchAmount:" ${pouchOnlyTotal.toString()}",
                                  laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                            final billing = Provider.of<BillingProvider>(context, listen: false);
                            double pouchOnlyTotal = billing.getOnlyPouchAmount(); // ✔ correct
                            double laminationOnlyTotal = billing.getOnlyLaminationAmount(); // ✔ correct
                            print("Pouch Only Total = $pouchOnlyTotal");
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
                                creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                    ? (billingProvider.creditDays ?? 0)
                                    : 0,
                                products: billingProvider.billingItems,
                                orderGrandTotal: billingProvider.getFinalAmount().toString(),
                                orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                                  splitAmount: billingProvider.upiPayment.text,
                                receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                    ? "0.0"
                                    : double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                                payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                    ? 0.0
                                    : double.parse(billingProvider.paymentReceived.text)) -
                                    billingProvider.getFinalAmount())
                                    .abs())
                                    .toStringAsFixed(2),
                                savings: '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                                billStatus: 0,
                                salesmanId: localData.userId.toString(),
                                gstAmount:billingProvider.getGstAmount().toString(),
                                  pouchAmount:" ${pouchOnlyTotal.toString()}",
                                  laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                            // billingProvider.quantityControllers.clear();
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
                  NextPageIntent: CallbackAction<NextPageIntent>(
                    onInvoke: (intent) {
                      billingProvider.showPasswordDialog(context);
                      return null;
                    },
                  ),
                  ClearBillIntent: CallbackAction<ClearBillIntent>(
                    onInvoke: (intent) {
                      billingProvider.clearBillingData(context);
                      return null;
                    },
                  ),
                  AddProductIntent: CallbackAction<AddProductIntent>(
                    onInvoke: (intent) {
                      billingProvider.showAddProductDialog(context);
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
                          final billing = Provider.of<BillingProvider>(context, listen: false);
                          double pouchOnlyTotal = billing.getOnlyPouchAmount(); // ✔ correct
                          double laminationOnlyTotal = billing.getOnlyLaminationAmount(); // ✔ correct
                          print("Pouch Only Total = $pouchOnlyTotal");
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
                              orderGrandTotal: billingProvider.getFinalAmount().toString(),
                              orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                                receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                              payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                  ? 0.0
                                  : double.parse(billingProvider.paymentReceived.text)) -
                                  billingProvider.getFinalAmount())
                                  .abs())
                                  .toStringAsFixed(2),
                                savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
                                billStatus: billStatus,
                                salesmanId: localData.userId.toString(),
                              gstAmount:billingProvider.getGstAmount().toString(),
                                pouchAmount:" ${pouchOnlyTotal.toString()}",
                                laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                          final billing = Provider.of<BillingProvider>(context, listen: false);
                          double pouchOnlyTotal = billing.getOnlyPouchAmount(); // ✔ correct
                          double laminationOnlyTotal = billing.getOnlyLaminationAmount(); // ✔ correct
                          print("Pouch Only Total = $pouchOnlyTotal");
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
                              orderGrandTotal: billingProvider.getFinalAmount().toString(),
                              orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                              receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                  ? "0.0"
                                  : double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                              payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                  ? 0.0
                                  : double.parse(billingProvider.paymentReceived.text)) -
                                  billingProvider.getFinalAmount())
                                  .abs())
                                  .toStringAsFixed(2),
                              savings: '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                              billStatus: 0,
                              salesmanId: localData.userId.toString(),
                              gstAmount:billingProvider.getGstAmount().toString(),
                                pouchAmount:" ${pouchOnlyTotal.toString()}",
                                laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                          // billingProvider.quantityControllers.clear();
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

                  // F2Intent: CallbackAction<F2Intent>(
                  //   onInvoke: (intent) async {
                  //     print("👉 F2 Pressed");
                  //     {
                  //       if (billingProvider.billingItems.isEmpty) {
                  //         billingProvider.printButtonController.reset();
                  //         Toasts.showToastBar(
                  //           context: context,
                  //           text: 'Bill List is empty',
                  //           color: Colors.red,
                  //         );
                  //         return;
                  //       }
                  //
                  //       // ✅ Directly hold the bill without payment dialog
                  //       final paymentMap = {
                  //         'UPI': '1',
                  //         'Money Transfer': '2',
                  //         'Cheque': '2',
                  //         'Cash': '2',
                  //         'Credit': '3',
                  //       };
                  //       final selectedMethod = billingProvider
                  //           .selectBillMethod ?? "Cash"; // default Cash
                  //       final paymentId = paymentMap[selectedMethod] ?? '0';
                  //
                  //       if (customerProvider.selectedCustomerId.isEmpty) {
                  //         customerProvider.setCustomerDetails(
                  //           customerId: ProjectData.cashId,
                  //           customerName: "",
                  //           customerMobile: "",
                  //           customerAddress: "", deliveryAddress: '',
                  //         );
                  //       }
                  //
                  //       final now = DateTime.now();
                  //       final billNo = 'BILL${now.millisecondsSinceEpoch %
                  //           10000}';
                  //       final formattedDate = '${now.day}/${now.month}/${now
                  //           .year} ${now.hour}:${now.minute}';
                  //       final billing = Provider.of<BillingProvider>(context, listen: false);
                  //       double pouchOnlyTotal = billing.getOnlyPouchAmount(); // ✔ correct
                  //       double laminationOnlyTotal = billing.getOnlyLaminationAmount(); // ✔ correct
                  //       print("Pouch Only Total = $pouchOnlyTotal");
                  //       await billingProvider.saveHoldBillDetails(
                  //         order: Order(
                  //           id: billNo,
                  //           // ✅ Bill No
                  //           createdTs: formattedDate,
                  //           // ✅ Date
                  //           customerMobile: customerProvider
                  //               .selectedCustomerMobile,
                  //           customerId: customerProvider.selectedCustomerId,
                  //           customerName: customerProvider.selectedCustomerName,
                  //           customerAddress: customerProvider
                  //               .customerAddressController.text,
                  //             splitAmount: billingProvider.upiPayment.text,
                  //           cashier: billingProvider.cashierNameController.text
                  //               .trim(),
                  //           paymentMethod: billingProvider.selectBillMethod
                  //               .toString(),
                  //           paymentId: paymentId,
                  //           creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                  //               ? (billingProvider.creditDays ?? 0)
                  //               : 0,
                  //           products: billingProvider.billingItems,
                  //           orderGrandTotal: billingProvider.getFinalAmount().toString(),
                  //           orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                  //           receivedAmt: billingProvider.paymentReceived.text
                  //               .isEmpty
                  //               ? "0.0"
                  //               : double
                  //               .parse(
                  //               billingProvider.paymentReceived.text)
                  //               .toStringAsFixed(1),
                  //           payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                  //               ? 0.0
                  //               : double.parse(billingProvider.paymentReceived.text)) -
                  //               billingProvider.getFinalAmount())
                  //               .abs())
                  //               .toStringAsFixed(2),
                  //           savings: '${billingProvider.billingItems.fold(
                  //               0.0, (t, i) => t + i.calculateDiscount())}',
                  //           billStatus: 0,
                  //           salesmanId: localData.userId.toString(),
                  //           gstAmount:billingProvider.getGstAmount().toString(),
                  //             pouchAmount:" ${pouchOnlyTotal.toString()}",
                  //             laminationAmount:" ${laminationOnlyTotal.toString()}"
                  //         ),
                  //           context: context
                  //       );
                  //
                  //
                  //       Toasts.showToastBar(
                  //         context: context,
                  //         text: 'Bill saved to Hold successfully',
                  //         color: Colors.green,
                  //       );
                  //
                  //       billingProvider.printAfterChangeButtonControllerHold
                  //           .reset();
                  //
                  //       // ✅ Optionally, clear current billing items after hold
                  //       billingProvider.billingItems.clear();
                  //       billingProvider.notifyListeners();
                  //     }
                  //   },   //F6 last bill
                  // ),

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
                        final billing = Provider.of<BillingProvider>(context, listen: false);
                        double pouchOnlyTotal = billing.getOnlyPouchAmount(); // ✔ correct
                        double laminationOnlyTotal = billing.getOnlyLaminationAmount(); // ✔ correct
                        print("Pouch Only Total = $pouchOnlyTotal");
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
                              splitAmount: billingProvider.upiPayment.text,
                            cashier: billingProvider.cashierNameController.text
                                .trim(),
                            paymentMethod: billingProvider.selectBillMethod
                                .toString(),
                            paymentId: paymentId,
                            creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                ? (billingProvider.creditDays ?? 0)
                                : 0,
                            products: billingProvider.billingItems,
                            orderGrandTotal: billingProvider.getFinalAmount().toString(),
                            orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                            receivedAmt: billingProvider.paymentReceived.text
                                .isEmpty
                                ? "0.0"
                                : double
                                .parse(
                                billingProvider.paymentReceived.text)
                                .toStringAsFixed(1),
                            payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                ? 0.0
                                : double.parse(billingProvider.paymentReceived.text)) -
                                billingProvider.getFinalAmount())
                                .abs())
                                .toStringAsFixed(2),
                            savings: '${billingProvider.billingItems.fold(
                                0.0, (t, i) => t + i.calculateDiscount())}',
                            billStatus: 0,
                            salesmanId: localData.userId.toString(),
                            gstAmount:billingProvider.getGstAmount().toString(),
                              pouchAmount:" ${pouchOnlyTotal.toString()}",
                              laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                        // billingProvider.quantityControllers.clear();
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
                    onInvoke: (intent) async {
                      await billingProvider.getProducts(); // refresh data
                      // 👇 refresh mudinja apram focus dropdown
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (billingProvider.dropdownFocusNode.canRequestFocus) {
                          billingProvider.dropdownFocusNode.requestFocus();
                        }
                      });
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
                      billingProvider.showReturnQuantityDialog(context);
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
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return RawKeyboardListener(
                            focusNode: FocusNode()..requestFocus(), // ⭐ dialog open aana odane focus
                            onKey: (event) {
                              if (event is RawKeyDownEvent &&
                                  (event.logicalKey == LogicalKeyboardKey.enter ||
                                      event.logicalKey == LogicalKeyboardKey.numpadEnter)) {

                                Navigator.pop(context);

                                // ✅ Dialog close aana appuram dropdown focus
                                billingProvider.clearBilling();

                                Provider.of<UserDataProvider>(context, listen: false)
                                    .logout(context);
                              }
                              // ✅ ESC → just close dialog & focus back
                              if (event is RawKeyDownEvent &&
                                  event.logicalKey == LogicalKeyboardKey.escape) {

                                Navigator.pop(context);
                                billingProvider.dropdownFocusNode.requestFocus();
                              }
                            },
                            child: AlertDialog(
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
                                          billingProvider.dropdownFocusNode.requestFocus();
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
                                          billingProvider.clearBilling();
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
                  //                orderGrandTotal: billingProvider.getFinalAmount().toString(),
                  //                                   orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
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
                  //                   orderGrandTotal: billingProvider.getFinalAmount().toString(),
                  //                                   orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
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
                                text: "Printing Zone",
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
                         Container(
                        width: 1043,
                        height: 120,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(
                            color: AppColors.primary
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Clear Bill \nALT+D',
                                icon: 'assets/images/add_product.svg',
                                onPressed: () {
                                  billingProvider.clearBillingData(context);
                                },
                              ),
                            ),
                            _divider(),
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Add Product \nALT+P',
                                icon: 'assets/images/add_product.svg',
                                onPressed: () {
                                  billingProvider.showAddProductDialog(context);
                                },
                              ),
                            ),
                            _divider(),
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Bill Details \nALT+B',
                                icon: 'assets/images/bill.svg',
                                onPressed: () {
                                  billingProvider.showPasswordDialog(context);
                                },
                              ),
                            ),
                            _divider(),
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Add Customer \nALT+C',
                                icon: 'assets/images/customer.svg',
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AddCustomerDialog(),
                                  );
                                },
                              ),
                            ),
                            _divider(),
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Release bill \nALT+H',
                                icon: 'assets/images/release.svg',
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const HoldBillsScreen(),
                                    ),
                                  );
                                  if (result == true) {
                                    setState(() {});
                                  }
                                },
                              ),
                            ),
                            _divider(),
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Refresh Bill \n ALT+L',
                                icon: 'assets/images/Refresh.svg',
                                onPressed: () async {
                                  await billingProvider.getProducts(); // wait if it's async

                                  // Give UI a tiny delay to rebuild
                                  Future.delayed(const Duration(milliseconds: 50), () {
                                    if (billingProvider.dropdownFocusNode.canRequestFocus) {
                                      billingProvider.dropdownFocusNode.requestFocus();
                                    }
                                  });
                                },
                              ),
                            ),
                            // _divider(),
                            // _menuItem(
                            //   child: Tooltip(
                            //     message: "Shortcut Keys Help",
                            //     child: IconButton(
                            //       onPressed: () {
                            //         ShortcutHelpDialog.show(context);
                            //       },
                            //       icon: Icon(
                            //         Icons.lightbulb_outline,
                            //         color: AppColors.primary,
                            //         size: 32,
                            //       ),
                            //     ),
                            //   ),
                            // ),
                            _divider(),
                            _menuItem(
                              child: CustomerFieldWidgets.iconButton(
                                context: context,
                                toolTip: 'Logout \n ALT+O',
                                icon: 'assets/images/logout.svg',
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return RawKeyboardListener(
                                        focusNode: FocusNode(),
                                        autofocus: true,
                                        onKey: (event) {
                                          if (event is RawKeyDownEvent &&
                                              event.logicalKey == LogicalKeyboardKey.escape) {
                                            Navigator.pop(context);
                                            billingProvider.dropdownFocusNode.requestFocus(); // 🔹 Focus moves to dropdown
                                          }
                                        },
                                        child: AlertDialog(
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
                                                      billingProvider.dropdownFocusNode.requestFocus();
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
                                                      backgroundColor: AppColors.primary,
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
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      )
                      // CustomerFieldWidgets.iconButton(
                          //   context: context,
                          //   toolTip: 'Add Product',
                          //   icon: 'assets/images/add_product.svg',
                          //   onPressed: () {
                          //     billingProvider.showAddProductDialog(context);
                          //   },
                          // ),
                          // CustomerFieldWidgets.iconButton(
                          //   context: context,
                          //   toolTip: ' Bill Details',
                          //   icon: 'assets/images/bill.svg',
                          //   onPressed: () {
                          //    billingProvider.showPasswordDialog(context);
                          //   },
                          // ),
                          // CustomerFieldWidgets.iconButton(
                          //   context: context,
                          //   toolTip: 'Add Customer',
                          //   icon: 'assets/images/customer.svg',
                          //   onPressed: () {
                          //     showDialog(
                          //       context: context,
                          //       builder: (context) => AddCustomerDialog(),
                          //     );
                          //   },
                          // ),
                          // CustomerFieldWidgets.iconButton(
                          //     context: context,
                          //     toolTip: 'Search Release bill',
                          //     icon: 'assets/images/release.svg',
                          //     onPressed: () async {
                          //       final result = await Navigator.push(
                          //         context,
                          //         MaterialPageRoute(builder: (context) => const HoldBillsScreen()),
                          //       );
                          //       if (result == true) {
                          //         setState(() {}); // refreshes UI to show restored products
                          //       }
                          //     }
                          // ),
                          // CustomerFieldWidgets.iconButton(
                          //   context: context,
                          //   toolTip: 'Refresh Stock Status',
                          //   icon: 'assets/images/Refresh.svg',
                          //   onPressed: () {
                          //     billingProvider.getProducts();
                          //   },
                          // ),
                          // Tooltip(
                          //   message: "Shortcut Keys Help",
                          //   child: IconButton(
                          //     onPressed: () {
                          //       ShortcutHelpDialog.show(context);
                          //     },
                          //     icon: Icon(
                          //       Icons.lightbulb_outline,
                          //       color: AppColors.primary,
                          //       size: 35,
                          //     ),
                          //   ),
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
                          //   child: CustomerFieldWidgets.iconButton(
                          //     context: context,
                          //     toolTip: 'Logout',
                          //     icon: 'assets/images/logout.svg',
                          //     onPressed: () {
                          //       showDialog(
                          //         context: context,
                          //         builder: (BuildContext context) {
                          //           return AlertDialog(
                          //             backgroundColor: AppColors.white,
                          //             contentPadding: const EdgeInsets.symmetric(
                          //                 vertical: 20, horizontal: 24),
                          //             shape: RoundedRectangleBorder(
                          //               borderRadius: BorderRadius.circular(8),
                          //             ),
                          //             content: Column(
                          //               mainAxisSize: MainAxisSize.min,
                          //               crossAxisAlignment:
                          //               CrossAxisAlignment.start,
                          //               children: [
                          //                 const Text(
                          //                   "Do you want to log out?",
                          //                   style: TextStyle(
                          //                     fontSize: 17,
                          //                     fontWeight: FontWeight.bold,
                          //                     color: AppColors.primary,
                          //                   ),
                          //                 ),
                          //                 const SizedBox(height: 20),
                          //                 Row(
                          //                   mainAxisAlignment:
                          //                   MainAxisAlignment.end,
                          //                   children: [
                          //                     ElevatedButton(
                          //                       onPressed: () {
                          //                         Navigator.pop(context);
                          //                       },
                          //                       style: ElevatedButton.styleFrom(
                          //                         backgroundColor: AppColors.white,
                          //                         side: BorderSide(
                          //                             color: AppColors.primary),
                          //                         shape: RoundedRectangleBorder(
                          //                           borderRadius:
                          //                           BorderRadius.circular(5),
                          //                         ),
                          //                       ),
                          //                       child: const Text(
                          //                         "No",
                          //                         style: TextStyle(
                          //                           color: AppColors.primary,
                          //                           fontSize: 14,
                          //                           fontWeight: FontWeight.bold,
                          //                         ),
                          //                       ),
                          //                     ),
                          //                     const SizedBox(width: 10),
                          //                     ElevatedButton(
                          //                       onPressed: () async {
                          //                         userDataProvider.logout(context);
                          //                       },
                          //                       style: ElevatedButton.styleFrom(
                          //                         backgroundColor:
                          //                         AppColors.primary,
                          //                         side: BorderSide(
                          //                             color: AppColors.secondary),
                          //                         shape: RoundedRectangleBorder(
                          //                           borderRadius:
                          //                           BorderRadius.circular(5),
                          //                         ),
                          //                       ),
                          //                       child: const Text(
                          //                         "Yes",
                          //                         style: TextStyle(
                          //                           color: Colors.white,
                          //                           fontSize: 14,
                          //                           fontWeight: FontWeight.bold,
                          //                         ),
                          //                       ),
                          //                     ),
                          //                   ],
                          //                 ),
                          //               ],
                          //             ),
                          //           );
                          //         },
                          //       );
                          //     },
                          //   ),
                          // ),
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
                                padding: EdgeInsets.fromLTRB(20, 15, 20, 0),
                                color: Color(0xfffdfafa),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // MyText(
                                          //     text: 'Customer',
                                          //     fontSize: 18,
                                          //     color: Color(0xff9E9E9E),
                                          //   isBold: true,
                                          // ),
                                          SizedBox(
                                            width: screenWidth * 0.25,
                                            height: 50,
                                            child: KeyboardDropdownField<Customer>(
                                              items: customerProvider.allCustomersList,
                                              borderRadius: 1,
                                              borderColor:
                                              Colors.grey.shade300,
                                              hintText: "Cust. Contact",
                                              labelText: "Customer",
                                              labelBuilder: (customer) =>
                                              '${customer.name}${customer.companyName!=null?",":""}${customer.companyName ?? ""} - ${customer.mobile}',
                                              itemBuilder: (customer) =>
                                                  Container(
                                                    width: screenWidth * 0.20,
                                                    padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                                                    child: MyText(
                                                      text:
                                                      '${customer.name}${customer.companyName!=null?",":""}${customer.companyName ?? ""} - ${customer.mobile}',
                                                      color: Colors.black,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                              textEditingController: customerProvider.cusController,
                                              onSelected: (value) {
                                                String formatAddress(
                                                    AddressDetail? value) {
                                                  if (value == null) {
                                                    return '';
                                                  }
                                                  return "${value.addressLine1 ?? ''} ${value.area ?? ''} ${value.city ?? ''} ${value.state ?? ''}-${value.pincode ?? ''}"
                                                      .replaceAll(',,', ',')
                                                      .trim();
                                                }

                                                AddressDetail? homeAddress;
                                                List<AddressDetail>
                                                deliveryAddresses = [];
                                                try {
                                                  homeAddress = value.addressDetails?.firstWhere((e) => (e.type ?? '')
                                                        .toLowerCase() ==
                                                        'home',
                                                    orElse: () =>
                                                        AddressDetail(), // prevent crash
                                                  );
                                                } catch (_) {}
                                                print("Delivery  ${value.addressDetails}");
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
                                                customerProvider
                                                    .setDeliveryAddressList(
                                                    deliveryFormattedList);
                                                customerProvider.setSelectedDeliveryAddress(deliveryFormatted);
                                                customerProvider.deliveryAddressController.text = deliveryFormatted;
                                                    billingProvider.loadHeldBillsFromPrefs();
                                                customerProvider.setCustomerDetails(
                                                  customerId: value.userId.toString(),
                                                  customerName: value.name.toString(),
                                                  customerMobile: value.mobile.toString(),
                                                  customerAddress: formatAddress(homeAddress),
                                                  deliveryAddress: deliveryFormatted,
                                                );
                                                billingProvider.loadOrderByCustomerName(value.name.toString());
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
                                                customerProvider.setSelectedDeliveryAddress("");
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
                                        // MyText(
                                        //     text: 'Customer Address',
                                        //     fontSize: 13,
                                        //     color: Color(0xff9E9E9E)),
                                        MyTextField(
                                          width: screenWidth * 0.25,
                                          height: 50,
                                          isOptional: true,
                                          controller: customerProvider.customerAddressController,
                                          hintText: "",
                                          labelText: 'Customer Address',
                                          focusedBorderColor:
                                          AppColors.primary,
                                          enabledBorderColor:
                                          Colors.grey.shade300,
                                          fillColor: Color(0xffffffff),
                                          borderRadius: 5,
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
                                            // MyText(
                                            //   text: "Delivery Address",
                                            //   fontSize: 13,
                                            //   color: Color(0xff9E9E9E),
                                            // ),
                                            SizedBox(
                                              width: screenWidth * 0.20,
                                              height: 40,
                                              child:
                                              Consumer<CustomersProvider>(
                                                builder: (context, provider, _) {
                                                  return MyDropdownMenu<String>(
                                                    width: screenWidth * 0.20,
                                                    enableSearch: true,
                                                    enableFilter: true,
                                                    labelText: "Delivery Address",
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
                                padding: const EdgeInsets.only(left: 20, right: 20),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    /// Searchable DropdownMenu (Header)
                                    Row(
                                      children: [
                                        billingProvider.barcodeMode
                                            ? MyTextField(
                                          width: screenWidth * 0.55,
                                          height: 45,
                                          isOptional: true,
                                          controller: billingProvider.barcodeScanner,
                                          labelText: 'Barcode ...',
                                          hintText: 'Scan Barcode...',
                                          maxLines: null,
                                          minLines: 2,
                                          focusedBorderColor:
                                          AppColors.primary,
                                          enabledBorderColor:
                                          Color(0xff9e9e9e),
                                          autofocus: true,
                                          onChanged: (value) {
                                            print("Barcode value $value");
                                            //billingProvider.findProductByBarcode(value);
                                          },
                                          onEditingComplete: () {
                                            //billingProvider.findProductByBarcode(context,billingProvider.barcodeScanner.text);
                                            try {
                                              final enteredBarcode = billingProvider.barcodeScanner.text.trim();
                                              // Debug print to check scanned value
                                              log("Scanned Barcode: $enteredBarcode");
                                              final product =
                                              billingProvider.productsList.firstWhere((p) {
                                                log("Checking product barcode: ${p.barcode}"); // 🔑 print each product barcode
                                                return p.barcode == enteredBarcode;
                                              });
                                              billingProvider.selectedProduct = product;
                                              billingProvider.barcodeScanner.text = "${product.pTitle.toString()} ${product.pVariation.toString()}${product.unit.toString()}";
                                              fieldFocusNode.requestFocus();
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
                                          width: 400,
                                          child: KeyboardDropdownField<ProductData>(
                                            borderRadius: 5,
                                            borderColor: Colors.grey.shade300,
                                            focusNode: billingProvider.dropdownFocusNode,
                                            items: billingProvider.productsList,
                                            hintText: "Search Product...",
                                            labelText: " Product",
                                            labelBuilder: (product) => '${product.pTitle}',
                                            itemBuilder: (product) =>
                                                Container(
                                                  width: screenWidth * 0.60,
                                                  padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      MyText(
                                                        text:'${product.pTitle}',
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            textEditingController: dropdownController,
                                            onSelected: (productV) {
                                              billingProvider.selectedProduct = productV;
                                              billingProvider.updateTemporaryFields(
                                                variation: productV.isLoose == '1' ? 1.0 : null,
                                                quantity: productV.isLoose == '0' ? 1 : null,
                                              );
                                              if (billingProvider.selectedProduct == null) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text: "Please add product",
                                                  color: Colors.red,
                                                );
                                                return;
                                              }
                                              final product = billingProvider.selectedProduct!;
                                              final enteredValue = "1";
                                              if (product.isLoose == '1') {
                                                final parsed = double.tryParse(enteredValue) ?? 1.0;
                                                final double enteredKg = parsed <= 0 ? 1.0 : parsed;
                                                final int stockQty = int.tryParse(product.qtyLeft.toString()) ?? 0;
                                                final double enteredQty = enteredKg * 1000.0;
                                                final billingItem = BillingItem(
                                                    id: product.id!.toString(),
                                                    product: product,
                                                    productTitle: "${product.pTitle} ${enteredKg} kg",
                                                    variation: enteredQty,
                                                    variationUnit: "${product.pVariation}${product.unit}",
                                                    quantity: 1,
                                                    pouchQuantity: 0,
                                                    lamination: 0
                                                );
                                                billingProvider.addBillingItem(billingItem);
                                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                                  FocusScope.of(context).requestFocus(billingItem.sizeFocusNode);
                                                });
                                              } else {
                                                final int enteredQty = int.tryParse(enteredValue) ?? 1;
                                                final int finalQty = enteredQty <= 0 ? 1 : enteredQty;
                                                final int stockQty = int.tryParse(product.qtyLeft.toString()) ?? 0;
                                                final billingItem = BillingItem(
                                                  id: product.id!.toString(),
                                                  product: product,
                                                  productTitle: product.pTitle ?? '',
                                                  variation: 1,
                                                  variationUnit: "${product.pVariation}${product.unit}",
                                                  quantity: finalQty,
                                                  pouchQuantity: 0,
                                                  lamination: 0,
                                                );
                                                billingProvider.addBillingItem(billingItem);
                                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                                  FocusScope.of(context).requestFocus(billingItem.sizeFocusNode);
                                                });
                                              }
                                              // ✅ Step 3: Clear input + reset UI
                                              billingProvider.barcodeScanner.clear();
                                              billingProvider.selectedProduct = null;
                                              scrollDown();
                                              dropdownController.clear();
                                              quantityVariationController.clear();
                                            },
                                            onClear: () {
                                              billingProvider.selectedProduct = null;
                                              billingProvider.updateTemporaryFields(
                                                quantity: 0,
                                                variation: 0.0,
                                              );
                                              //quantityVariationController.clear();
                                            },
                                          ),
                                        ),
                                        10.width,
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
                                        // Container(
                                        //   width: screenWidth * 0.10,
                                        //   alignment: Alignment.center,
                                        //   child: TextFormField(
                                        //     focusNode: fieldFocusNode,
                                        //     decoration: InputDecoration(
                                        //       filled: true,
                                        //       fillColor: AppColors
                                        //           .textFieldBackground,
                                        //       labelText: billingProvider
                                        //           .selectedProduct
                                        //           ?.isLoose ==
                                        //           '1'
                                        //           ? "Variation(kg)"
                                        //           : "Quantity",
                                        //       labelStyle: GoogleFonts.lato(),
                                        //       contentPadding: const EdgeInsets.fromLTRB(10, 30, 5, 0),
                                        //       border: OutlineInputBorder(
                                        //         borderRadius:
                                        //         BorderRadius.circular(20),
                                        //         borderSide: BorderSide(
                                        //           width: 0,
                                        //           color: AppColors.textFieldBackground,
                                        //         ),
                                        //       ),
                                        //       enabledBorder:
                                        //       OutlineInputBorder(
                                        //         borderRadius:
                                        //         BorderRadius.circular(20),
                                        //         borderSide: BorderSide(
                                        //           width: 0,
                                        //           color: Color(0xff9e9e9e),
                                        //         ),
                                        //       ),
                                        //       focusedBorder:
                                        //       OutlineInputBorder(
                                        //         borderRadius:
                                        //         BorderRadius.circular(20),
                                        //         borderSide: BorderSide(
                                        //           width: 0,
                                        //           color: AppColors.primary,
                                        //         ),
                                        //       ),
                                        //     ),
                                        //     controller: quantityVariationController,
                                        //     keyboardType: TextInputType.number,
                                        //     inputFormatters: billingProvider.selectedProduct
                                        //         ?.isLoose == '1'
                                        //         ? InputFormatters.variationInput
                                        //         : InputFormatters.quantityInput,
                                        //     //     : [
                                        //     //   StrictNonZeroIntFormatter(),
                                        //     // ],
                                        //     onChanged: (value) {
                                        //       if (billingProvider.selectedProduct != null) {
                                        //         if (billingProvider.selectedProduct!.isLoose == '1') {
                                        //           // Loose product → default 1kg if empty or 0
                                        //           final entered = double.tryParse(value);
                                        //           billingProvider.updateTemporaryFields(
                                        //             variation: ((entered == null || entered <= 0 ? 1.0 : entered) * 1000),
                                        //           );
                                        //
                                        //         } else {
                                        //           // Normal product → default 1 if empty or 0
                                        //           final qty = int.tryParse(value);
                                        //           billingProvider.updateTemporaryFields(
                                        //             quantity: (qty == null || qty <= 0 ? 1 : qty),
                                        //           );
                                        //         }
                                        //       }
                                        //     },
                                        //
                                        //     // onFieldSubmitted: (value) {
                                        //     //   if (billingProvider.selectedProduct == null) {
                                        //     //     Toasts.showToastBar(
                                        //     //       context: context,
                                        //     //       text: "Please add product",
                                        //     //       color: Colors.red,
                                        //     //     );
                                        //     //     return;
                                        //     //   }
                                        //     //
                                        //     //   final product = billingProvider.selectedProduct!;
                                        //     //   BillingItem? existingItem;
                                        //     //   try {
                                        //     //     existingItem = billingProvider.billingItems.firstWhere(
                                        //     //           (it) => it.id == product.id.toString(),
                                        //     //     );
                                        //     //   } catch (_) {
                                        //     //     existingItem = null;
                                        //     //   }
                                        //     //
                                        //     //   if (product.isLoose == '1') {
                                        //     //     final parsed = double.tryParse(value);
                                        //     //     final double enteredKg =
                                        //     //     (parsed == null || parsed <= 0) ? 1.0 : parsed;
                                        //     //     final double enteredQty = enteredKg * 1000; // in grams
                                        //     //     final int stockQty = int.tryParse(product.stockQty.toString()) ?? 0;
                                        //     //     final double alreadyQty = existingItem?.variation ?? 0.0;
                                        //     //
                                        //     //     if (enteredQty + alreadyQty > stockQty) {
                                        //     //       Toasts.showToastBar(
                                        //     //         context: context,
                                        //     //         text:
                                        //     //         "Entered weight is more than stock (${stockQty}g, already added ${alreadyQty.toInt()}g).",
                                        //     //         color: Colors.red,
                                        //     //       );
                                        //     //       fieldFocusNode.requestFocus();
                                        //     //       return;
                                        //     //     }
                                        //     //
                                        //     //     if (existingItem != null) {
                                        //     //       existingItem.variation += enteredQty;
                                        //     //       billingProvider.updateExistingBillingItem(existingItem);
                                        //     //     } else {
                                        //     //       billingProvider.addBillingItem(
                                        //     //         BillingItem(
                                        //     //           id: product.id.toString(),
                                        //     //           product: product,
                                        //     //           productTitle: "${product.pTitle} ${enteredKg} kg",
                                        //     //           variation: enteredQty,
                                        //     //           variationUnit: "${product.pVariation}${product.unit}",
                                        //     //           quantity: 1,
                                        //     //         ),
                                        //     //       );
                                        //     //     }
                                        //     //   } else {
                                        //     //     final int enteredQty = int.tryParse(value) == null || int.tryParse(value)! <= 0
                                        //     //         ? 1
                                        //     //         : int.parse(value);
                                        //     //     final int stockQty = int.tryParse(product.stockQty.toString()) ?? 0;
                                        //     //     final int alreadyQty = existingItem?.quantity ?? 0;
                                        //     //
                                        //     //     if (enteredQty + alreadyQty > stockQty) {
                                        //     //       Toasts.showToastBar(
                                        //     //         context: context,
                                        //     //         text:
                                        //     //         "Entered quantity is more than stock ($stockQty, already added $alreadyQty).",
                                        //     //         color: Colors.red,
                                        //     //       );
                                        //     //       fieldFocusNode.requestFocus();
                                        //     //       return;
                                        //     //     }
                                        //     //
                                        //     //     if (existingItem != null) {
                                        //     //       existingItem.quantity += enteredQty;
                                        //     //       billingProvider.updateExistingBillingItem(existingItem);
                                        //     //     } else {
                                        //     //       billingProvider.addBillingItem(
                                        //     //         BillingItem(
                                        //     //           id: product.id.toString(),
                                        //     //           product: product,
                                        //     //           productTitle: product.pTitle ?? '',
                                        //     //           variation: 1,
                                        //     //           variationUnit: "${product.pVariation}${product.unit}",
                                        //     //           quantity: enteredQty,
                                        //     //         ),
                                        //     //       );
                                        //     //     }
                                        //     //   }
                                        //     //
                                        //     //   // Clear fields
                                        //     //   billingProvider.barcodeScanner.clear();
                                        //     //   billingProvider.selectedProduct = null;
                                        //     //   scrollDown();
                                        //     //   dropdownFocusNode.requestFocus();
                                        //     //   dropdownController.clear();
                                        //     //   quantityVariationController.clear();
                                        //     // },
                                        //     onFieldSubmitted: (value) {
                                        //       if (billingProvider.selectedProduct == null) {
                                        //         Toasts.showToastBar(
                                        //           context: context,
                                        //           text: "Please add product",
                                        //           color: Colors.red,
                                        //         );
                                        //         return;
                                        //       }
                                        //       final product = billingProvider.selectedProduct!;
                                        //       final enteredValue = value.trim().isEmpty ? "1" : value.trim();
                                        //       // 🔒 Step 1: Check if product already exists
                                        //       final alreadyExists = billingProvider.billingItems.any(
                                        //             (item) => item.id == product.id.toString(),
                                        //       );
                                        //       if (alreadyExists) {
                                        //         Toasts.showToastBar(
                                        //           context: context,
                                        //           text: "This product is already added!",
                                        //           color: Colors.red,
                                        //         );
                                        //         dropdownFocusNode.requestFocus();
                                        //         dropdownController.clear();
                                        //         quantityVariationController.clear();
                                        //         billingProvider.selectedProduct = null;
                                        //         return; // 🚫 Stop further processing
                                        //       }
                                        //       // ✅ Step 2: Normal product adding logic
                                        //       if (product.isLoose == '1') {
                                        //         final parsed = double.tryParse(enteredValue) ?? 1.0;
                                        //         final double enteredKg = parsed <= 0 ? 1.0 : parsed;
                                        //         final int stockQty = int.tryParse(product.qtyLeft.toString()) ?? 0;
                                        //         final double enteredQty = enteredKg * 1000.0;
                                        //
                                        //         // if (enteredQty > stockQty) {
                                        //         //   Toasts.showToastBar(
                                        //         //     context: context,
                                        //         //     text: "Entered weight exceeds available stock (${stockQty}g).",
                                        //         //     color: Colors.red,
                                        //         //   );
                                        //         //   fieldFocusNode.requestFocus();
                                        //         //   return;
                                        //         // }
                                        //
                                        //         billingProvider.addBillingItem(
                                        //           BillingItem(
                                        //             id: product.id!.toString(),
                                        //             product: product,
                                        //             productTitle: "${product.pTitle} ${enteredKg} kg",
                                        //             variation: enteredQty,
                                        //             variationUnit: "${product.pVariation}${product.unit}",
                                        //             quantity: 1,
                                        //             pouchQuantity: 0,
                                        //             lamination: 0
                                        //           ),
                                        //         );
                                        //
                                        //       } else {
                                        //         final int enteredQty = int.tryParse(enteredValue) ?? 1;
                                        //         final int finalQty = enteredQty <= 0 ? 1 : enteredQty;
                                        //         final int stockQty = int.tryParse(product.qtyLeft.toString()) ?? 0;
                                        //
                                        //         // if (finalQty > stockQty) {
                                        //         //   Toasts.showToastBar(
                                        //         //     context: context,
                                        //         //     text: "Entered quantity exceeds available stock ($stockQty).",
                                        //         //     color: Colors.red,
                                        //         //   );
                                        //         //   fieldFocusNode.requestFocus();
                                        //         //   return;
                                        //         // }
                                        //         billingProvider.addBillingItem(
                                        //           BillingItem(
                                        //             id: product.id!.toString(),
                                        //             product: product,
                                        //             productTitle: product.pTitle ?? '',
                                        //             variation: 1,
                                        //             variationUnit: "${product.pVariation}${product.unit}",
                                        //             quantity: finalQty,
                                        //             pouchQuantity: 1,
                                        //             lamination: 0
                                        //           ),
                                        //         );
                                        //       }
                                        //       // ✅ Step 3: Clear input + reset UI
                                        //       billingProvider.barcodeScanner.clear();
                                        //       billingProvider.selectedProduct = null;
                                        //       scrollDown();
                                        //       dropdownFocusNode.requestFocus();
                                        //       dropdownController.clear();
                                        //       quantityVariationController.clear();
                                        //     },
                                        //
                                        //     // onFieldSubmitted: (value) {
                                        //     //   if (billingProvider
                                        //     //           .selectedProduct ==
                                        //     //       null) {
                                        //     //     Toasts.showToastBar(
                                        //     //         context: context,
                                        //     //         text:
                                        //     //             "Please add product",
                                        //     //         color: Colors.red);
                                        //     //     return;
                                        //     //   }
                                        //     //
                                        //     //   final product = billingProvider
                                        //     //       .selectedProduct!;
                                        //     //   // find existing safely
                                        //     //   BillingItem? existingItem;
                                        //     //   try {
                                        //     //     existingItem = billingProvider
                                        //     //         .billingItems
                                        //     //         .firstWhere(
                                        //     //       (it) =>
                                        //     //           it.id ==
                                        //     //           product.id.toString(),
                                        //     //     );
                                        //     //   } catch (e) {
                                        //     //     existingItem = null;
                                        //     //   }
                                        //     //
                                        //     //   if (product.isLoose == '1') {
                                        //     //     final parsed =
                                        //     //         double.tryParse(value);
                                        //     //     if (parsed == null ||
                                        //     //         parsed <= 0) {
                                        //     //       Toasts.showToastBar(
                                        //     //           context: context,
                                        //     //           text:
                                        //     //               'Please enter valid weight',
                                        //     //           color: Colors.red);
                                        //     //       return;
                                        //     //     }
                                        //     //     final int stockQty =
                                        //     //         int.tryParse(product
                                        //     //                 .stockQty
                                        //     //                 .toString()) ??
                                        //     //             0; // grams
                                        //     //     final double enteredQty =
                                        //     //         parsed * 1000.0; // grams
                                        //     //     final double alreadyQty =
                                        //     //         existingItem?.variation ??
                                        //     //             0.0;
                                        //     //
                                        //     //     if (enteredQty + alreadyQty >
                                        //     //         stockQty) {
                                        //     //       Toasts.showToastBar(
                                        //     //         context: context,
                                        //     //         text:
                                        //     //             "Entered weight is more than available stock (${stockQty}g, already added ${alreadyQty.toInt()}g).",
                                        //     //         color: Colors.red,
                                        //     //       );
                                        //     //       fieldFocusNode
                                        //     //           .requestFocus();
                                        //     //       return;
                                        //     //     }
                                        //     //
                                        //     //     if (existingItem != null) {
                                        //     //       existingItem.variation =
                                        //     //           existingItem.variation +
                                        //     //               enteredQty;
                                        //     //       billingProvider
                                        //     //           .updateExistingBillingItem(
                                        //     //               existingItem); // implement this to notify
                                        //     //     } else {
                                        //     //       billingProvider
                                        //     //           .addBillingItem(
                                        //     //         BillingItem(
                                        //     //           id: product.id!
                                        //     //               .toString(),
                                        //     //           product: product,
                                        //     //           productTitle:
                                        //     //               "${product.pTitle} ${parsed} kg",
                                        //     //           variation: enteredQty,
                                        //     //           variationUnit:
                                        //     //               "${product.pVariation}${product.unit}",
                                        //     //           quantity: 1,
                                        //     //         ),
                                        //     //       );
                                        //     //     }
                                        //     //   } else {
                                        //     //     final int enteredQty =
                                        //     //         int.tryParse(value) ?? 0;
                                        //     //     if (enteredQty <= 0) {
                                        //     //       Toasts.showToastBar(
                                        //     //           context: context,
                                        //     //           text:
                                        //     //               'Please enter valid quantity',
                                        //     //           color: Colors.red);
                                        //     //       return;
                                        //     //     }
                                        //     //     final int stockQty =
                                        //     //         int.tryParse(product
                                        //     //                 .stockQty
                                        //     //                 .toString()) ??
                                        //     //             0;
                                        //     //     final int alreadyQty =
                                        //     //         existingItem?.quantity ??
                                        //     //             0;
                                        //     //
                                        //     //     if (enteredQty + alreadyQty >
                                        //     //         stockQty) {
                                        //     //       Toasts.showToastBar(
                                        //     //         context: context,
                                        //     //         text:
                                        //     //             "Entered quantity is more than the available stock ($stockQty, already added $alreadyQty).",
                                        //     //         color: Colors.red,
                                        //     //       );
                                        //     //       fieldFocusNode
                                        //     //           .requestFocus();
                                        //     //       return;
                                        //     //     }
                                        //     //
                                        //     //     if (existingItem != null) {
                                        //     //       existingItem.quantity =
                                        //     //           existingItem.quantity +
                                        //     //               enteredQty;
                                        //     //       billingProvider
                                        //     //           .updateExistingBillingItem(
                                        //     //               existingItem);
                                        //     //     } else {
                                        //     //       billingProvider
                                        //     //           .addBillingItem(
                                        //     //         BillingItem(
                                        //     //           id: product.id!
                                        //     //               .toString(),
                                        //     //           product: product,
                                        //     //           productTitle:
                                        //     //               product.pTitle ??
                                        //     //                   '',
                                        //     //           variation: 1,
                                        //     //           variationUnit:
                                        //     //               "${product.pVariation}${product.unit}",
                                        //     //           quantity: enteredQty,
                                        //     //         ),
                                        //     //       );
                                        //     //     }
                                        //     //   }
                                        //     //
                                        //     //   // clear & reset UI
                                        //     //   billingProvider.barcodeScanner
                                        //     //       .clear();
                                        //     //   billingProvider
                                        //     //       .selectedProduct = null;
                                        //     //   scrollDown();
                                        //     //   dropdownFocusNode
                                        //     //       .requestFocus();
                                        //     //   dropdownController.clear();
                                        //     //   quantityVariationController
                                        //     //       .clear();
                                        //     // },
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        ToggleButtons(
                                          borderRadius: BorderRadius.circular(8),
                                          selectedColor: AppColors.primary,
                                          selectedBorderColor:  AppColors.primary,
                                          isSelected: [
                                            billingProvider.isGstEnabled,
                                            !billingProvider.isGstEnabled
                                          ],
                                          onPressed: (index) {
                                            billingProvider.updateGstStatus(index == 0);
                                          },
                                          children: const [
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              child: Text("GST Yes"),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              child: Text("GST No"),
                                            ),
                                          ],
                                        ),
                                        // Padding(
                                        //   padding: const EdgeInsets.all(8.0),
                                        //   child: ElevatedButton(
                                        //     onPressed: () {
                                        //       billingProvider.getLastOrderDetails(context);
                                        //     },
                                        //     style: ElevatedButton.styleFrom(
                                        //       backgroundColor: AppColors.primary,
                                        //       shape: RoundedRectangleBorder(
                                        //         borderRadius: BorderRadius.circular(6),
                                        //         side: BorderSide(
                                        //           color: Color(0xff0055989),
                                        //           width: 1.5,
                                        //         ),
                                        //       ),
                                        //       minimumSize:
                                        //       const Size(120, 48),
                                        //     ),
                                        //     child: MyText(
                                        //       text: 'Reprint',
                                        //       color: AppColors.secondary,
                                        //       fontSize: 14,
                                        //       letterSpacing: 1,
                                        //     ),
                                        //   ),
                                        // ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: SizedBox(
                                            width: 200,
                                            height: 50,
                                            child: ElevatedButton(
                                              onPressed: () async {
                                                if (billingProvider.billingItems.isNotEmpty) {
                                                  final paymentMap = {
                                                    'UPI': '1',
                                                    'Money Transfer': '2',
                                                    'Cheque': '2',
                                                    'Cash': '2',
                                                    'Credit': '3',
                                                  };
                                                  final selectedMethod = billingProvider.selectBillMethod ?? "Cash";
                                                  final paymentId = paymentMap[selectedMethod] ?? '0';
                                                  final billing = Provider.of<BillingProvider>(context, listen: false);

                                                  double pouchOnlyTotal = billing.getOnlyPouchAmount();
                                                  double laminationOnlyTotal = billing.getOnlyLaminationAmount();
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
                                                      creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                                          ? (billingProvider.creditDays ?? 0)
                                                          : 0,
                                                      products: billingProvider.billingItems,
                                                        splitAmount: billingProvider.upiPayment.text,
                                                      orderGrandTotal: billingProvider.getFinalAmount().toString(),
                                                      orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                                                      receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                                          ? "0.0"
                                                          : double.parse(billingProvider.paymentReceived.text)
                                                          .toStringAsFixed(1),
                                                      payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                                          ? 0.0
                                                          : double.parse(billingProvider.paymentReceived.text)) -
                                                          billingProvider.getFinalAmount())
                                                          .abs())
                                                          .toStringAsFixed(2),
                                                      savings:
                                                      '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                                                      billStatus: 0,
                                                      salesmanId: localData.userId.toString(),
                                                      gstAmount:billingProvider.getGstAmount().toString(),
                                                        pouchAmount:" ${pouchOnlyTotal.toString()}",
                                                        laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                                                  // billingProvider.quantityControllers.clear();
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
                                                text: 'Hold Bill (F2)',
                                                color: AppColors.secondary,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: SizedBox(
                                            width: 200,
                                            height: 50,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                // 🔍 PRINT PRODUCTS THAT ARE GOING TO BILL
                                                print("========= PRINTING PRODUCTS =========");

                                                for (var item in billingProvider.billingItems) {
                                                  print("Producte : ${item.product.pTitle}");
                                                  print("Size     : ${item.sizeController.text}");
                                                  print("Rate     : ${item.rateController.text}");
                                                  print("------------------------------------");
                                                }

                                                print("========= END OF PRODUCT LIST =========");
                                                if (billingProvider.billingItems.isEmpty) {
                                                  Toasts.showToastBar(
                                                    context: context,
                                                    text: 'Bill list is empty',
                                                    color: Colors.red,
                                                  );
                                                  return;
                                                }

                                                for (var item in billingProvider.billingItems) {
                                                  if (item.sizeController.text.trim().isEmpty) {
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text: '${item.product.pTitle} Size cannot be empty',
                                                      color: Colors.red,
                                                    );
                                                    return;
                                                  }
                                                  if (item.rateController.text.trim().isEmpty ||
                                                      double.tryParse(item.rateController.text.trim()) == 0) {
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text: '${item.product.pTitle} Rate must not be empty or zero',
                                                      color: Colors.red,
                                                    );
                                                    return;
                                                  }
                                                }
                                                  billingProvider.paymentReceived.clear();
                                                  billingProvider.paymentBalance.clear();
                                                  showPaymentBalanceDialog(
                                                    context,
                                                    onPressPrint: () {
                                                      if (customerProvider.selectedCustomerId.isEmpty) {
                                                        customerProvider.setCustomerDetails(
                                                            customerId: ProjectData.cashId,
                                                            customerName: "Cash",
                                                            customerMobile: "1212121212",
                                                            customerAddress: "Chennai",
                                                            deliveryAddress: "");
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
                                                      final billing = Provider.of<BillingProvider>(context, listen: false);
                                                      double pouchOnlyTotal = billing.getOnlyPouchAmount();
                                                      double laminationOnlyTotal = billing.getOnlyLaminationAmount();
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
                                                          orderGrandTotal: billingProvider.getFinalAmount().toString(),
                                                          orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                                                            receivedAmt: billingProvider.paymentReceived.text.isEmpty?"0.0":double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                                                          payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                                              ? 0.0
                                                              : double.parse(billingProvider.paymentReceived.text)) -
                                                              billingProvider.getFinalAmount())
                                                              .abs())
                                                              .toStringAsFixed(2),
                                                            savings: '${billingProvider.billingItems.fold(0.0, (total, item) => total + item.calculateDiscount())}',
                                                            billStatus: billStatus,salesmanId: localData.userId.toString(),
                                                          gstAmount:billingProvider.getGstAmount().toString(),
                                                            pouchAmount:" ${pouchOnlyTotal.toString()}",
                                                            laminationAmount:" ${laminationOnlyTotal.toString()}"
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
                                                        customerAddress: "",
                                                        deliveryAddress: '',
                                                      );
                                                    }

                                                    final now = DateTime.now();
                                                    final billNo = 'BILL${now.millisecondsSinceEpoch % 10000}';
                                                    final formattedDate = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';
                                                    final billing = Provider.of<BillingProvider>(context, listen: false);
                                                    double pouchOnlyTotal = billing.getOnlyPouchAmount(); // ✔ correct
                                                    double laminationOnlyTotal = billing.getOnlyLaminationAmount(); // ✔ correct
                                                    print("Pouch Only Total = $pouchOnlyTotal");
                                                    await billingProvider.saveHoldBillDetails(
                                                      order: Order(
                                                        id: billNo,                  // ✅ Bill No
                                                        createdTs: formattedDate,    // ✅ Date
                                                        customerMobile: customerProvider.selectedCustomerMobile,
                                                        customerId: customerProvider.selectedCustomerId,
                                                        customerName: customerProvider.selectedCustomerName,
                                                          splitAmount: billingProvider.upiPayment.text,
                                                        customerAddress: customerProvider.customerAddressController.text,
                                                        cashier: billingProvider.cashierNameController.text.trim(),
                                                        paymentMethod: billingProvider.selectBillMethod.toString(),
                                                        paymentId: paymentId,
                                                        creditDays: billingProvider.selectBillMethod.toString() == "Credit"
                                                            ? (billingProvider.creditDays ?? 0)
                                                            : 0,
                                                        products: billingProvider.billingItems,
                                                        orderGrandTotal: billingProvider.getFinalAmount().toString(),
                                                        orderSubTotal: billingProvider.calculatedMrpSubtotal().toString(),
                                                        receivedAmt: billingProvider.paymentReceived.text.isEmpty
                                                            ? "0.0"
                                                            : double.parse(billingProvider.paymentReceived.text).toStringAsFixed(1),
                                                        payBackAmt: (((billingProvider.paymentReceived.text.isEmpty
                                                            ? 0.0
                                                            : double.parse(billingProvider.paymentReceived.text)) - billingProvider.getFinalAmount()).abs()).toStringAsFixed(2),
                                                        savings: '${billingProvider.billingItems.fold(0.0, (t, i) => t + i.calculateDiscount())}',
                                                        billStatus: 0,
                                                        salesmanId: localData.userId.toString(),
                                                        gstAmount:billingProvider.getGstAmount().toString(),
                                                          pouchAmount:billingProvider.getOnlyPouchAmount.toString(),
                                                          laminationAmount:" ${laminationOnlyTotal.toString()}"
                                                      ),
                                                        context: context
                                                    );
                                                    Toasts.showToastBar(
                                                      context: context,
                                                      text: 'Bill saved to Hold successfully',
                                                      color: Colors.green,
                                                    );
                                                    billingProvider.printAfterChangeButtonControllerHold.reset();

                                                    Navigator.pop(context, true);
                                                  },);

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
                                                minimumSize: const Size(120, 48),
                                              ),
                                              child: MyText(
                                                text: 'Print Bill (F1)',
                                                color: AppColors.secondary,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1,
                                              ),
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
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.8), // darker shadow
                                        spreadRadius: 0, // no side spread
                                        blurRadius: 12, // softer & bigger shadow
                                        offset: const Offset(0, 8), // more downward distance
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
                                                                    color: Colors.white,
                                                                    fontSize:18,
                                                                  fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    SizedBox(
                                                        width: 60,
                                                        child: Center(
                                                            child: Text(
                                                                "S.No",
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        flex: 2,
                                                        child: Center(
                                                            child: Text(
                                                                "Description",
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Size",
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "No Quantity",
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Sq ft Rate",
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Total Amount",
                                                                style: TextStyle(
                                                                    color: Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Pouch Charge - ₹2",
                                                                style: TextStyle(
                                                                    color: Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Total Pouch Charge",
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Lamination Charge",
                                                                style: TextStyle(
                                                                    color: Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Total Amount",
                                                                style: TextStyle(
                                                                    color: Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                    VerticalDivider(),
                                                    Expanded(
                                                        child: Center(
                                                            child: Text(
                                                                "Remove",
                                                                style: TextStyle(
                                                                    color: Colors.white,
                                                                    fontSize:18,
                                                                    fontWeight: FontWeight.bold
                                                                )))),
                                                  ],
                                                ),
                                              ),
                                              RawKeyboardListener(
                                                focusNode: keyboardFocusNode,
                                                onKey: (event) {
                                                  if (event is RawKeyDownEvent) {
                                                    /// 🔼🔽 ROW NAVIGATION
                                                    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                                                      if (selectedIndex < billingProvider.billingItems.length - 1) {
                                                        setState(() => selectedIndex++);
                                                        _requestFocus();
                                                        _scrollToIndex();
                                                      }
                                                    }
                                                    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                                                      if (selectedIndex > 0) {
                                                        setState(() => selectedIndex--);
                                                        _requestFocus();
                                                        _scrollToIndex();
                                                      }
                                                    }
                                                    /// ◀▶ COLUMN NAVIGATION
                                                    // if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                                                    //   setState(() {
                                                    //     selectedColumn++;
                                                    //   });
                                                    //   _requestFocus();
                                                    // }
                                                    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                                                      setState(() {
                                                        if (selectedColumn > 0) selectedColumn--;
                                                      });
                                                      _requestFocus();
                                                    }
                                                   else if (event.logicalKey == LogicalKeyboardKey.delete) {
                                                      if (selectedIndex >= 0 &&
                                                          selectedIndex < billingProvider.billingItems.length) {
                                                        billingProvider.removeBillingItem(index: selectedIndex);
                                                      }
                                                    }
                                                  }
                                                },
                                                child: Container(
                                                  height: 355,
                                                  color: const Color(0xffF0F9FF),
                                                  child: ListView.builder(
                                                    controller: scrollController,
                                                    shrinkWrap: true,
                                                    physics: const AlwaysScrollableScrollPhysics(),
                                                    itemCount: billingProvider.billingItems.length,
                                                    itemBuilder: (context, index) {
                                                      final bool isSelected = index == selectedIndex;
                                                      final billProduct = billingProvider.billingItems[index];
                                                      final productData = billingProvider.productsList.firstWhere(
                                                            (p) => p.id == billProduct.product.id,
                                                        orElse: () => billProduct.product,
                                                      );
                                                      return Container(
                                                        height: 60,
                                                        color: isSelected
                                                            ? const Color(0xFFFFF3CD)
                                                            : index % 2 == 0
                                                            ? Colors.white
                                                            : const Color(0xffD9EEFF),
                                                        child: Row(
                                                          children: [
                                                            SizedBox(
                                                              width: 100,
                                                              child:
                                                              Center(
                                                                child: IconButton(
                                                                    icon: SvgPicture.asset(
                                                                      "assets/images/edit.svg",
                                                                      width: 20,
                                                                      height: 20,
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
                                                                      textAlign: TextAlign.center,
                                                                      style: TextStyle(
                                                                        fontSize: 18
                                                                      ),
                                                                    ))),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              flex: 2,
                                                              child: Align(
                                                                alignment: Alignment.centerLeft,
                                                                child: Padding(
                                                                  padding: const EdgeInsets.only(left: 8),
                                                                  child: Text(
                                                                    billProduct.product.isLoose == '1'
                                                                        ? billProduct.product.pTitle ?? ""
                                                                        : billProduct.product.pTitle ?? "",
                                                                    textAlign: TextAlign.start,
                                                                    style: const TextStyle(fontSize: 18),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),

                                                            // Expanded(
                                                            //     flex: 2,
                                                            //     child: Center(
                                                            //       child: Text(
                                                            //         billProduct.product.isLoose == '1'
                                                            //             ? "${billProduct.product.pTitle}"
                                                            //             : billProduct.product.pTitle ?? " ",
                                                            //         textAlign: TextAlign.center,
                                                            //         style: TextStyle(
                                                            //             fontSize: 18
                                                            //         ),
                                                            //       ),
                                                            //     )),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              child: TextFormField(
                                                                controller: billProduct.sizeController,
                                                                focusNode: billProduct.sizeFocusNode,
                                                                textAlign: TextAlign.right,
                                                                onTap: () { selectedIndex = index; selectedColumn = 0; },
                                                                style: TextStyle(
                                                                    fontSize: 18
                                                                ),
                                                                decoration: const InputDecoration(
                                                                  border: InputBorder.none,
                                                                  isDense: true,
                                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                ),
                                                                keyboardType: TextInputType.number,

                                                                inputFormatters: [
                                                                  FilteringTextInputFormatter.allow(
                                                                    RegExp(r'[0-9xX*./-]'),
                                                                  ),
                                                                ],
                                                                onChanged: (value) {
                                                                  setState(() {
                                                                    billProduct.size = value;
                                                                  });
                                                                  billProduct.calculateSqft();
                                                                },
                                                                onFieldSubmitted: (value) {
                                                                  // 1️⃣ Empty check
                                                                  if (value.trim().isEmpty) {
                                                                    Toasts.showToastBar(
                                                                      context: context,
                                                                      text: "Please enter size value",
                                                                      color: Colors.red,
                                                                    );

                                                                    billProduct.sizeFocusNode.requestFocus();
                                                                    return;
                                                                  }

                                                                  // 2️⃣ L*B format check
                                                                  final sizeRegex =
                                                                  RegExp(r'^\d+(\.\d+)?\s*[*xX]\s*\d+(\.\d+)?$');

                                                                  if (!sizeRegex.hasMatch(value)) {
                                                                    Toasts.showToastBar(
                                                                      context: context,
                                                                      text: "Size must be in L*B format (eg: 5*3)",
                                                                      color: Colors.red,
                                                                    );

                                                                    billProduct.sizeFocusNode.requestFocus();
                                                                    return;
                                                                  }

                                                                  // 3️⃣ Valid size
                                                                  setState(() {
                                                                    billProduct.size = value;
                                                                    billProduct.sizeController.text = value;
                                                                  });

                                                                  billProduct.calculateSqft();

                                                                  billProduct.noQFocusNode.requestFocus();
                                                                },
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
                                                                    textAlign: TextAlign.right,
                                                                    onTap: () { selectedIndex = index; selectedColumn = 1; },
                                                                    focusNode: billProduct.noQFocusNode,
                                                                      controller: billingProvider.quantityControllers[index] ??


                                                                          TextEditingController(
                                                                            text: "${billProduct.quantity}",
                                                                          ),
                                                                      style: TextStyle(
                                                                          fontSize: 18
                                                                      ),
                                                                      decoration: const InputDecoration(
                                                                        border: InputBorder.none,
                                                                        isDense: true,
                                                                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      ),

                                                                      keyboardType: TextInputType.number,
                                                                      inputFormatters: [
                                                                        LengthLimitingTextInputFormatter(3),
                                                                        FilteringTextInputFormatter.allow(RegExp("[0-9]"))
                                                                      ],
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
                                                                        int enteredQty = int.tryParse(value) ?? billProduct.quantity ?? 0;
                                                                        billingProvider.updateBillingItem(
                                                                            index,
                                                                            isLoose: '0',
                                                                            quantity: enteredQty,);
                                                                      },
                                                                    onFieldSubmitted: (value){
                                                                      billProduct.rateFocusNode.requestFocus();
                                                                    },
                                                                  ),
                                                                )
                                                                    : SizedBox(
                                                                  height: 40,
                                                                  child: TextFormField(
                                                                    textAlign: TextAlign.right,
                                                                    focusNode: billProduct.noQFocusNode,
                                                                    onTap: () { selectedIndex = index; selectedColumn = 2;  },
                                                                    style: TextStyle(
                                                                        fontSize: 18
                                                                    ),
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

                                                                    decoration: const InputDecoration(
                                                                      border: InputBorder.none, // Removes underline
                                                                      isDense: true, // Reduces padding
                                                                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                    ),
                                                                    onFieldSubmitted: (value) {
                                                                      billProduct.calculateSqft();
                                                                    },
                                                                  ),
                                                                )
                                                            ),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              child: TextFormField(
                                                                focusNode: billProduct.rateFocusNode,
                                                                controller: billProduct.rateController,
                                                                textAlign: TextAlign.right,
                                                                style: TextStyle(
                                                                    fontSize: 18
                                                                ),
                                                                decoration: const InputDecoration(
                                                                  border: InputBorder.none,
                                                                  isDense: true,
                                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                ),
                                                                onChanged: (value) {
                                                                  setState(() {
                                                                    billProduct.rate = double.tryParse(value) ?? 0.0;
                                                                  });
                                                                  billProduct.calculateSqft();
                                                                },
                                                                onFieldSubmitted: (value) {
                                                                  setState(() {
                                                                    billProduct.rate = double.tryParse(value) ?? 0.0;
                                                                    billProduct.rateController.text = billProduct.rate.toStringAsFixed(2);
                                                                  });
                                                                  billProduct.calculateSqft();
                                                                  billProduct.pouchFocusNode.requestFocus();
                                                                },
                                                              ),
                                                            ),
                                                            VerticalDivider(
                                                              color: Color(0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                                child:
                                                                Align(
                                                                  alignment: Alignment.centerRight,
                                                                  child: Text(
                                                                      TextFormat.formattedAmount(billProduct.calculateSqft(),),
                                                                    style: TextStyle(
                                                                        fontSize: 18
                                                                    ),
                                                                  ),
                                                                )),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              child: TextFormField(
                                                                onTap: () { selectedIndex = index; selectedColumn = 3; },
                                                                focusNode: billProduct.pouchFocusNode,
                                                                controller: billProduct.pouchController,
                                                                style: TextStyle(
                                                                    fontSize: 18
                                                                ),
                                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                                inputFormatters: [
                                                                  LengthLimitingTextInputFormatter(3),
                                                                  FilteringTextInputFormatter.allow(RegExp("[0-9 .]")),
                                                                ],
                                                                textAlign: TextAlign.right,
                                                                decoration: const InputDecoration(
                                                                  border: InputBorder.none,
                                                                  isDense: true,
                                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                ),
                                                                onChanged: (value) {
                                                                  setState(() {
                                                                    billProduct.pouchQuantity = int.tryParse(value) ?? 0;
                                                                  });
                                                                },
                                                                onFieldSubmitted: (value) {
                                                                  setState(() {
                                                                    billProduct.pouchQuantity = int.tryParse(value) ?? 0;
                                                                  });
                                                                  billProduct.laminationFocusNode.requestFocus();
                                                                },
                                                              ),
                                                            ),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              child: Align(
                                                                alignment: Alignment.centerRight,
                                                                child: Text(
                                                                  billProduct.pouchQuantity == 0
                                                                      ? TextFormat.formattedAmount(0)
                                                                      : TextFormat.formattedAmount(
                                                                    billProduct.calculatePouchAmount(
                                                                      billProduct.pouchQuantity,
                                                                      billProduct.product.pouchAmount.toString(),
                                                                    ),
                                                                  ),
                                                                  style: const TextStyle(fontSize: 18),
                                                                ),
                                                              ),
                                                            ),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              child: TextFormField(
                                                                onTap: () { selectedIndex = index; selectedColumn = 4;  },
                                                                focusNode: billProduct.laminationFocusNode,
                                                                controller: billProduct.laminationController,
                                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                                inputFormatters: [
                                                                  LengthLimitingTextInputFormatter(3),
                                                                  FilteringTextInputFormatter.allow(RegExp("[0-9 .]")),
                                                                ],
                                                                textAlign: TextAlign.right,
                                                                style: TextStyle(
                                                                    fontSize: 18
                                                                ),
                                                                decoration: const InputDecoration(
                                                                  border: InputBorder.none,
                                                                  isDense: true,
                                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                ),
                                                                onChanged: (value) {
                                                                  setState(() {
                                                                    billProduct.lamination = int.tryParse(value) ?? 0;
                                                                  });
                                                                },
                                                                onFieldSubmitted: (value) {
                                                                  setState(() {
                                                                    billProduct.lamination = int.tryParse(value) ?? 0;
                                                                  });
                                                                  billingProvider.dropdownFocusNode.requestFocus();
                                                                },
                                                              ),
                                                            ),
                                                            VerticalDivider(
                                                              color: Color(0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                                child: Align(
                                                                  alignment: Alignment.centerRight,
                                                                  child: Text(
                                                                      TextFormat.formattedAmount(
                                                                        billProduct.calculatePouchSubtotal(),
                                                                      ),
                                                                    style: TextStyle(
                                                                        fontSize: 18,
                                                                      fontWeight: FontWeight.bold
                                                                    ),
                                                                  ),
                                                                )),
                                                            VerticalDivider(
                                                              color: Color(
                                                                  0xff9E9E9E),
                                                            ),
                                                            Expanded(
                                                              child: Center(
                                                                child: IconButton(
                                                                  tooltip: 'Delete ${billProduct.product.pTitle ?? ''}',
                                                                  icon: SvgPicture.asset(
                                                                    "assets/images/delete.svg",
                                                                    width: 20,
                                                                    height: 20,
                                                                  ),
                                                                  onPressed: () {
                                                                    String itemName = billProduct.product.pTitle ?? '';
                                                                    showDialog(
                                                                      context: context,
                                                                      builder: (BuildContext context) {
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
                            ],
                          ),
                        ),
                      ),
                      bottomNavigationBar: billingProvider.isLoading
                          ? 0.height
                          : SizedBox(
                        height: 130,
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
                                                color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Expanded(
                                        child: Center(
                                          child: Text(
                                            'SqFt',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Expanded(
                                        child: Center(
                                          child: Text(
                                            'Total GST Amount',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],

                                  rows: [
                                    DataRow(
                                      cells: [
                                        DataCell(Center(
                                          child: Text(billingProvider.calculatedTotalProducts().toString(),
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18
                                            ),
                                          ),
                                        )),
                                        DataCell(
                                            Center(
                                          child: Text(
                                            billingProvider.calculatedTotalQuantity().toString(),
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18
                                            ),
                                          ),
                                        )),
                                        DataCell(Center(
                                          child: MyText(
                                              text: billingProvider
                                                  .calculatedMrpSubtotal()
                                                  .toString(),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18
                                          ),
                                        )),
                                        DataCell(Center(
                                          child: Text("9 %",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18
                                            ),
                                          ),
                                        )),
                                        DataCell(Center(
                                            child: Text(
                                                '9 %',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18
                                              ),
                                            ))),
                                        DataCell(Center(
                                            child: Text(
                                                '18 %',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18
                                              ),
                                            ))),
                                        DataCell(
                                            Center(
                                            child: Text(
                                                '${billingProvider.getGstAmount()}',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18
                                              ),
                                            ))),
                                        DataCell(Center(
                                          child: Text(
                                              TextFormat.formattedAmount(
                                                  billingProvider.getFinalAmount(),
                                              ),  style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 25
                                          ),),
                                        )),
                                      ],
                                    ),
                                  ],
                                )),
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
      })
  async {
    final FocusNode amountFocusNode = FocusNode();
    FocusNode upiFocus = FocusNode();
    final billingProvider = Provider.of<BillingProvider>(context, listen: false);
    billingProvider.paymentReceived.addListener(() {
      billingProvider.calculatePaymentBalance();
    });
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (billingProvider.selectBillMethod == "Split Payment") {
            upiFocus.requestFocus();
          } else if (billingProvider.selectBillMethod == "Cash") {
            amountFocusNode.requestFocus();
          }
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
                    content: Container(
                      color: Colors.white,
                      alignment: Alignment.centerLeft,
                      height: MediaQuery.of(context).size.height * 0.47,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                          billingProvider.getFinalAmount()),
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
                            26.height,
                            const MyText(
                              text: 'Select Payment Method',
                              fontSize: 13,
                            ),
                            8.height,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(billingProvider.billMethods.length, (index) {
                                    final method = billingProvider.billMethods[index];
                                    return Row(
                                      children: [
                                        Radio<String>(
                                          value: method,
                                          groupValue: billingProvider.selectBillMethod,
                                          onChanged: (value) {
                                            billingProvider.changeBillMethod(value!);
                                            print("value $value");
                                          },
                                        ),
                                        MyText(text: method, fontSize: 14),
                                      ],
                                    );
                                  }),
                                ),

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
                            20.height,
                          if (billingProvider.selectBillMethod == "Cash") ...[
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
                                Navigator.of(context).pop(); // optional dialog close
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
                            ),],
                            if (billingProvider.selectBillMethod == "Split Payment") ...[
                              Text(
                                "UPI Amount",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              10.height,
                              MyTextField(
                                labelText: "UPI Amount",
                                focusNode: upiFocus,
                                enabledBorderColor: Color(0xff9E9E9E),
                                focusedBorderColor: AppColors.primary,
                                controller: billingProvider.upiPayment,
                                width: 500,
                                borderRadius: 2,
                                inputFormatters: InputFormatters.mobileNumberInput,
                                onChanged: (_) => billingProvider.updateSplitAmounts(), isOptional: false,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Cash Amount",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              10.height,
                              MyTextField(
                                labelText: "Cash Amount",
                                width: 500,
                                borderRadius: 2,
                                controller: billingProvider.paymentReceived,
                                enabledBorderColor: Color(0xff9E9E9E),
                                focusedBorderColor: AppColors.primary,
                                inputFormatters: InputFormatters.mobileNumberInput,
                                onChanged: (_) => billingProvider.calculatePaymentBalance(), isOptional: false,
                              ),
                            ],
                            10.height,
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
                        onPressed: (){
                          if(billingProvider.selectBillMethod == "Cash"){
                            if(billingProvider.paymentReceived.text.isEmpty){
                              Toasts.showToastBar(
                                  context: context,
                                  text: 'Insufficient payment received!',
                                  color: Colors.red);
                              billingProvider.printAfterChangeButtonController.reset();
                              return;
                            }
                          }
                          if(billingProvider.selectBillMethod == "Split Payment") {
                            if (billingProvider.upiPayment.text.isEmpty ||
                                billingProvider.paymentReceived.text.isEmpty) {
                              Toasts.showToastBar(
                                  context: context,
                                  text: 'Insufficient payment received!',
                                  color: Colors.red);
                              billingProvider.printAfterChangeButtonController.reset();
                              return;
                            }
                          }
                          onPressPrint();
                        },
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
  Widget _divider() {
    return  VerticalDivider(
      thickness: 3,
      color: AppColors.primary,
    );
  }
  Widget _menuItem({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: child,
    );
  }

}
