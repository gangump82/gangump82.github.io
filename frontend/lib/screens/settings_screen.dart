import 'package:flutter/material.dart';
import 'package:home_inventory/services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController apiUrlController = TextEditingController();
  bool isCheckingHealth = false;
  bool isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  Future<void> _checkHealth() async {
    setState(() {
      isCheckingHealth = true;
    });

    final connected = await ApiService.healthCheck();

    setState(() {
      isCheckingHealth = false;
      isConnected = connected;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        children: [
          _buildConnectionCard(),
          _buildInfoCard(),
          _buildAboutCard(),
        ],
      ),
    );
  }

  Widget _buildConnectionCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud, size: 24),
                const SizedBox(width: 8),
                const Text(
                  '后端连接',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (isCheckingHealth)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (isConnected)
                  const Icon(Icons.check_circle, color: Colors.green)
                else
                  const Icon(Icons.error, color: Colors.red),
              ],
            ),
            const Divider(height: 32),
            TextField(
              controller: apiUrlController,
              decoration: InputDecoration(
                labelText: 'API地址',
                hintText: 'http://localhost:8080',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _checkHealth,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isCheckingHealth ? null : _checkHealth,
                    icon: const Icon(Icons.wifi_check),
                    label: const Text('测试连接'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info, size: 24),
                SizedBox(width: 8),
                Text(
                  '使用说明',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildInfoItem(
              Icons.camera_alt,
              '订单截图识别',
              '支持淘宝、京东、拼多多等平台订单截图识别',
            ),
            _buildInfoItem(
              Icons.inventory_2,
              '库存管理',
              '添加、编辑、删除商品，支持分类和搜索',
            ),
            _buildInfoItem(
              Icons.receipt_long,
              '订单管理',
              '查看和管理识别的订单，支持导入到库存',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.apps, size: 24),
                SizedBox(width: 8),
                Text(
                  '关于',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text('版本: 1.0.0'),
            const SizedBox(height: 8),
            const Text('家庭库存管理系统'),
            const SizedBox(height: 8),
            const Text(
              '使用Flutter Web + Go开发，支持订单截图OCR识别',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}