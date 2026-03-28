import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

class StorageService {
  static const String _apiUrlKey = 'api_url';
  static const String _itemsBoxName = 'items';
  static const String _ordersBoxName = 'orders';

  static SharedPreferences? _prefs;
  static Box? _itemsBox;
  static Box? _ordersBox;

  // 初始化
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await Hive.initFlutter();
    _itemsBox = await Hive.openBox(_itemsBoxName);
    _ordersBox = await Hive.openBox(_ordersBoxName);
  }

  // API URL管理
  static Future<String?> getApiUrl() async {
    return _prefs?.getString(_apiUrlKey);
  }

  static Future<void> setApiUrl(String url) async {
    await _prefs?.setString(_apiUrlKey, url);
  }

  // 本地缓存商品数据
  static Future<void> cacheItems(List<dynamic> items) async {
    await _itemsBox?.clear();
    await _itemsBox?.putAll({
      for (var i = 0; i < items.length; i++) 'item_$i': items[i],
    });
  }

  static Future<List<dynamic>?> getCachedItems() async {
    if (_itemsBox == null) return null;
    final values = _itemsBox!.values.toList();
    return values.isEmpty ? null : values;
  }

  // 本地缓存订单数据
  static Future<void> cacheOrders(List<dynamic> orders) async {
    await _ordersBox?.clear();
    await _ordersBox?.putAll({
      for (var i = 0; i < orders.length; i++) 'order_$i': orders[i],
    });
  }

  static Future<List<dynamic>?> getCachedOrders() async {
    if (_ordersBox == null) return null;
    final values = _ordersBox!.values.toList();
    return values.isEmpty ? null : values;
  }

  // 清除缓存
  static Future<void> clearCache() async {
    await _itemsBox?.clear();
    await _ordersBox?.clear();
  }

  // 离线模式检测
  static bool get isOfflineMode {
    return _prefs?.getBool('offline_mode') ?? false;
  }

  static Future<void> setOfflineMode(bool enabled) async {
    await _prefs?.setBool('offline_mode', enabled);
  }
}