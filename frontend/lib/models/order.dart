import 'package:json_annotation/json_annotation.dart';

part 'order.g.dart';

@JsonSerializable()
class Order {
  final int id;
  final String? orderNumber;
  final String? platform;
  final String? orderDate;
  final double? totalAmount;
  final String? imageUrl;
  final String? recognizedData;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem>? items;

  Order({
    required this.id,
    this.orderNumber,
    this.platform,
    this.orderDate,
    this.totalAmount,
    this.imageUrl,
    this.recognizedData,
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
  Map<String, dynamic> toJson() => _$OrderToJson(this);

  // 复制并修改部分字段
  Order copyWith({
    int? id,
    String? orderNumber,
    String? platform,
    String? orderDate,
    double? totalAmount,
    String? imageUrl,
    String? recognizedData,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<OrderItem>? items,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      platform: platform ?? this.platform,
      orderDate: orderDate ?? this.orderDate,
      totalAmount: totalAmount ?? this.totalAmount,
      imageUrl: imageUrl ?? this.imageUrl,
      recognizedData: recognizedData ?? this.recognizedData,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  // 获取平台显示名称
  String get platformDisplayName {
    switch (platform) {
      case 'taobao':
        return '淘宝';
      case 'jd':
        return '京东';
      case 'pdd':
        return '拼多多';
      case 'food':
        return '外卖';
      case 'supermarket':
        return '超市';
      default:
        return '其他';
    }
  }

  // 获取状态显示名称
  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return '待确认';
      case 'confirmed':
        return '已确认';
      case 'cancelled':
        return '已取消';
      default:
        return status;
    }
  }
}

@JsonSerializable()
class OrderItem {
  final int id;
  final int orderId;
  final int? itemId;
  final String name;
  final int quantity;
  final double? price;

  OrderItem({
    required this.id,
    required this.orderId,
    this.itemId,
    required this.name,
    this.quantity = 1,
    this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);
  Map<String, dynamic> toJson() => _$OrderItemToJson(this);
}

// OCR识别结果数据结构
@JsonSerializable()
class OCRResult {
  final int orderId;
  final String? platform;
  final String? orderNumber;
  final String? orderDate;
  final double? totalAmount;
  final List<OrderItem> items;
  final String imageUrl;
  final String? rawText;

  OCRResult({
    required this.orderId,
    this.platform,
    this.orderNumber,
    this.orderDate,
    this.totalAmount,
    required this.items,
    required this.imageUrl,
    this.rawText,
  });

  factory OCRResult.fromJson(Map<String, dynamic> json) => _$OCRResultFromJson(json);
  Map<String, dynamic> toJson() => _$OCRResultToJson(this);
}