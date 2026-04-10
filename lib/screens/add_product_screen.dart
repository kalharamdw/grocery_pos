import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/product.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final name = TextEditingController();
  final barcode = TextEditingController();
  final price = TextEditingController();
  final category = TextEditingController();

  final db = DatabaseHelper();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: barcode, decoration: const InputDecoration(labelText: "Barcode")),
            TextField(controller: price, decoration: const InputDecoration(labelText: "Price")),
            TextField(controller: category, decoration: const InputDecoration(labelText: "Category")),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                await db.insertProduct(Product(
                  name: name.text,
                  barcode: barcode.text,
                  price: double.parse(price.text),
                  category: category.text,
                ));

                Navigator.pop(context);
              },
              child: const Text("SAVE PRODUCT"),
            )
          ],
        ),
      ),
    );
  }
}