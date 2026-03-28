import 'package:flutter/material.dart';
import 'package:home_inventory/models/order.dart';
import 'package:home_inventory/services/api_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List<Order> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => isLoading = true);

    try {
      final loadedOrders = await ApiService.getOrders();
      setState(() {
        orders = loadedOrders;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载失败: $e')),
        );
      }
    }
  }

  Future<void> _confirmOrder(Order order) async {
    try {
      await ApiService.confirmOrder(order.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('订单已确认，库存已更新')),
      );
      _loadOrders();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('确认失败: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('订单管理'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(child: Text('暂无订单'))
              : ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ExpansionTile(
                        leading: Icon(
                          _getPlatformIcon(order.platform),
                          color: _getPlatformColor(order.platform),
                        ),
                        title: Text(
                          order.orderNumber ?? '未命名订单',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${order.platformDisplayName} | ${order.statusDisplayName}'),
                            if (order.orderDate != null) Text('订单日期: ${order.orderDate}'),
                            if (order.totalAmount != null)
                              Text('总金额: ¥${order.totalAmount}'),
                          ],
                        ),
                        children: [
                          if (order.items != null && order.items!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '商品列表:',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  ...order.items!.map((item) => ListTile(
                                        dense: true,
                                        title: Text(item.name),
                                        trailing: Text(
                                          'x${item.quantity} ${item.price != null ? "¥${item.price}" : ""}',
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          if (order.imageUrl != null)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  order.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image, size: 100),
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                if (order.status == 'pending')
                                  ElevatedButton.icon(
                                    onPressed: () => _confirmOrder(order),
                                    icon: const Icon(Icons.check),
                                    label: const Text('确认并导入库存'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    // TODO: 编辑订单
                                  },
                                  icon: const Icon(Icons.edit),
                                  label: const Text('编辑'),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    // TODO: 删除订单
                                  },
                                  icon: const Icon(Icons.delete),
                                  label: const Text('删除'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  IconData _getPlatformIcon(String? platform) {
    switch (platform) {
      case 'taobao':
        return Icons.shopping_bag;
      case 'jd':
        return Icons.store;
      case 'pdd':
        return Icons.local_offer;
      case 'food':
        return Icons.restaurant;
      case 'supermarket':
        return Icons.shopping_cart;
      default:
        return Icons.receipt_long;
    }
  }

  Color _getPlatformColor(String? platform) {
    switch (platform) {
      case 'taobao':
        return Colors.orange;
      case 'jd':
        return Colors.red;
      case 'pdd':
        return Colors.deepPurple;
      case 'food':
        return Colors.yellow;
      case 'supermarket':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}