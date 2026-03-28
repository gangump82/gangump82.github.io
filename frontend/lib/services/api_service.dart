import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';
import '../models/order.dart';

class ApiService {
  // API基础URL - 根据实际部署环境修改
  static const String baseUrl = 'http://localhost:8080/api/v1';

  // 获取所有商品
  static Future<List<Item>> getItems({int? categoryId, int limit = 50, int offset = 0}) async {
    String url = '$baseUrl/items?limit=$limit&offset=$offset';
    if (categoryId != null) {
      url += '&category_id=$categoryId';
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Item.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load items');
    }
  }

  // 获取单个商品
  static Future<Item> getItem(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/items/$id'));

    if (response.statusCode == 200) {
      return Item.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load item');
    }
  }

  // 创建商品
  static Future<Item> createItem(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/items'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Item.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create item');
    }
  }

  // 更新商品
  static Future<void> updateItem(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/items/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update item');
    }
  }

  // 删除商品
  static Future<void> deleteItem(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/items/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete item');
    }
  }

  // 搜索商品
  static Future<List<Item>> searchItems(String query) async {
    final response = await http.get(Uri.parse('$baseUrl/items/search/$query'));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Item.fromJson(json)).toList();
    } else {
      throw Exception('Failed to search items');
    }
  }

  // 获取所有分类
  static Future<List<Category>> getCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/categories'));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // 创建分类
  static Future<Category> createCategory(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Category.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create category');
    }
  }

  // 获取所有订单
  static Future<List<Order>> getOrders() async {
    final response = await http.get(Uri.parse('$baseUrl/orders'));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load orders');
    }
  }

  // 获取单个订单
  static Future<Order> getOrder(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/orders/$id'));

    if (response.statusCode == 200) {
      return Order.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load order');
    }
  }

  // OCR识别订单图片
  static Future<OCRResult> recognizeOrder(String imagePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/ocr/recognize'));

    request.files.add(await http.MultipartFile.fromPath('image', imagePath));

    var response = await request.send();

    if (response.statusCode == 200 || response.statusCode == 201) {
      final respStr = await response.stream.bytesToString();
      return OCRResult.fromJson(json.decode(respStr));
    } else {
      throw Exception('Failed to recognize order');
    }
  }

  // 确认订单（导入到库存）
  static Future<void> confirmOrder(int orderId) async {
    final response = await http.post(Uri.parse('$baseUrl/orders/$orderId/confirm'));

    if (response.statusCode != 200) {
      throw Exception('Failed to confirm order');
    }
  }

  // 健康检查
  static Future<bool> healthCheck() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:8080/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}