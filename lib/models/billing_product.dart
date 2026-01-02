import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:aruu_billing/models/products_response.dart';

class BillingItem {
  String id;
  ProductData product;
  String productTitle;
  double variation;
  String variationUnit;

  int quantity;
  int pouchQuantity = 0;
  int lamination;

  String sgst;
  String? outPrice;
  String size;
  double rate;

  /// Controllers
  TextEditingController sizeController;
  TextEditingController pouchController;
  TextEditingController laminationController;
  TextEditingController rateController;
  TextEditingController proController;


  /// Focus Nodes
  FocusNode proFocusNode;
  FocusNode sizeFocusNode;
  FocusNode noQFocusNode;
  FocusNode rateFocusNode;
  FocusNode pouchFocusNode;
  FocusNode laminationFocusNode;

  BillingItem({
    required this.id,
    required this.product,
    required this.productTitle,
    required this.variation,
    required this.variationUnit,
    required this.quantity,
    this.pouchQuantity = 0,
    this.lamination = 0,
    this.sgst = '0',
    this.outPrice,
    this.size = "",
    this.rate = 0.0,
    TextEditingController? sizeController,
    TextEditingController? rateController,
    TextEditingController? laminationController,
    TextEditingController? pouchController,
    TextEditingController? proController,
    FocusNode? proFocusNode,
    FocusNode? sizeFocusNode,
    FocusNode? noQFocusNode,
    FocusNode? rateFocusNode,
    FocusNode? pouchFocusNode,
    FocusNode? laminationFocusNode,
  })  : sizeController =
      sizeController ?? TextEditingController(),
        rateController =
            rateController ?? TextEditingController(text: "0"),
        pouchController =
            pouchController ?? TextEditingController(text: "0"),
        laminationController =
            laminationController ?? TextEditingController(text: "0"),
        proController =
            proController ?? TextEditingController(),
        proFocusNode = proFocusNode ?? FocusNode(),
        sizeFocusNode = sizeFocusNode ?? FocusNode(),
        noQFocusNode = noQFocusNode ?? FocusNode(),
        rateFocusNode = rateFocusNode ?? FocusNode(),
        pouchFocusNode = pouchFocusNode ?? FocusNode(),
        laminationFocusNode =
            laminationFocusNode ?? FocusNode();


  List<FocusNode> get focusOrder => [ sizeFocusNode, noQFocusNode, rateFocusNode, pouchFocusNode, laminationFocusNode, ];

  // ============================================================
  // 🔥 MOST IMPORTANT FIX — DEEP COPY
  // ============================================================
  BillingItem copyWith({
    String? id,
    ProductData? product,
    String? productTitle,
    double? variation,
    String? variationUnit,
    int? quantity,
    int? pouchQuantity,
    int? lamination,
    String? sgst,
    String? outPrice,
    String? size,
    double? rate,
  }) {
    return BillingItem(
      id: id ?? this.id,
      product: product ?? this.product,
      productTitle: productTitle ?? this.productTitle,
      variation: variation ?? this.variation,
      variationUnit: variationUnit ?? this.variationUnit,
      quantity: quantity ?? (this.quantity <= 0 ? 1 : this.quantity),
      pouchQuantity: pouchQuantity ?? this.pouchQuantity,
      lamination: lamination ?? this.lamination,
      sgst: sgst ?? this.sgst,
      outPrice: outPrice ?? this.outPrice,
      size: size ?? sizeController.text,
      rate: rate ?? this.rate,
    );
  }

  // ============================================================
  // CALCULATIONS
  // ============================================================

  void dispose() {
    sizeController.dispose();
    sizeFocusNode.dispose();
  }

  double mrpPerProduct() {
    return double.tryParse(product.mrp.toString()) ?? 0.0;
  }

  double calculateSqft() {
    if (sizeController.text.isEmpty) return 0.0;

    String cleaned =
    sizeController.text.replaceAll("X", "*").replaceAll("x", "*");
    List<String> parts = cleaned.split("*");

    if (parts.length != 2) return 0.0;

    double l = double.tryParse(parts[0].trim()) ?? 0;
    double w = double.tryParse(parts[1].trim()) ?? 0;
    double rateValue = double.tryParse(rateController.text) ?? 0;

    return (l * w) * rateValue * quantity;
  }

  double calculatePouchAmount(int pouchQty, String pouchAmount) {
    if (pouchQty <= 0) return 0.0;

    final amount = 2.0;
    return pouchQty * amount;
  }


  // double calculatePouchSubtotal() {
  //   double baseAmount = calculateSqft();
  //   double pouchCharge =
  //   calculatePouchAmount(pouchQuantity, product.pouchAmount.toString());
  //   double laminationCharge = lamination.toDouble();
  //   return baseAmount + pouchCharge + laminationCharge;
  // }

  double calculatePouchSubtotal() {
    if (sizeController.text.isEmpty) return 0.0;

    double baseAmount = calculateSqft();

    String cleaned = sizeController.text.replaceAll("X", "*").replaceAll("x", "*");
    List<String> parts = cleaned.split('*');

    if (parts.length < 2) {
      print("Invalid size format");
      return baseAmount; // Don't calculate wrong values
    }

    double l = double.tryParse(parts[0].trim()) ?? 0;
    double w = double.tryParse(parts[1].trim()) ?? 0;

    double sqft = l * w;

    double pouchCharge =
    calculatePouchAmount(pouchQuantity, product.pouchAmount.toString());

    double laminationCharge = lamination * sqft;

    print("lamination $laminationCharge");

    return baseAmount + pouchCharge + laminationCharge;
  }

  double calculateSubtotal() {
    if (product.isLoose == '1') {
      return variation * (double.tryParse(product.pricePerG) ?? 0);
    } else {
      return (double.tryParse(product.outPrice.toString()) ?? 0) * quantity;
    }
  }
  /// Calculate Out price per product (for one product)
  double calculateOutPrice() {
    if (product.isLoose == '1') {
      // Loose product → convert price per gram to 1kg price
      double pricePerG =
          double.tryParse(product.pricePerG.toString()) ?? 0.0;
      return pricePerG * 1000;
    } else {
      // Regular product
      return double.tryParse(product.outPrice.toString()) ?? 0.0;
    }
  }

  double calculateMrpSubtotal() {
    return (double.tryParse(product.mrp.toString()) ?? 0) * quantity;
  }

  double calculateDiscount() {
    double mrp = double.tryParse(product.mrp.toString()) ?? 0;
    double out = double.tryParse(product.outPrice.toString()) ?? 0;
    return quantity * (mrp - out);
  }

  // ============================================================
  // JSON
  // ============================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'is_loose': product.isLoose.toString(),
      'batch_no': product.batchNo.toString(),
      'p_title': productTitle,
      'qty': product.isLoose == '0'
          ? quantity
          : int.parse(variation.toString()),
      'p_discount': (calculateMrpSubtotal() - calculateSubtotal()).toString(),
      'product_img': product.pImg.toString(),
      'out_price': calculateSubtotal().toString(),
      'unit': variationUnit.toString(),
      'product': product.toJson(),
      'productTitle': productTitle,
      'variation': variation,
      'variationUnit': product.isLoose == '0' ? variationUnit : variation,
      'quantity': quantity,

      // 🔥 FIX
      'size': sizeController.text,
      'rate': rateController.text,

      'pouch_qty': pouchQuantity,
      'lamination_qty': lamination,
    };
  }

  factory BillingItem.fromJson(Map<String, dynamic> json) {
    return BillingItem(
      id: json['id'] ?? '',
      product: ProductData.fromJson(json['product']),
      productTitle: json['productTitle'] ?? '',
      variation: (json['variation'] as num?)?.toDouble() ?? 0.0,
      variationUnit: json['variationUnit'] ?? '',
      quantity: json['quantity'] ?? 1,

      // 🔥 FIX
      size: json['size'] ?? "",

      rate: double.tryParse(json['rate'].toString()) ?? 0.0,
      pouchQuantity: json['pouch_qty'] ?? 0,
      lamination: json['lamination_qty'] ?? 0,
    );
  }

}