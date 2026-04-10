import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final db = DatabaseHelper();

  double totalSales = 0;
  int totalBills = 0;
  List<Map<String, dynamic>> topProducts = [];

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final database = await db.database;

    // 💰 TOTAL SALES
    final salesResult =
    await database.rawQuery("SELECT SUM(total) as total FROM sales");
    totalSales = salesResult.first["total"] == null
        ? 0
        : salesResult.first["total"] as double;

    // 🧾 TOTAL BILLS
    final billsResult =
    await database.rawQuery("SELECT COUNT(*) as count FROM sales");
    totalBills = billsResult.first["count"] as int;

    // 🏆 TOP PRODUCTS
    topProducts = await database.rawQuery("""
      SELECT name, SUM(quantity) as qty
      FROM sale_items
      GROUP BY name
      ORDER BY qty DESC
      LIMIT 5
    """);

    setState(() {});
  }

  Widget card(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(title,
                  style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 10),
              Text(value,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                card("Total Sales", "Rs $totalSales", Colors.green),
                card("Total Bills", "$totalBills", Colors.blue),
              ],
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Top Selling Products",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: topProducts.length,
                itemBuilder: (_, i) {
                  final item = topProducts[i];
                  return ListTile(
                    leading: const Icon(Icons.star),
                    title: Text(item["name"]),
                    trailing: Text("Sold: ${item["qty"]}"),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}