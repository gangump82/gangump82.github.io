import 'package:flutter/material.dart';
import 'package:home_inventory/screens/home_screen.dart';
import 'package:home_inventory/screens/inventory_screen.dart';
import 'package:home_inventory/screens/order_screen.dart';
import 'package:home_inventory/screens/ocr_scan_screen.dart';
import 'package:home_inventory/screens/settings_screen.dart';

// 路由配置
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/inventory',
      builder: (context, state) => const InventoryScreen(),
    ),
    GoRoute(
      path: '/orders',
      builder: (context, state) => const OrderScreen(),
    ),
    GoRoute(
      path: '/scan',
      builder: (context, state) => const OCRScanScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

// 使用go_router
import 'package:go_router/go_router.dart';