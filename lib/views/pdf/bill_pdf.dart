import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:aruu_billing/data/local_data.dart';
import 'package:aruu_billing/data/project_data.dart';
import 'package:aruu_billing/models/billing_product.dart';
import 'package:aruu_billing/models/order_details.dart';
import 'package:aruu_billing/view_models/billing_provider.dart';
import 'package:number_to_words_english/number_to_words_english.dart';
import '../../models/products_response.dart';
import '../../utils/string_utils.dart';
import '../../utils/text_formats.dart';
import '../../view_models/customer_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';

PdfPageFormat getPageFormat(String size) {
  switch (size) {
    case "A3":
      return PdfPageFormat(297 * PdfPageFormat.mm, 420 * PdfPageFormat.mm); // A3 = 297mm x 420mm
    case "A4":
      return PdfPageFormat(210 * PdfPageFormat.mm, 297 * PdfPageFormat.mm); // A4 = 210mm x 297mm
    case "A5":
      return PdfPageFormat(210 * PdfPageFormat.mm, 290 * PdfPageFormat.mm); // A5 = 148mm x 210mm
    case "Roll80":
      return PdfPageFormat(80 * PdfPageFormat.mm, double.infinity);
    default:
      return PdfPageFormat(80 * PdfPageFormat.mm, double.infinity); // Roll printer width
  }
}


class BillPdf {
  // Pdf Widgets :
  pw.TextStyle billText = const pw.TextStyle(
    color: PdfColors.black,
    fontSize: 11,
  );

  pw.TextStyle billTextBold = pw.TextStyle(
      color: PdfColors.black, fontSize: 15, fontWeight: pw.FontWeight.bold);

  pw.TextStyle simpleText = const pw.TextStyle(
    color: PdfColors.black,
    fontSize: 14,
  );
  String _formatPayback(double received, double total) {
    double result = received - total;
    return result % 1 == 0
        ? result.toStringAsFixed(0) // no decimal if whole
        : result.toStringAsFixed(2); // keep 2 decimals
  }

  /// ------------- Print Bill ----------------
  Future<void> printBill(BuildContext context, {required int invoiceNo}) async {
    var pdfFontTheme = pw.ThemeData.withFont(
        base: Font.ttf(
            await rootBundle.load("assets/fonts/RedditSans-Regular.ttf")));

    if (!context.mounted) return;
    final billingProvider =
    Provider.of<BillingProvider>(context, listen: false);
    final customerProvider =
    Provider.of<CustomersProvider>(context, listen: false);

    final doc = pw.Document(
      theme: pdfFontTheme,
    );
    // final pageFormat = PdfPageFormat(80 * PdfPageFormat.mm, double.infinity);
    final  pageFormat = PdfPageFormat.a5;
    int serial = 1;
    double pouchOnlyTotal = billingProvider.getOnlyPouchAmount();
    var displayOTotal = billingProvider
        .getFinalAmount()
        .toString()
        .replaceAll(RegExp(r"\.0$"), "");
    var displayReceived = billingProvider.paymentReceived.text == "0.0" ||
        billingProvider.paymentReceived.text == "0"
        ? displayOTotal
        : billingProvider.paymentReceived.text.replaceAll(RegExp(r"\.0$"), "");
    // doc.addPage(
    //   pw.Page(
    //     pageFormat: getPageFormat(billingProvider.selectedSize),
    //     margin: const pw.EdgeInsets.symmetric(horizontal: 2),
    //     build: (pw.Context context) {
    //       return
    //         // pw.Container(
    //         //       width: double.infinity, // very important
    //         //       padding: const pw.EdgeInsets.all(8),
    //         //       alignment: pw.Alignment.topCenter,
    //         //       child: pw.Column(
    //         //         mainAxisAlignment: pw.MainAxisAlignment.center,
    //         //         children: [
    //         //           pw.Text(ProjectData.billTitle,
    //         //               style: const pw.TextStyle(
    //         //                 fontSize: 14,
    //         //               ),
    //         //               textAlign: pw.TextAlign.center),
    //         //           pw.Text(ProjectData.billAddress,
    //         //               style: const pw.TextStyle(fontSize: 10),
    //         //               textAlign: pw.TextAlign.center),
    //         //           pw.SizedBox(height: 10),
    //         //           pw.Row(
    //         //               crossAxisAlignment: pw.CrossAxisAlignment.start,
    //         //               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //         //               children: [
    //         //                 pw.Column(
    //         //                     crossAxisAlignment: pw.CrossAxisAlignment.start,
    //         //                     children: [
    //         //                       pw.Text(
    //         //                           'Counter : ${billingProvider.cashierNameController.text.isNotEmpty ? billingProvider.cashierNameController.text.trim() : localData.customerName}'
    //         //                           // '${controller.counter ?? 'C1'}'
    //         //                           '\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.now())}',
    //         //                           style: simpleText),
    //         //                       // pw.Text(
    //         //                       //     'Cust.Name: ${customerProvider.selectedCustomerName}',
    //         //                       //     style: simpleText),
    //         //                       // pw.Text(
    //         //                       //   'Cust. Address: ${customerProvider.customerAddressController.text.trim()}',
    //         //                       //   style: simpleText,
    //         //                       //   maxLines: 2,
    //         //                       // )
    //         //                     ]),
    //         //                 pw.Text('Bill No: $invoiceNo',
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right),
    //         //               ]),
    //         //           pw.Divider(
    //         //             thickness: 1,
    //         //             color: PdfColors.grey,
    //         //           ),
    //         //           // Product Table Header
    //         //           pw.Table(
    //         //             columnWidths: {
    //         //               0: const pw.FixedColumnWidth(48), // Product Column
    //         //               1: const pw.FixedColumnWidth(25), // Quantity Column
    //         //               2: const pw.FixedColumnWidth(25), // MRP Column
    //         //               3: const pw.FixedColumnWidth(30), // Rate Column
    //         //               4: const pw.FixedColumnWidth(30), // Total Column
    //         //             },
    //         //             children: [
    //         //               pw.TableRow(
    //         //                 children: [
    //         //                   pw.Text('Product',
    //         //                       style: billText,
    //         //                       textAlign: pw.TextAlign.left),
    //         //                   pw.Text('Qty',
    //         //                       style: billText,
    //         //                       textAlign: pw.TextAlign.right),
    //         //                   pw.Text('MRP',
    //         //                       style: billText,
    //         //                       textAlign: pw.TextAlign.right),
    //         //                   pw.Text('Rate',
    //         //                       style: billText,
    //         //                       textAlign: pw.TextAlign.right),
    //         //                   pw.Text('Total',
    //         //                       style: billText,
    //         //                       textAlign: pw.TextAlign.right),
    //         //                 ],
    //         //               ),
    //         //             ],
    //         //           ),
    //         //           pw.Divider(thickness: 1, color: PdfColors.grey),
    //         //
    //         //           // Product List
    //         //           // pw.ListView.builder(
    //         //           //   itemCount: billingProvider.billingItems.length,
    //         //           //   direction: pw.Axis.vertical,
    //         //           //   itemBuilder: (context, index) {
    //         //           //     final billingItem = billingProvider.billingItems[index];
    //         //           //
    //         //           //     return pw.Table(
    //         //           //       columnWidths: {
    //         //           //         0: const pw.FixedColumnWidth(48),
    //         //           //         1: const pw.FixedColumnWidth(20),
    //         //           //         2: const pw.FixedColumnWidth(20),
    //         //           //         3: const pw.FixedColumnWidth(25),
    //         //           //         4: const pw.FixedColumnWidth(25),
    //         //           //       },
    //         //           //       children: [
    //         //           //         pw.TableRow(
    //         //           //           children: [
    //         //           //             pw.Text(
    //         //           //               billingItem.productTitle,
    //         //           //               style: simpleText,
    //         //           //               textAlign: pw.TextAlign.left,
    //         //           //             ),
    //         //           //             pw.Text(
    //         //           //               billingItem.quantity.toString(),
    //         //           //               style: simpleText,
    //         //           //               textAlign: pw.TextAlign.right,
    //         //           //             ),
    //         //           //             pw.Text(
    //         //           //               billingItem.mrpPerProduct().toStringAsFixed(1),
    //         //           //               style: simpleText,
    //         //           //               textAlign: pw.TextAlign.right,
    //         //           //             ),
    //         //           //             pw.Text(
    //         //           //               billingItem.outPricePerProduct().toStringAsFixed(1),
    //         //           //               style: simpleText,
    //         //           //               textAlign: pw.TextAlign.right,
    //         //           //             ),
    //         //           //             pw.Text(
    //         //           //               billingItem.calculateSubtotal().toStringAsFixed(1),
    //         //           //               style: simpleText,
    //         //           //               textAlign: pw.TextAlign.right,
    //         //           //             ),
    //         //           //           ],
    //         //           //         ),
    //         //           //       ],
    //         //           //     );
    //         //           //   },
    //         //           // ),
    //         //           ...billingProvider.billingItems.map((billingItem) {
    //         //
    //         //             return pw.Table(
    //         //               columnWidths: {
    //         //                 0: const pw.FixedColumnWidth(48),
    //         //                 1: const pw.FixedColumnWidth(25),
    //         //                 2: const pw.FixedColumnWidth(25),
    //         //                 3: const pw.FixedColumnWidth(30),
    //         //                 4: const pw.FixedColumnWidth(30),
    //         //               },
    //         //               children: [
    //         //                 pw.TableRow(
    //         //                   children: [
    //         //                     pw.Text(
    //         //                       "${billingItem.productTitle} ${billingItem.variationUnit}",
    //         //                       style: simpleText,
    //         //                       textAlign: pw.TextAlign.left,
    //         //                     ),
    //         //                    pw.Padding(
    //         //                        padding: pw.EdgeInsets.only(right: 5),
    //         //                      child:  pw.Text(
    //         //                        billingItem.product.isLoose == '1'
    //         //                            ? (billingItem.variation / 1000).toStringAsFixed(2) // loose product → Kg format
    //         //                            : billingItem.quantity.toString(),                 // regular product → count
    //         //                        style: simpleText,
    //         //                        textAlign: pw.TextAlign.right,
    //         //                      ),
    //         //                    ),
    //         //
    //         //                  pw.Padding(padding: pw.EdgeInsets.only(right: 5),
    //         //                    child:pw.Text(
    //         //                      billingItem
    //         //                          .mrpPerProduct()
    //         //                          .toStringAsFixed(1),
    //         //                      style: simpleText,
    //         //                      textAlign: pw.TextAlign.right,
    //         //                    ),
    //         //                  ),
    //         //                     pw.Padding(padding: pw.EdgeInsets.only(right: 5),
    //         //                       child: pw.Text(
    //         //                       billingItem.outPricePerProduct().toStringAsFixed(1),
    //         //                       style: simpleText,
    //         //                       textAlign: pw.TextAlign.right,
    //         //                     ),),
    //         //                     pw.Padding(padding: pw.EdgeInsets.only(right: 5),
    //         //                       child:
    //         //                     pw.Text(
    //         //                       billingItem
    //         //                           .calculateSubtotal()
    //         //                           .toStringAsFixed(1),
    //         //                       style: simpleText,
    //         //                       textAlign: pw.TextAlign.right,
    //         //                     ),)
    //         //                   ],
    //         //                 ),
    //         //               ],
    //         //             );
    //         //           }),
    //         //           pw.Divider(
    //         //             thickness: 1,
    //         //             color: PdfColors.grey,
    //         //           ),
    //         //       pw.Row(
    //         //               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //         //               children: [
    //         //                 pw.Text(
    //         //                   'Items : ${billingProvider.calculatedTotalProducts()}',
    //         //                   style: simpleText,
    //         //                 ),
    //         //                 pw.Text(
    //         //                   'Qty : ${billingProvider.calculatedTotalQuantity().toStringAsFixed(2)}',
    //         //                   style: simpleText,
    //         //                 ),
    //         //                 pw.Text(
    //         //                   'Grand Total : ₹${billingProvider.calculatedGrandTotal().toStringAsFixed(1)}',
    //         //                   style: billText,
    //         //                 ),
    //         //               ],
    //         //             ),
    //         //           pw.Row(
    //         //               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //         //               children: [
    //         //                 pw.Text(
    //         //                   'Received : ${displayReceived == "null" || displayReceived == "" ? displayOTotal : displayReceived}',
    //         //                   style: simpleText,
    //         //                 ),
    //         //                 // pw.Text(
    //         //                 //   'Pay Back : ${(displayReceived.isEmpty) ? '0' : displayReceived == displayOTotal ? "0" : ((double.tryParse(displayReceived) ?? 0) - (double.tryParse(displayOTotal) ?? 0)).toString().replaceAll(RegExp(r"\.0$"), "")}',
    //         //                 //   style: simpleText,
    //         //                 // )
    //         //                 pw.Text(
    //         //                   'Pay Back : ${(displayReceived.isEmpty) ? '0' : displayReceived == displayOTotal ? '0' : _formatPayback(double.tryParse(displayReceived) ?? 0, double.tryParse(displayOTotal) ?? 0)}',
    //         //                   style: simpleText,
    //         //                 )
    //         //               ],
    //         //             ),
    //         //           pw.SizedBox(height: 8),
    //         //           billingProvider.selectedType == "Invoice"?pw.Align(
    //         //             alignment: pw.Alignment.center,
    //         //             child: pw.Text(
    //         //                 'Your Savings : ${billingProvider.calculateTotalDiscount()}',
    //         //                 style: billText),
    //         //           ):
    //         //           pw.Row(
    //         //               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //         //               children: [
    //         //                 pw.Column(children: [
    //         //                   pw.Text(
    //         //                     "SGST",
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right,
    //         //                   ),
    //         //                   pw.Text(
    //         //                     "CGST",
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right,
    //         //                   ),
    //         //                   pw.Text(
    //         //                     "ROUNDED OFF",
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right,
    //         //                   ),
    //         //                 ]),
    //         //                 pw.Column(children: [
    //         //                   pw.Text(
    //         //                     billingProvider.calculateTotalSGST().toString(),
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right,
    //         //                   ),
    //         //                   pw.Text(
    //         //                     billingProvider.calculateTotalCGST().toString(),
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right,
    //         //                   ),
    //         //                   pw.Text(
    //         //                     billingProvider.calculateRoundOff().toString(),
    //         //                     style: simpleText,
    //         //                     textAlign: pw.TextAlign.right,
    //         //                   ),
    //         //                 ])
    //         //               ]),
    //         //           pw.Divider(
    //         //             thickness: 1,
    //         //             color: PdfColors.grey,
    //         //           ),
    //         //           pw.Align(
    //         //             alignment: pw.Alignment.center,
    //         //             child: pw.Text(ProjectData.billFooter,
    //         //                 style: const pw.TextStyle(
    //         //                   fontSize: 12,
    //         //                   color: PdfColors.black,
    //         //                 ),
    //         //                 textAlign: pw.TextAlign.center),
    //         //           ),
    //         //           pw.Divider(
    //         //             thickness: 1,
    //         //             color: PdfColors.grey,
    //         //           ),
    //         //         ],
    //         //       ));
    //
    //       pw.Container(
    //           width: double.infinity, // very important
    //           padding: const pw.EdgeInsets.all(8),
    //           alignment: pw.Alignment.topCenter,
    //         child: pw.Column(
    //           // mainAxisAlignment: pw.MainAxisAlignment.center,
    //           children: [
    //             pw.Text(ProjectData.billTitle,
    //                 style: pw.TextStyle(
    //                     fontSize: 14, fontWeight: FontWeight.bold),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Text("97G/4, TEACHERS COLONY",
    //                 style: const pw.TextStyle(fontSize: 10),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Text("PALAYAMKOTTAI ROAD,",
    //                 style: const pw.TextStyle(fontSize: 10),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Text("TUTICORIN - 628008",
    //                 style: const pw.TextStyle(fontSize: 10),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Text("PHONE 0461-2311917",
    //                 style: const pw.TextStyle(fontSize: 10),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Text("GSTIN/UIN : 33APGPS9030K1ZM",
    //                 style: const pw.TextStyle(fontSize: 10),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Text("State Name : Tamil Nadu, Code : 33",
    //                 style: const pw.TextStyle(fontSize: 10),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Container(
    //                 width: double.infinity,
    //                 height: 1,
    //                 color: PdfColors.grey),
    //             // pw.Divider(
    //             //   thickness: 1,
    //             //   color: PdfColors.grey,
    //             // ),
    //             pw.Text("INVOICE",
    //                 style: pw.TextStyle(
    //                     fontSize: 13, fontWeight: FontWeight.normal),
    //                 textAlign: pw.TextAlign.center),
    //             pw.Row(
    //                 crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Column(
    //                       crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                       children: [
    //                         pw.Text("BILL No",
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.start),
    //                         pw.Text("Customer Name",
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.start),
    //                       ]),
    //                   pw.Column(
    //                       crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                       children: [
    //                         pw.Text(' : $invoiceNo',
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.right),
    //                         pw.Text(
    //                             ' : ${customerProvider.selectedCustomerName}',
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.right),
    //                         // pw.Text(
    //                         //     'Counter : ${billingProvider.cashierNameController.text.isNotEmpty ? billingProvider.cashierNameController.text.trim() :
    //                         //     localData.customerName}'
    //                         //         '\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.now())}',
    //                         //     style: simpleText),
    //                         // pw.Text(
    //                         //     'Cust.Name: ${customerProvider.selectedCustomerName}',
    //                         //     style: simpleText),
    //                         // pw.Text(
    //                         //     'Cust. Address: ${customerProvider.customerAddressController.text.trim()}',
    //                         //     style: simpleText,
    //                         //     maxLines: 2
    //                         // )
    //                       ]),
    //                   pw.Text(
    //                       'Date : ${DateFormat('dd-MM-yyyy').format(DateTime.now())}',
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right),
    //                 ]),
    //             pw.Divider(
    //               thickness: 1,
    //               color: PdfColors.grey,
    //             ),
    //             // Product Table Header
    //             pw.Table(
    //               columnWidths: {
    //                 0: const pw.FixedColumnWidth(15),
    //                 1: const pw.FixedColumnWidth(48), // Product Column
    //                 2: const pw.FixedColumnWidth(20), // Quantity Column
    //                 3: const pw.FixedColumnWidth(20), // MRP Column
    //                 4: const pw.FixedColumnWidth(25), // Rate Column
    //                 5: const pw.FixedColumnWidth(25), // Total Column
    //               },
    //               children: [
    //                 pw.TableRow(
    //                   children: [
    //                     pw.Text('No',
    //                         style: billText, textAlign: pw.TextAlign.left),
    //                     pw.Text('Product',
    //                         style: billText, textAlign: pw.TextAlign.left),
    //                     pw.Text('Qty',
    //                         style: billText, textAlign: pw.TextAlign.right),
    //                     pw.Text('MRP',
    //                         style: billText, textAlign: pw.TextAlign.right),
    //                     pw.Text('Rate',
    //                         style: billText, textAlign: pw.TextAlign.right),
    //                     pw.Text('Total',
    //                         style: billText, textAlign: pw.TextAlign.right),
    //                   ],
    //                 ),
    //               ],
    //             ),
    //             pw.Divider(thickness: 1, color: PdfColors.grey),
    //             // Product List
    //             pw.Column(
    //               children: billingProvider.billingItems.map((billingItem) {
    //                 return pw.Table(
    //                   columnWidths: {
    //                     0: const pw.FixedColumnWidth(15),
    //                     1: const pw.FixedColumnWidth(48), // Product Column
    //                     2: const pw.FixedColumnWidth(20), // Quantity Column
    //                     3: const pw.FixedColumnWidth(20), // MRP Column
    //                     4: const pw.FixedColumnWidth(25), // Rate Column
    //                     5: const pw.FixedColumnWidth(25), // Total Column
    //                   },
    //                   children: [
    //                     pw.TableRow(
    //                       children: [
    //                         pw.Text(
    //                           billingItem.productTitle.isNotEmpty
    //                               ? '${serial++}'
    //                               : "",
    //                           style: simpleText,
    //                         ),
    //                         pw.Text(
    //                           billingItem.productTitle.isNotEmpty
    //                               ? "${billingItem.productTitle}/${billingItem.proController!.text}"
    //                               : billingItem.productTitle,
    //                           style: simpleText,
    //                           textAlign: pw.TextAlign.left,
    //                         ),
    //                         pw.Text(
    //                           billingItem.productTitle.isNotEmpty
    //                               ? billingItem.quantity.toString()
    //                               : "",
    //                           style: simpleText,
    //                           textAlign: pw.TextAlign.right,
    //                         ),
    //                         pw.Text(
    //                           billingItem.productTitle.isNotEmpty
    //                               ? billingItem
    //                               .mrpPerProduct()
    //                               .toStringAsFixed(1)
    //                               : "",
    //                           style: simpleText,
    //                           textAlign: pw.TextAlign.right,
    //                         ),
    //                         pw.Text(
    //                           billingItem.productTitle.isNotEmpty
    //                               ? billingItem
    //                               .outPricePerProduct()
    //                               .toStringAsFixed(1)
    //                               : "",
    //                           style: simpleText,
    //                           textAlign: pw.TextAlign.right,
    //                         ),
    //                         pw.Text(
    //                           billingItem.productTitle.isNotEmpty
    //                               ? billingItem
    //                               .calculateSubtotal()
    //                               .toStringAsFixed(1)
    //                               : "",
    //                           style: simpleText,
    //                           textAlign: pw.TextAlign.right,
    //                         ),
    //                       ],
    //                     ),
    //                   ],
    //                 );
    //               }).toList(),
    //             ),
    //             pw.SizedBox(height: 20),
    //             pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Column(children: [
    //                     pw.Text(
    //                       "SGST",
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                     pw.Text(
    //                       "CGST",
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                     pw.Text(
    //                       "ROUNDED OFF",
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                   ]),
    //                   pw.Column(children: [
    //                     pw.Text(
    //                       billingProvider.calculateTotalSGST().toString(),
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                     pw.Text(
    //                       billingProvider.calculateTotalCGST().toString(),
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                     pw.Text(
    //                       billingProvider.calculateRoundOff().toString(),
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                   ])
    //                 ]),
    //             pw.Spacer(),
    //             pw.Divider(
    //               thickness: 1,
    //               color: PdfColors.grey,
    //             ),
    //             pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Text(
    //                       'Items : ${billingProvider.calculateTotalItems()}',
    //                       style: simpleText),
    //                   pw.Text(
    //                       'Grand Total : ${billingProvider.calculatedGrandTotal().toStringAsFixed(1)}',
    //                       style: billTextBold)
    //                 ]),
    //             // pw.SizedBox(height: 8),
    //             // pw.Align(
    //             //   alignment: pw.Alignment.center,
    //             //   child: pw.Text(
    //             //       'Your Savings : ${billingProvider.calculateTotalDiscount()}',
    //             //       style: billText
    //             //   ),
    //             // ),
    //             // pw.Divider(
    //             //   thickness: 1,
    //             //   color: PdfColors.grey,
    //             // ),
    //             pw.SizedBox(height: 5),
    //             pw.Align(
    //               alignment: pw.Alignment.centerLeft,
    //               child: pw.Text(
    //                   "${NumberToWordsEnglish.convert(int.parse(billingProvider.calculatedGrandTotal().toString()))} ONLY.",
    //                   style: pw.TextStyle(
    //                       color: PdfColors.black,
    //                       fontSize: 14,
    //                       fontWeight: pw.FontWeight.bold)),
    //             ),
    //             pw.SizedBox(height: 10),
    //             pw.Align(
    //               alignment: pw.Alignment.center,
    //               child: pw.Text(
    //                   'We declare that this invoice shows the actual price of the goods described and that all particulars are true and correct.',
    //                   // 'For Order WhatsApp : #1234567890\nThanks for Shopping!\nVisit Us Again.',
    //                   style: simpleText,
    //                   textAlign: pw.TextAlign.start),
    //             ),
    //           ],
    //         )
    //       );
    //     },
    //   ),
    // );
    // billingProvider.selectedSize=="A5"?
    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.symmetric(horizontal: 2),
        build: (pw.Context context) {
          return pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// 🔹 HEADER
                pw.Text(
                  ProjectData.billTitle,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 18,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  ProjectData.billAddress,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                  textAlign: pw.TextAlign.center,
                ),

                pw.SizedBox(height: 10),

                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Counter: ${billingProvider.cashierNameController.text.isNotEmpty
                          ? billingProvider.cashierNameController.text.trim()
                          : localData.customerName}\n'
                          '${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.now())}',
                      style: simpleText
                    ),
                    pw.Text(
                      'Bill No: $invoiceNo',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,

                      ),
                    ),
                  ],
                ),

                pw.Divider(
                  thickness: 1,
                  color: PdfColors.grey,
                ),

                /// 🔹 TABLE HEADER
                pw.Table(
                  columnWidths: {
                    0: const pw.FixedColumnWidth(48), // Product Column
                    1: const pw.FixedColumnWidth(25), // Quantity Column
                    2: const pw.FixedColumnWidth(30), // MRP Column
                    3: const pw.FixedColumnWidth(35), // Rate Column
                    //4: const pw.FixedColumnWidth(30), // Total Column
                  },
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Text('Product',
                            style:pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 15
                            ),
                            textAlign: pw.TextAlign.left),
                        pw.Text('SqFt',
                            style:pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 15
                            ),
                            textAlign: pw.TextAlign.right),
                        pw.Text('Size',
                            style:pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 15
                            ),
                            textAlign: pw.TextAlign.right),
                        // pw.Text('Rate',
                        //     style: billText,
                        //     textAlign: pw.TextAlign.right),
                        pw.Text('Total',
                            style:pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 15
                            ),
                            textAlign: pw.TextAlign.right),
                      ],
                    ),
                  ],
                ),

                pw.Divider(thickness: 1, color: PdfColors.grey),

                /// 🔹 PRODUCT ROWS (LOGIC UNCHANGED)
                ...billingProvider.billingItems.map((billingItem) {
                  return pw.Table(
                    columnWidths: {
                      0: const pw.FixedColumnWidth(48),
                      1: const pw.FixedColumnWidth(25),
                      2: const pw.FixedColumnWidth(30),
                      3: const pw.FixedColumnWidth(35),
                    },
                    children: [
                      pw.TableRow(
                        children: [
                          pw.Text(
                            billingItem.productTitle,
                            style: simpleText,
                            textAlign: pw.TextAlign.left,
                          ),
                  pw.Padding(padding: pw.EdgeInsets.only(right: 2),
                    child: pw.Text(
                            billingItem.product.isLoose == '1'
                                ? (billingItem.variation / 1000).toStringAsFixed(2)
                                : billingItem.quantity.toString(),
                            textAlign: pw.TextAlign.right,
                            style: simpleText
                          ),),
                  pw.Padding(padding: pw.EdgeInsets.only(right: 5),
                       child:  pw.Text(
                            billingItem.sizeController.text,
                            textAlign: pw.TextAlign.right,
                            style: simpleText
                          ),),
                          pw.Text(
                            billingItem.calculateSqft().toStringAsFixed(1),
                            textAlign: pw.TextAlign.right,
                            style: simpleText
                          ),
                        ],
                      ),
                    ],
                  );
                }),

                pw.Divider(
                  thickness: 1,
                  color: PdfColors.grey,
                ),

                /// 🔹 TOTAL SECTION
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Items : ${billingProvider.calculatedTotalProducts()}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
                    ),
                    pw.Text(
                      'SqFt : ${billingProvider.calculatedTotalQuantity().toStringAsFixed(0)}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
                    ),
                    pw.Text(
                      'Grand Total : ${billingProvider.getFinalAmount().toStringAsFixed(1)}',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 14,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ],
                ),





                pw.SizedBox(height: 10),

                /// 🔹 EXTRA AMOUNTS (LOGIC SAME)
                if (billingProvider.getOnlyPouchAmount().toString() != "0")
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Pouch Amount",
                          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.right,),
                      pw.Text(billingProvider.getOnlyPouchAmount().toString(),
                        style:pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12
                        ),
                        textAlign: pw.TextAlign.right,),
                    ],
                  ),

                if (billingProvider.getOnlyLaminationAmount().toString() != "0")
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Lamination Amount",
                          style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),textAlign: pw.TextAlign.right,),
                      pw.Text(billingProvider.getOnlyLaminationAmount().toString(),
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 12),
                        textAlign: pw.TextAlign.right,),
                    ],
                  ),

                if (billingProvider.getGstAmount().toString() != "0")
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total GST Amount",
                          style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.right,),
                      pw.Text(billingProvider.getGstAmount().toString(),
                        style: simpleText,
                        textAlign: pw.TextAlign.right,),
                    ],
                  ),
                pw.Spacer(),
                pw.Divider(
                  thickness: 1,
                  color: PdfColors.grey,
                ),
                pw.Align(
                  //   alignment: pw.Alignment.centerRight,
                  //   child: pw.Text(ProjectData.billFooter,
                  //       style: const pw.TextStyle(
                  //         fontSize: 12,
                  //         color: PdfColors.black,
                  //       ),
                  //       textAlign: pw.TextAlign.center),
                  alignment: pw.Alignment.centerRight,
                  child:pw.Text(
                      billingProvider.getFinalAmount().toStringAsFixed(1),
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 15,
                      )
                  ),),pw.SizedBox(height: 5),
                /// 🔹 FOOTER
                pw.Align(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Text(
                    "${capitalizeEachWord(
                      NumberToWordsEnglish.convert(
                        int.parse(billingProvider.getFinalAmount().toString()),
                      ),
                    )} ONLY.",
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                pw.SizedBox(height: 10),

                pw.Align(
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                      'We declare that this invoice shows the actual price of the goods described and that all particulars are true and correct.',
                      style:pw.TextStyle(
                        // fontWeight: pw.FontWeight.bold,
                          fontSize: 12
                      ),
                      textAlign: pw.TextAlign.start),
                ),
                pw.Divider(
                  thickness: 1,
                  color: PdfColors.grey,
                ),

              ],
            ),
          );
        },
      ),
    );

    // doc.addPage(
    //   pw.Page(
    //     pageFormat: getPageFormat(billingProvider.selectedSize),
    //     margin: const pw.EdgeInsets.symmetric(horizontal: 2),
    //     build: (pw.Context context) {
    //       return pw.Container(
    //           width: double.infinity, // very important
    //           padding: const pw.EdgeInsets.all(8),
    //           alignment: pw.Alignment.topCenter,
    //           child: pw.Column(
    //             mainAxisAlignment: pw.MainAxisAlignment.center,
    //             children: [
    //               pw.Text(ProjectData.billTitle,
    //                   style: const pw.TextStyle(
    //                     fontSize: 14,
    //                   ),
    //                   textAlign: pw.TextAlign.center),
    //               pw.Text(ProjectData.billAddress,
    //                   style: const pw.TextStyle(fontSize: 10),
    //                   textAlign: pw.TextAlign.center),
    //               pw.SizedBox(height: 10),
    //               pw.Row(
    //                   crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     pw.Column(
    //                         crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                         children: [
    //                           pw.Text(
    //                               'Counter : ${billingProvider.cashierNameController.text.isNotEmpty ? billingProvider.cashierNameController.text.trim() : localData.customerName}'
    //                               // '${controller.counter ?? 'C1'}'
    //                                   '\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.now())}',
    //                               style: simpleText),
    //                           // pw.Text(
    //                           //     'Cust.Name: ${customerProvider.selectedCustomerName}',
    //                           //     style: simpleText),
    //                           // pw.Text(
    //                           //   'Cust. Address: ${customerProvider.customerAddressController.text.trim()}',
    //                           //   style: simpleText,
    //                           //   maxLines: 2,
    //                           // )
    //                         ]),
    //                     pw.Text('Bill No: $invoiceNo',
    //                         style: simpleText,
    //                         textAlign: pw.TextAlign.right),
    //                   ]),
    //               pw.Divider(
    //                 thickness: 1,
    //                 color: PdfColors.grey,
    //               ),
    //               // Product Table Header
    //               pw.Table(
    //                 columnWidths: {
    //                   0: const pw.FixedColumnWidth(48), // Product Column
    //                   1: const pw.FixedColumnWidth(25), // Quantity Column
    //                   2: const pw.FixedColumnWidth(25), // MRP Column
    //                   3: const pw.FixedColumnWidth(30), // Rate Column
    //                   4: const pw.FixedColumnWidth(30), // Total Column
    //                 },
    //                 children: [
    //                   pw.TableRow(
    //                     children: [
    //                       pw.Text('Product',
    //                           style: billText,
    //                           textAlign: pw.TextAlign.left),
    //                       pw.Text('SqFt',
    //                           style: billText,
    //                           textAlign: pw.TextAlign.right),
    //                       pw.Text('Size',
    //                           style: billText,
    //                           textAlign: pw.TextAlign.right),
    //                       pw.Text('Rate',
    //                           style: billText,
    //                           textAlign: pw.TextAlign.right),
    //                       pw.Text('Total',
    //                           style: billText,
    //                           textAlign: pw.TextAlign.right),
    //                     ],
    //                   ),
    //                 ],
    //               ),
    //               pw.Divider(thickness: 1, color: PdfColors.grey),
    //
    //               // Product List
    //               // pw.ListView.builder(
    //               //   itemCount: billingProvider.billingItems.length,
    //               //   direction: pw.Axis.vertical,
    //               //   itemBuilder: (context, index) {
    //               //     final billingItem = billingProvider.billingItems[index];
    //               //
    //               //     return pw.Table(
    //               //       columnWidths: {
    //               //         0: const pw.FixedColumnWidth(48),
    //               //         1: const pw.FixedColumnWidth(20),
    //               //         2: const pw.FixedColumnWidth(20),
    //               //         3: const pw.FixedColumnWidth(25),
    //               //         4: const pw.FixedColumnWidth(25),
    //               //       },
    //               //       children: [
    //               //         pw.TableRow(
    //               //           children: [
    //               //             pw.Text(
    //               //               billingItem.productTitle,
    //               //               style: simpleText,
    //               //               textAlign: pw.TextAlign.left,
    //               //             ),
    //               //             pw.Text(
    //               //               billingItem.quantity.toString(),
    //               //               style: simpleText,
    //               //               textAlign: pw.TextAlign.right,
    //               //             ),
    //               //             pw.Text(
    //               //               billingItem.mrpPerProduct().toStringAsFixed(1),
    //               //               style: simpleText,
    //               //               textAlign: pw.TextAlign.right,
    //               //             ),
    //               //             pw.Text(
    //               //               billingItem.outPricePerProduct().toStringAsFixed(1),
    //               //               style: simpleText,
    //               //               textAlign: pw.TextAlign.right,
    //               //             ),
    //               //             pw.Text(
    //               //               billingItem.calculateSubtotal().toStringAsFixed(1),
    //               //               style: simpleText,
    //               //               textAlign: pw.TextAlign.right,
    //               //             ),
    //               //           ],
    //               //         ),
    //               //       ],
    //               //     );
    //               //   },
    //               // ),
    //               ...billingProvider.billingItems.map((billingItem) {
    //
    //                 return pw.Table(
    //                   columnWidths: {
    //                     0: const pw.FixedColumnWidth(48),
    //                     1: const pw.FixedColumnWidth(25),
    //                     2: const pw.FixedColumnWidth(25),
    //                     3: const pw.FixedColumnWidth(30),
    //                     4: const pw.FixedColumnWidth(30),
    //                   },
    //                   children: [
    //                     pw.TableRow(
    //                       children: [
    //                         pw.Text(
    //                           "${billingItem.productTitle} ${billingItem.variationUnit}",
    //                           style: simpleText,
    //                           textAlign: pw.TextAlign.left,
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(right: 5),
    //                           child:  pw.Text(
    //                             billingItem.product.isLoose == '1'
    //                                 ? (billingItem.variation / 1000).toStringAsFixed(2) // loose product → Kg format
    //                                 : billingItem.quantity.toString(),                 // regular product → count
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.right,
    //                           ),
    //                         ),
    //
    //                         pw.Padding(padding: pw.EdgeInsets.only(right: 5),
    //                           child:pw.Text(
    //                             billingItem.sizeController.text,
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.right,
    //                           ),
    //                         ),
    //                         pw.Padding(padding: pw.EdgeInsets.only(right: 5),
    //                           child: pw.Text(
    //                             billingItem.rateController.text,
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.right,
    //                           ),),
    //                         pw.Padding(padding: pw.EdgeInsets.only(right: 5),
    //                           child: pw.Text(
    //                             billingItem.calculateSqft().toStringAsFixed(1),
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.right,
    //                           ),)
    //                       ],
    //                     ),
    //                   ],
    //                 );
    //               }),
    //               pw.Divider(
    //                 thickness: 1,
    //                 color: PdfColors.grey,
    //               ),
    //               pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Text(
    //                     'Items : ${billingProvider.calculatedTotalProducts()}',
    //                     style: simpleText,
    //                   ),
    //                   pw.Text(
    //                     'SqFt : ${billingProvider.calculatedTotalQuantity().toStringAsFixed(0)}',
    //                     style: simpleText,
    //                   ),
    //                   pw.Text(
    //                     'Grand Total : ₹${billingProvider.getFinalAmount().toStringAsFixed(1)}',
    //                     style: billText,
    //                   ),
    //                 ],
    //               ),
    //               pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Text(
    //                     'Received : ${displayReceived == "null" || displayReceived == "" ? displayOTotal : displayReceived}',
    //                     style: simpleText,
    //                   ),
    //                   // pw.Text(
    //                   //   'Pay Back : ${(displayReceived.isEmpty) ? '0' : displayReceived == displayOTotal ? "0" : ((double.tryParse(displayReceived) ?? 0) - (double.tryParse(displayOTotal) ?? 0)).toString().replaceAll(RegExp(r"\.0$"), "")}',
    //                   //   style: simpleText,
    //                   // )
    //                   pw.Text(
    //                     'Pay Back : ${(displayReceived.isEmpty) ? '0' : displayReceived == displayOTotal ? '0' : _formatPayback(double.tryParse(displayReceived) ?? 0, double.tryParse(displayOTotal) ?? 0)}',
    //                     style: simpleText,
    //                   )
    //                 ],
    //               ),
    //               pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Text(
    //                     "Total Pouch Amount",
    //                     style: simpleText,
    //                     textAlign: pw.TextAlign.right,
    //                   ),
    //                   pw.Text(
    //                     billingProvider.getOnlyPouchAmount().toString(),
    //                     style: simpleText,
    //                     textAlign: pw.TextAlign.right,
    //                   ),
    //                 ],
    //               ),
    //               pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   pw.Text(
    //                     "Total Lamination Amount",
    //                     style: simpleText,
    //                     textAlign: pw.TextAlign.right,
    //                   ),
    //                   pw.Text(
    //                     billingProvider.getOnlyLaminationAmount().toString(),
    //                     style: simpleText,
    //                     textAlign: pw.TextAlign.right,
    //                   ),
    //                 ],
    //               ),
    //               // Only when GST Enabled show this block
    //               if (billingProvider.getGstAmount().toString() != "0")
    //                 pw.Row(
    //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     pw.Text(
    //                       "Total GST Amount",
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                     pw.Text(
    //                       billingProvider.getGstAmount().toString(),
    //                       style: simpleText,
    //                       textAlign: pw.TextAlign.right,
    //                     ),
    //                   ],
    //                 ),
    //               // pw.Row(
    //               //     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //               //     children: [
    //               //       pw.Column(children: [
    //               //         pw.Text(
    //               //           "Total Pouch Amount",
    //               //           style: simpleText,
    //               //           textAlign: pw.TextAlign.right,
    //               //         ),
    //               //         pw.Text(
    //               //           "Total  Gst Amount",
    //               //           style: simpleText,
    //               //           textAlign: pw.TextAlign.right,
    //               //         ),
    //               //       ]),
    //               //       pw.Column(children: [
    //               //         pw.Text(
    //               //           billingProvider.getOnlyPouchAmount().toString(),
    //               //           style: simpleText,
    //               //           textAlign: pw.TextAlign.right,
    //               //         ),
    //               //         pw.Text(
    //               //           billingProvider.getGstAmount().toString(),
    //               //           style: simpleText,
    //               //           textAlign: pw.TextAlign.right,
    //               //         ),
    //               //       ])
    //               //     ]),
    //               pw.SizedBox(height: 8),
    //               billingProvider.selectedType == "Invoice"?pw.Align(
    //                 alignment: pw.Alignment.center,
    //                 child: pw.Text(
    //                     'Your Savings : ${billingProvider.calculateTotalDiscount()}',
    //                     style: billText),
    //               ):
    //               pw.Row(
    //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     pw.Column(children: [
    //                       pw.Text(
    //                         "Total Pouch Amount",
    //                         style: simpleText,
    //                         textAlign: pw.TextAlign.right,
    //                       ),
    //                       pw.Text(
    //                         "Total  Gst Amount",
    //                         style: simpleText,
    //                         textAlign: pw.TextAlign.right,
    //                       ),
    //                     ]),
    //                     pw.Column(children: [
    //                       pw.Text(
    //                         pouchOnlyTotal.toString(),
    //                         style: simpleText,
    //                         textAlign: pw.TextAlign.right,
    //                       ),
    //                       pw.Text(
    //                         billingProvider.getGstAmount().toString(),
    //                         style: simpleText,
    //                         textAlign: pw.TextAlign.right,
    //                       ),
    //                     ])
    //                   ]),
    //               pw.Divider(
    //                 thickness: 1,
    //                 color: PdfColors.grey,
    //               ),
    //               pw.Align(
    //                 alignment: pw.Alignment.center,
    //                 child: pw.Text(ProjectData.billFooter,
    //                     style: const pw.TextStyle(
    //                       fontSize: 12,
    //                       color: PdfColors.black,
    //                     ),
    //                     textAlign: pw.TextAlign.center),
    //               ),
    //               pw.Divider(
    //                 thickness: 1,
    //                 color: PdfColors.grey,
    //               ),
    //             ],
    //           ));
    //
    //       // pw.Container(
    //       //     width: double.infinity, // very important
    //       //     padding: const pw.EdgeInsets.all(8),
    //       //     alignment: pw.Alignment.topCenter,
    //       //   child: pw.Column(
    //       //     // mainAxisAlignment: pw.MainAxisAlignment.center,
    //       //     children: [
    //       //       pw.Text(ProjectData.billTitle,
    //       //           style: pw.TextStyle(
    //       //               fontSize: 14, fontWeight: FontWeight.bold),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Text("97G/4, TEACHERS COLONY",
    //       //           style: const pw.TextStyle(fontSize: 10),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Text("PALAYAMKOTTAI ROAD,",
    //       //           style: const pw.TextStyle(fontSize: 10),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Text("TUTICORIN - 628008",
    //       //           style: const pw.TextStyle(fontSize: 10),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Text("PHONE 0461-2311917",
    //       //           style: const pw.TextStyle(fontSize: 10),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Text("GSTIN/UIN : 33APGPS9030K1ZM",
    //       //           style: const pw.TextStyle(fontSize: 10),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Text("State Name : Tamil Nadu, Code : 33",
    //       //           style: const pw.TextStyle(fontSize: 10),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Container(
    //       //           width: double.infinity,
    //       //           height: 1,
    //       //           color: PdfColors.grey),
    //       //       // pw.Divider(
    //       //       //   thickness: 1,
    //       //       //   color: PdfColors.grey,
    //       //       // ),
    //       //       pw.Text("INVOICE",
    //       //           style: pw.TextStyle(
    //       //               fontSize: 13, fontWeight: FontWeight.normal),
    //       //           textAlign: pw.TextAlign.center),
    //       //       pw.Row(
    //       //           crossAxisAlignment: pw.CrossAxisAlignment.start,
    //       //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //       //           children: [
    //       //             pw.Column(
    //       //                 crossAxisAlignment: pw.CrossAxisAlignment.start,
    //       //                 children: [
    //       //                   pw.Text("BILL No",
    //       //                       style: simpleText,
    //       //                       textAlign: pw.TextAlign.start),
    //       //                   pw.Text("Customer Name",
    //       //                       style: simpleText,
    //       //                       textAlign: pw.TextAlign.start),
    //       //                 ]),
    //       //             pw.Column(
    //       //                 crossAxisAlignment: pw.CrossAxisAlignment.start,
    //       //                 children: [
    //       //                   pw.Text(' : $invoiceNo',
    //       //                       style: simpleText,
    //       //                       textAlign: pw.TextAlign.right),
    //       //                   pw.Text(
    //       //                       ' : ${customerProvider.selectedCustomerName}',
    //       //                       style: simpleText,
    //       //                       textAlign: pw.TextAlign.right),
    //       //                   // pw.Text(
    //       //                   //     'Counter : ${billingProvider.cashierNameController.text.isNotEmpty ? billingProvider.cashierNameController.text.trim() :
    //       //                   //     localData.customerName}'
    //       //                   //         '\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.now())}',
    //       //                   //     style: simpleText),
    //       //                   // pw.Text(
    //       //                   //     'Cust.Name: ${customerProvider.selectedCustomerName}',
    //       //                   //     style: simpleText),
    //       //                   // pw.Text(
    //       //                   //     'Cust. Address: ${customerProvider.customerAddressController.text.trim()}',
    //       //                   //     style: simpleText,
    //       //                   //     maxLines: 2
    //       //                   // )
    //       //                 ]),
    //       //             pw.Text(
    //       //                 'Date : ${DateFormat('dd-MM-yyyy').format(DateTime.now())}',
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right),
    //       //           ]),
    //       //       pw.Divider(
    //       //         thickness: 1,
    //       //         color: PdfColors.grey,
    //       //       ),
    //       //       // Product Table Header
    //       //       pw.Table(
    //       //         columnWidths: {
    //       //           0: const pw.FixedColumnWidth(15),
    //       //           1: const pw.FixedColumnWidth(48), // Product Column
    //       //           2: const pw.FixedColumnWidth(20), // Quantity Column
    //       //           3: const pw.FixedColumnWidth(20), // MRP Column
    //       //           4: const pw.FixedColumnWidth(25), // Rate Column
    //       //           5: const pw.FixedColumnWidth(25), // Total Column
    //       //         },
    //       //         children: [
    //       //           pw.TableRow(
    //       //             children: [
    //       //               pw.Text('No',
    //       //                   style: billText, textAlign: pw.TextAlign.left),
    //       //               pw.Text('Product',
    //       //                   style: billText, textAlign: pw.TextAlign.left),
    //       //               pw.Text('Qty',
    //       //                   style: billText, textAlign: pw.TextAlign.right),
    //       //               pw.Text('MRP',
    //       //                   style: billText, textAlign: pw.TextAlign.right),
    //       //               pw.Text('Rate',
    //       //                   style: billText, textAlign: pw.TextAlign.right),
    //       //               pw.Text('Total',
    //       //                   style: billText, textAlign: pw.TextAlign.right),
    //       //             ],
    //       //           ),
    //       //         ],
    //       //       ),
    //       //       pw.Divider(thickness: 1, color: PdfColors.grey),
    //       //       // Product List
    //       //       pw.Column(
    //       //         children: billingProvider.billingItems.map((billingItem) {
    //       //           return pw.Table(
    //       //             columnWidths: {
    //       //               0: const pw.FixedColumnWidth(15),
    //       //               1: const pw.FixedColumnWidth(48), // Product Column
    //       //               2: const pw.FixedColumnWidth(20), // Quantity Column
    //       //               3: const pw.FixedColumnWidth(20), // MRP Column
    //       //               4: const pw.FixedColumnWidth(25), // Rate Column
    //       //               5: const pw.FixedColumnWidth(25), // Total Column
    //       //             },
    //       //             children: [
    //       //               pw.TableRow(
    //       //                 children: [
    //       //                   pw.Text(
    //       //                     billingItem.productTitle.isNotEmpty
    //       //                         ? '${serial++}'
    //       //                         : "",
    //       //                     style: simpleText,
    //       //                   ),
    //       //                   pw.Text(
    //       //                     billingItem.productTitle.isNotEmpty
    //       //                         ? "${billingItem.productTitle}/${billingItem.proController!.text}"
    //       //                         : billingItem.productTitle,
    //       //                     style: simpleText,
    //       //                     textAlign: pw.TextAlign.left,
    //       //                   ),
    //       //                   pw.Text(
    //       //                     billingItem.productTitle.isNotEmpty
    //       //                         ? billingItem.quantity.toString()
    //       //                         : "",
    //       //                     style: simpleText,
    //       //                     textAlign: pw.TextAlign.right,
    //       //                   ),
    //       //                   pw.Text(
    //       //                     billingItem.productTitle.isNotEmpty
    //       //                         ? billingItem
    //       //                         .mrpPerProduct()
    //       //                         .toStringAsFixed(1)
    //       //                         : "",
    //       //                     style: simpleText,
    //       //                     textAlign: pw.TextAlign.right,
    //       //                   ),
    //       //                   pw.Text(
    //       //                     billingItem.productTitle.isNotEmpty
    //       //                         ? billingItem
    //       //                         .outPricePerProduct()
    //       //                         .toStringAsFixed(1)
    //       //                         : "",
    //       //                     style: simpleText,
    //       //                     textAlign: pw.TextAlign.right,
    //       //                   ),
    //       //                   pw.Text(
    //       //                     billingItem.productTitle.isNotEmpty
    //       //                         ? billingItem
    //       //                         .calculateSubtotal()
    //       //                         .toStringAsFixed(1)
    //       //                         : "",
    //       //                     style: simpleText,
    //       //                     textAlign: pw.TextAlign.right,
    //       //                   ),
    //       //                 ],
    //       //               ),
    //       //             ],
    //       //           );
    //       //         }).toList(),
    //       //       ),
    //       //       pw.SizedBox(height: 20),
    //       //       pw.Row(
    //       //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //       //           children: [
    //       //             pw.Column(children: [
    //       //               pw.Text(
    //       //                 "SGST",
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right,
    //       //               ),
    //       //               pw.Text(
    //       //                 "CGST",
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right,
    //       //               ),
    //       //               pw.Text(
    //       //                 "ROUNDED OFF",
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right,
    //       //               ),
    //       //             ]),
    //       //             pw.Column(children: [
    //       //               pw.Text(
    //       //                 billingProvider.calculateTotalSGST().toString(),
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right,
    //       //               ),
    //       //               pw.Text(
    //       //                 billingProvider.calculateTotalCGST().toString(),
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right,
    //       //               ),
    //       //               pw.Text(
    //       //                 billingProvider.calculateRoundOff().toString(),
    //       //                 style: simpleText,
    //       //                 textAlign: pw.TextAlign.right,
    //       //               ),
    //       //             ])
    //       //           ]),
    //       //       pw.Spacer(),
    //       //       pw.Divider(
    //       //         thickness: 1,
    //       //         color: PdfColors.grey,
    //       //       ),
    //       //       pw.Row(
    //       //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //       //           children: [
    //       //             pw.Text(
    //       //                 'Items : ${billingProvider.calculateTotalItems()}',
    //       //                 style: simpleText),
    //       //             pw.Text(
    //       //                 'Grand Total : ${billingProvider.calculatedGrandTotal().toStringAsFixed(1)}',
    //       //                 style: billTextBold)
    //       //           ]),
    //       //       // pw.SizedBox(height: 8),
    //       //       // pw.Align(
    //       //       //   alignment: pw.Alignment.center,
    //       //       //   child: pw.Text(
    //       //       //       'Your Savings : ${billingProvider.calculateTotalDiscount()}',
    //       //       //       style: billText
    //       //       //   ),
    //       //       // ),
    //       //       // pw.Divider(
    //       //       //   thickness: 1,
    //       //       //   color: PdfColors.grey,
    //       //       // ),
    //       //       pw.SizedBox(height: 5),
    //       //       pw.Align(
    //       //         alignment: pw.Alignment.centerLeft,
    //       //         child: pw.Text(
    //       //             "${NumberToWordsEnglish.convert(int.parse(billingProvider.calculatedGrandTotal().toString()))} ONLY.",
    //       //             style: pw.TextStyle(
    //       //                 color: PdfColors.black,
    //       //                 fontSize: 14,
    //       //                 fontWeight: pw.FontWeight.bold)),
    //       //       ),
    //       //       pw.SizedBox(height: 10),
    //       //       pw.Align(
    //       //         alignment: pw.Alignment.center,
    //       //         child: pw.Text(
    //       //             'We declare that this invoice shows the actual price of the goods described and that all particulars are true and correct.',
    //       //             // 'For Order WhatsApp : #1234567890\nThanks for Shopping!\nVisit Us Again.',
    //       //             style: simpleText,
    //       //             textAlign: pw.TextAlign.start),
    //       //       ),
    //       //     ],
    //       //   )
    //       // );
    //     },
    //   ),
    // );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      usePrinterSettings: true,
      // format: getPageFormat(billingProvider.selectedSize),
    );
  }

  double _parseSizeValue(String value) {
    if (value.isEmpty) return 0;

    if (value.contains('*')) {
      final parts = value.split('*');
      if (parts.length == 2) {
        final w = double.tryParse(parts[0].trim()) ?? 0;
        final h = double.tryParse(parts[1].trim()) ?? 0;
        return w * h;
      }
    }
    return double.tryParse(value) ?? 0;
  }

  Future<void> printCustomBill(BuildContext context,
      {required OrderData data})
  async {
    List<BillingItem> billingItems = [];
    print("GST ${data.totalGst}");
    var products = data.productTitles.toString().split('||');
    var productQuantity = data.productQuantity.toString().split('||');
    var productMrp = data.productMrp.toString().split('||');
    var productOutPrice = data.productOutPrice.toString().split('||');
    var productUnit = data.productUnit.toString().split('||');
    var productLoose = data.productLoose.toString().split('||');
    var displayOTotal = data.oTotal.toString().replaceAll(RegExp(r"\.0$"), "");

    var displayReceived = data.receivedAmt.toString() == "0.0" || data.receivedAmt.toString() == "0"
        ? data.oTotal.toString()
        : data.receivedAmt.toString().replaceAll(RegExp(r"\.0$"), "");

    for (var i = 0; i < products.length; i++) {
      billingItems.add(BillingItem(
          id: productLoose[i],
          product: ProductData(),
          productTitle: products[i],
          variation: double.parse(productMrp[i]),
          variationUnit: productUnit[i],
          quantity: int.parse(productQuantity[i]),
          outPrice: productOutPrice[i],
          pouchQuantity: 1,
          lamination: 0
      ));
    }
    var pdfFontTheme = pw.ThemeData.withFont(
        base: Font.ttf(
            await rootBundle.load("assets/fonts/RedditSans-Regular.ttf")));

    if (!context.mounted) return;
    // final billingProvider = Provider.of<BillingProvider>(context, listen: false);

    final doc = pw.Document(
      theme: pdfFontTheme,
    );
    final  pageFormat = PdfPageFormat.a5;

    // final pageFormat = PdfPageFormat(148 * PdfPageFormat.mm, 210 * PdfPageFormat.mm);

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.symmetric(horizontal: 2),
        build: (pw.Context context) {
          return pw.Container(
              width: double.infinity, // very important
              padding: const pw.EdgeInsets.all(8),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(ProjectData.billTitle,
                      style: const pw.TextStyle(
                        fontSize: 18,
                      ),
                      textAlign: pw.TextAlign.center),
                  pw.Text(ProjectData.billAddress,
                      style: const pw.TextStyle(fontSize: 10),
                      textAlign: pw.TextAlign.center),
                  pw.SizedBox(height: 10),
                  pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                  'Counter : ${data.createdBy}'
                                  // '${controller.counter ?? 'C1'}'
                                  //'\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.now())}',
                                      '\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.parse(data.createdTs.toString()))}',
                                  style: simpleText),
                              // pw.Text(
                              //     'Cust.Name: ${customerProvider.selectedCustomerName}',
                              //     style: simpleText),
                              // pw.Text(
                              //   'Cust. Address: ${customerProvider.customerAddressController.text.trim()}',
                              //   style: simpleText,
                              //   maxLines: 2,
                              // )
                            ]),
                        pw.Text('Bill No: ${data.invoiceNo}',
                            style: simpleText, textAlign: pw.TextAlign.right),
                      ]),
                  pw.Divider(
                    thickness: 1,
                    color: PdfColors.grey,
                  ),
                  // Product Table Header
                  pw.Table(
                    columnWidths: {
                      0: const pw.FixedColumnWidth(48), // Product Column
                      1: const pw.FixedColumnWidth(25), // Quantity Column
                      2: const pw.FixedColumnWidth(30), // MRP Column
                      3: const pw.FixedColumnWidth(35), // Rate Column
                      //4: const pw.FixedColumnWidth(30), // Total Column
                    },
                    children: [
                      pw.TableRow(
                        children: [
                          pw.Text('Product',
                              style:pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 15
                              ),
                              textAlign: pw.TextAlign.left),
                          pw.Text('SqFt',
                              style:pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 15
                              ),
                              textAlign: pw.TextAlign.right),
                          pw.Text('Size',
                              style:pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 15
                              ),
                              textAlign: pw.TextAlign.right),
                          // pw.Text('Rate',
                          //     style: billText,
                          //     textAlign: pw.TextAlign.right),
                          pw.Text('Total',
                              style:pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 15
                              ),
                              textAlign: pw.TextAlign.right),
                        ],
                      ),
                    ],
                  ),
                  pw.Divider(thickness: 1, color: PdfColors.grey),
                  ...billingItems.map((billingItem) {
                    final double sizeValue =
                    _parseSizeValue(billingItem.variationUnit.toString());
                    num gst = num.tryParse(data.totalGst.toString()) ?? 0;
                    return pw.Table(
                      columnWidths: {
                        0: const pw.FixedColumnWidth(48),
                        1: const pw.FixedColumnWidth(25),
                        2: const pw.FixedColumnWidth(30),
                        3: const pw.FixedColumnWidth(35),
                        //4: const pw.FixedColumnWidth(30),
                      },
                      children: [
                        pw.TableRow(

                          children: [
                            pw.Text(
                              billingItem.productTitle,
                              style: simpleText,
                              textAlign: pw.TextAlign.left,
                            ),
                            pw.Padding(padding: pw.EdgeInsets.only(right: 2),
                              child: pw.Text(
                                billingItem.id == '1'
                                    ? (billingItem.quantity).toStringAsFixed(3) // loose product → Kg format
                                    : billingItem.quantity.toString(),                 // regular product → count
                                style: simpleText,
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            // pw.Text(
                            //   billingItem.variationUnit.contains("Loose")
                            //       ? (billingItem.quantity / 1000).toStringAsFixed(2) // loose product → Kg format
                            //       : billingItem.quantity.toString(),                 // regular product → count
                            //   style: simpleText,
                            //   textAlign: pw.TextAlign.right,
                            // ),
                            // pw.Padding(padding: pw.EdgeInsets.only(right: 5),
                            //   child:   pw.Text(
                            //     billingItem.variation.toStringAsFixed(1),
                            //     style: simpleText,
                            //     textAlign: pw.TextAlign.right,
                            //   ),
                            // ),
                            pw.Padding(padding: pw.EdgeInsets.only(right: 5),
                              child: pw.Text(
                                billingItem.variationUnit, // shows 3*2, 4*6
                                style: simpleText,
                                textAlign: pw.TextAlign.right,
                              ),),

                            pw.Text(
                              (billingItem.quantity * billingItem.variation * sizeValue).toStringAsFixed(2),
                              style: simpleText,
                              textAlign: pw.TextAlign.right,
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
                  pw.Divider(
                    thickness: 1,
                    color: PdfColors.grey,
                  ),

                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Items : ${billingItems.length}',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 13
                        ),
                      ),
                      // pw.Text(
                      //   'Qty : ${billingItems.fold(0, (total, item) => total + item.quantity)}',
                      //   style: simpleText,
                      // ),
                      pw.Text(
                        'SqFt : ${billingItems.fold<double>(0.0, (total, item) {
                          final double qty = double.tryParse(item.quantity.toString()) ?? 0.0;
                          if (item.id == "1") {
                            final double variationInKg = qty / 1000;
                            return total + variationInKg;
                          } else {
                            return total + qty;
                          }
                        }).toStringAsFixed(0)}',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 13
                        ),
                      ),

                      pw.Text(
                        'Grand Total : ${double.parse(data.oTotal.toString()).toStringAsFixed(1)}',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 14
                        ),
                        textAlign: pw.TextAlign.right,
                      )
                    ],
                  ),
                  // pw.Row(
                  //   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  //   children: [
                  //     pw.Text(
                  //       'Received : ${displayReceived == "null" || displayReceived == "" ? data.oTotal : displayReceived}',
                  //       style: simpleText,
                  //     ),
                  //     // pw.Text(
                  //     //   'Pay Back : ${(displayReceived.isEmpty) || (displayReceived == "null") ? '0' : displayReceived == displayOTotal ? "0" : ((double.tryParse(displayReceived) ?? 0) - (double.tryParse(displayOTotal) ?? 0)).toString().replaceAll(RegExp(r"\.0$"), "")}',
                  //     //   style: simpleText,
                  //     // )
                  //     pw.Text(
                  //       'Pay Back : ${(displayReceived.isEmpty) ? '0' : displayReceived == displayOTotal ? '0' : _formatPayback(double.tryParse(displayReceived) ?? 0, double.tryParse(displayOTotal) ?? 0)}',
                  //       style: simpleText,
                  //     )
                  //   ],
                  // ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "Total Pouch Amount",
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12
                        ),
                        textAlign: pw.TextAlign.right,
                      ),
                      pw.Text(
                        data.pouchAmount?.toString() ?? "",
                        style:pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12
                        ),
                        textAlign: pw.TextAlign.right,
                      ),
                    ],
                  ),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "Total Lamination Amount",
                        style:pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12
                        ),
                        textAlign: pw.TextAlign.right,
                      ),
                      pw.Text(
                      data.laminationAmount?.toString() ?? "",
                        // billingProvider.getOnlyLaminationAmount().toString(),
                        style:pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12
                        ),
                        textAlign: pw.TextAlign.right,
                      ),
                    ],
                  ),

                  // Only when GST Enabled show this block
                  if (data.totalGst != "0")
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          "Total GST Amount",
                          style:pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 15
                          ),
                          textAlign: pw.TextAlign.right,
                        ),
                        pw.Text(
                          data.totalGst?.toString() ?? "",
                          style: simpleText,
                          textAlign: pw.TextAlign.right,
                        ),
                      ],
                    ),
                  // pw.Row(
                  //     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       pw.Column(children: [
                  //         pw.Text(
                  //           "Total Pouch Amount",
                  //           style: simpleText,
                  //           textAlign: pw.TextAlign.right,
                  //         ),
                  //         pw.Text(
                  //           "Total  Gst Amount",
                  //           style: simpleText,
                  //           textAlign: pw.TextAlign.right,
                  //         ),
                  //       ]),
                  //       pw.Column(
                  //           children: [
                  //             pw.Text(
                  //               (data.pouchAmount == null || data.pouchAmount.toString().isEmpty)
                  //                   ? "-"
                  //                   : data.pouchAmount.toString(),
                  //               style: simpleText,
                  //               textAlign: pw.TextAlign.right,
                  //             ),
                  //
                  //             pw.Text(
                  //               (data.totalGst == null || data.totalGst.toString().isEmpty)
                  //                   ? "-"
                  //                   : data.totalGst.toString(),
                  //               style: simpleText,
                  //               textAlign: pw.TextAlign.right,
                  //             ),
                  //
                  //           ])
                  //     ]),
                  // pw.SizedBox(height: 8),
                  // pw.Align(
                  //   alignment: pw.Alignment.center,
                  //   child: pw.Text(
                  //       'Your Savings : ₹${data.savings.toString() == "null" || data.savings.toString() == "" ? "0.00" : double.parse(data.savings.toString()).toStringAsFixed(1)}',
                  //       style: billText),
                  // ),
                  pw.Spacer(),
                  pw.Divider(
                    thickness: 1,
                    color: PdfColors.grey,
                  ),
                  pw.Align(
                  //   alignment: pw.Alignment.centerRight,
                  //   child: pw.Text(ProjectData.billFooter,
                  //       style: const pw.TextStyle(
                  //         fontSize: 12,
                  //         color: PdfColors.black,
                  //       ),
                  //       textAlign: pw.TextAlign.center),
                    alignment: pw.Alignment.centerRight,
                    child:pw.Text(
          double.parse(data.oTotal.toString()).toStringAsFixed(1),
          style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 15,
          )
          ),),  pw.SizedBox(height: 5),
                  pw.Align(
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Text(
                      "${capitalizeEachWord(
                          NumberToWordsEnglish.convert(
                            int.parse(data.oTotal.toString()),
                          )
                      )} ONLY.",
                      style: pw.TextStyle(
                        color: PdfColors.black,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),),
                  pw.SizedBox(height: 10),
                  pw.Align(
                    alignment: pw.Alignment.center,
                    child: pw.Text(
                        'We declare that this invoice shows the actual price of the goods described and that all particulars are true and correct.',
                        style:pw.TextStyle(
                            // fontWeight: pw.FontWeight.bold,
                            fontSize: 12
                        ),
                        textAlign: pw.TextAlign.start),
                  ),
                  pw.Divider(
                    thickness: 1,
                    color: PdfColors.grey,
                  ),
                ],
              ));
        },
      ),
    );
    // doc.addPage(
    //   pw.Page(
    //     pageFormat: pageFormat,
    //     margin: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    //     build: (pw.Context context) {
    //       return pw.SizedBox.expand( // expands to full page height
    //         child: pw.Column(
    //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, // top + bottom
    //           crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    //           children: [
    //             // 🔹 BILL CONTENT (Top Section)
    //             pw.Column(
    //               crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    //               children: [
    //                 pw.Align(
    //                   alignment: pw.Alignment.topCenter,
    //                   child: pw.Column(
    //                     children: [
    //                       pw.Text(ProjectData.billTitle,
    //                           style:  pw.TextStyle(
    //                               fontSize: 14, fontWeight: pw.FontWeight.bold),
    //                           textAlign: pw.TextAlign.center),
    //                       pw.Text(ProjectData.billAddress,
    //                           style: const pw.TextStyle(fontSize: 10),
    //                           textAlign: pw.TextAlign.center),
    //                     ],
    //                   ),
    //                 ),
    //                 pw.SizedBox(height: 10),
    //
    //                 // 🔹 Counter & Bill No
    //                 pw.Row(
    //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                   crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                   children: [
    //                     pw.Column(
    //                         crossAxisAlignment: pw.CrossAxisAlignment.start,
    //                         children: [
    //                           pw.Text(
    //                             'Counter : ${data.createdBy}\n${DateFormat('dd-MM-yyyy h:mm a').format(DateTime.parse(data.createdTs.toString()))}',
    //                             style: simpleText,
    //                           ),
    //                         ]),
    //                     pw.Text('Bill No: ${data.invoiceNo}',
    //                         style: simpleText, textAlign: pw.TextAlign.right),
    //                   ],
    //                 ),
    //                 pw.Divider(thickness: 1, color: PdfColors.grey),
    //
    //                 // 🔹 Table Header (Centered)
    //                 pw.Table(
    //                   columnWidths: {
    //                     0: const pw.FlexColumnWidth(3),
    //                     1: const pw.FlexColumnWidth(1.5),
    //                     2: const pw.FlexColumnWidth(1.5),
    //                     3: const pw.FlexColumnWidth(1.5),
    //                     4: const pw.FlexColumnWidth(2),
    //                   },
    //                   children: [
    //                     pw.TableRow(
    //                       children: [
    //                         pw.Center(
    //                             child: pw.Text('Product',
    //                                 style: billText, textAlign: pw.TextAlign.center)),
    //                         pw.Center(
    //                             child: pw.Text('Qty',
    //                                 style: billText, textAlign: pw.TextAlign.center)),
    //                         pw.Center(
    //                             child: pw.Text('MRP',
    //                                 style: billText, textAlign: pw.TextAlign.center)),
    //                         pw.Center(
    //                             child: pw.Text('Rate',
    //                                 style: billText, textAlign: pw.TextAlign.center)),
    //                         pw.Center(
    //                             child: pw.Text('Total',
    //                                 style: billText, textAlign: pw.TextAlign.center)),
    //                       ],
    //                     ),
    //                   ],
    //                 ),
    //                 pw.Divider(thickness: 1, color: PdfColors.grey),
    //
    //                 // 🔹 Billing Items
    //                 ...billingItems.map((billingItem) {
    //                   return pw.Table(
    //                     columnWidths: {
    //                       0: const pw.FlexColumnWidth(3),
    //                       1: const pw.FlexColumnWidth(1.5),
    //                       2: const pw.FlexColumnWidth(1.5),
    //                       3: const pw.FlexColumnWidth(1.5),
    //                       4: const pw.FlexColumnWidth(2),
    //                     },
    //                     children: [
    //                       pw.TableRow(
    //                         children: [
    //                           pw.Text(
    //                             "${billingItem.productTitle} ${billingItem.variationUnit}",
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.left,
    //                           ),
    //                           pw.Text(
    //                             billingItem.id == '1'
    //                                 ? (billingItem.quantity / 1000)
    //                                 .toStringAsFixed(3)
    //                                 : billingItem.quantity.toString(),
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.center,
    //                           ),
    //                           pw.Text(
    //                             billingItem.variation.toStringAsFixed(1),
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.center,
    //                           ),
    //                           pw.Text(
    //                             double.parse(billingItem.outPrice.toString())
    //                                 .toStringAsFixed(2),
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.center,
    //                           ),
    //                           pw.Text(
    //                             (billingItem.quantity *
    //                                 double.parse(
    //                                     billingItem.outPrice.toString()))
    //                                 .toStringAsFixed(2),
    //                             style: simpleText,
    //                             textAlign: pw.TextAlign.center,
    //                           ),
    //                         ],
    //                       ),
    //                     ],
    //                   );
    //                 }),
    //
    //                 pw.Divider(thickness: 1, color: PdfColors.grey),
    //
    //                 // 🔹 Totals
    //                 pw.Row(
    //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     pw.Text('Items : ${billingItems.length}', style: simpleText),
    //                     pw.Text(
    //                       'Qty : ${billingItems.fold<double>(0.0, (total, item) {
    //                         final qty = double.tryParse(item.quantity.toString()) ?? 0.0;
    //                         return item.id == "1" ? total + qty / 1000 : total + qty;
    //                       }).toStringAsFixed(3)}',
    //                       style: simpleText,
    //                     ),
    //                     pw.Text(
    //                         'Grand Total : ₹${double.parse(data.oTotal.toString()).toStringAsFixed(1)}',
    //                         style: simpleText,
    //                         textAlign: pw.TextAlign.right),
    //                   ],
    //                 ),
    //                 pw.Row(
    //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     pw.Text(
    //                       'Received : ${displayReceived == "null" || displayReceived == "" ? data.oTotal : displayReceived}',
    //                       style: simpleText,
    //                     ),
    //                     pw.Text(
    //                       'Pay Back : ${(displayReceived.isEmpty) ? '0' : displayReceived == displayOTotal ? '0' : _formatPayback(double.tryParse(displayReceived) ?? 0, double.tryParse(displayOTotal) ?? 0)}',
    //                       style: simpleText,
    //                     ),
    //                   ],
    //                 ),
    //                 pw.SizedBox(height: 8),
    //                 pw.Align(
    //                   alignment: pw.Alignment.center,
    //                   child: pw.Text(
    //                     'Your Savings : ₹${data.savings.toString() == "null" || data.savings.toString() == "" ? "0.00" : double.parse(data.savings.toString()).toStringAsFixed(1)}',
    //                     style: billText,
    //                   ),
    //                 ),
    //               ],
    //             ),
    //
    //             // 🔹 FOOTER (Always Bottom Center)
    //             pw.Column(
    //               children: [
    //                 pw.Divider(thickness: 1, color: PdfColors.grey),
    //                 pw.Align(
    //                   alignment: pw.Alignment.center,
    //                   child: pw.Text(
    //                     ProjectData.billFooter,
    //                     style: const pw.TextStyle(
    //                       fontSize: 12,
    //                       color: PdfColors.black,
    //                     ),
    //                     textAlign: pw.TextAlign.center,
    //                   ),
    //                 ),
    //                 pw.Divider(thickness: 1, color: PdfColors.grey),
    //               ],
    //             ),
    //           ],
    //         ),
    //       );
    //     },
    //   ),
    // );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      usePrinterSettings: true,
      // format: PdfPageFormat.roll80,
    );
  }

}
