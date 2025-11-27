enum OperationType { in_, out }

class StockOperation {
  final String id;
  final String productId;
  final OperationType type;
  final int quantity;
  final String reason;
  final String userId;
  final DateTime timestamp;

  StockOperation({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.reason,
    required this.userId,
    required this.timestamp,
  });

  factory StockOperation.fromJson(Map<String, dynamic> json) {
    return StockOperation(
      id: json['id'],
      productId: json['productId'],
      type: OperationType.values.firstWhere((e) => e.name == json['type']),
      quantity: json['quantity'],
      reason: json['reason'],
      userId: json['userId'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'type': type.name,
      'quantity': quantity,
      'reason': reason,
      'userId': userId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  StockOperation copyWith({
    String? id,
    String? productId,
    OperationType? type,
    int? quantity,
    String? reason,
    String? userId,
    DateTime? timestamp,
  }) {
    return StockOperation(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      reason: reason ?? this.reason,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
