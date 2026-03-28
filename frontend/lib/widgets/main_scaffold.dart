import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/inventory_screen.dart';
import '../screens/order_screen.dart';
import '../screens/ocr_scan_screen.dart';
import '../screens/settings_screen.dart';

class MainScaffold extends StatefulWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<_BottomNavItem> _items = [
    _BottomNavItem(
      icon: Icons.home,
      label: '首页',
      route: '/',
      screen: const HomeScreen(),
    ),
    _BottomNavItem(
      icon: Icons.inventory_2,
      label: '库存',
      route: '/inventory',
      screen: const InventoryScreen(),
    ),
    _BottomNavItem(
      icon: Icons.receipt_long,
      label: '订单',
      route: '/orders',
      screen: const OrderScreen(),
    ),
    _BottomNavItem(
      icon: Icons.settings,
      label: '设置',
      route: '/settings',
      screen: const SettingsScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/scan'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        icon: const Icon(Icons.camera_alt),
        label: const Text('扫一扫'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            ...List.generate(_items.length, (index) {
              if (index == 2) {
                // 扫码按钮的位置
                return Expanded(
                  child: Container(),
                );
              }
              return Expanded(
                child: _buildBottomNavItem(index),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(int index) {
    final item = _items[index];
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () {
        setState(() => _currentIndex = index);
        context.go(item.route);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem {
  final IconData icon;
  final String label;
  final String route;
  final Widget screen;

  _BottomNavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.screen,
  });
}