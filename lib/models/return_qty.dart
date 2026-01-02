class StockProduct {
  final int productId;
  final String batchNo;
  final int quantity;

  StockProduct({
    required this.productId,
    required this.batchNo,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      "product_id": productId,
      "batch_no": batchNo,
      "quantity": quantity,
    };
  }

  factory StockProduct.fromJson(Map<String, dynamic> json) {
    return StockProduct(
      productId: json['product_id'],
      batchNo: json['batch_no'],
      quantity: json['quantity'],
    );
  }
}
