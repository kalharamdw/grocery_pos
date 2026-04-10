import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final db = DatabaseHelper();

  List<Map<String, dynamic>> sales = [];

  @override
  void initState() {
    super.initState();
    loadSales();
  }

  Future<void> loadSales() async {
    final database = await db.database;

    final result = await database.query(
      'sales',
      orderBy: 'id DESC',
    );

    setState(() {
      sales = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sales History"),
        backgroundColor: Colors.teal,
      ),
      body: sales.isEmpty
          ? const Center(child: Text("No sales yet"))
          : ListView.builder(
        itemCount: sales.length,
        itemBuilder: (_, i) {
          final s = sales[i];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text("Total: Rs ${s['total']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Cash: Rs ${s['cash'] ?? 0}"),
                  Text("Balance: Rs ${s['balance'] ?? 0}"),
                  Text("Date: ${s['date']}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}