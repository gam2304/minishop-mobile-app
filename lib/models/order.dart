class OrderModel {
  final int id;
  final double totalAmount;
  final String itemsSummary;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.totalAmount,
    required this.itemsSummary,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      itemsSummary: json['items_summary'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}