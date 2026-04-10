import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../db/database_helper.dart';
import '../models/product.dart';
import 'history_screen.dart';
import 'add_product_screen.dart';
import 'dashboard_screen.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final controller = TextEditingController();
  final searchController = TextEditingController();
  final cashController = TextEditingController();

  final db = DatabaseHelper();

  List<Product> products = [];
  String? activeCategory;

  double balance = 0;

  final Map<String, String> categoryMap = {
    "01": "Biscuits",
    "02": "Snacks",
    "03": "Dairy",
  };

  final categories = [
    {"code": "01", "name": "Biscuits"},
    {"code": "02", "name": "Snacks"},
    {"code": "03", "name": "Dairy"},
  ];

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    await seedData();
    await loadProducts();
  }

  Future<void> seedData() async {
    final existing = await db.getAllProducts();
    if (existing.isNotEmpty) return;

    await db.insertProduct(Product(
        name: "Cream Cracker",
        barcode: "111",
        price: 200,
        category: "Biscuits"));

    await db.insertProduct(Product(
        name: "Tikiri Marie",
        barcode: "112",
        price: 100,
        category: "Biscuits"));

    await db.insertProduct(Product(
        name: "Crisco",
        barcode: "221",
        price: 150,
        category: "Snacks"));

    await db.insertProduct(Product(
        name: "Milk",
        barcode: "331",
        price: 250,
        category: "Dairy"));
  }

  Future<void> loadProducts() async {
    final data = await db.getAllProducts();
    setState(() {
      products = data;
    });
  }

  Future<void> search(String text) async {
    if (text.isEmpty) {
      loadProducts();
      return;
    }
    final result = await db.searchProducts(text);
    setState(() {
      products = result;
    });
  }

  Future<void> scan(String code) async {
    if (categoryMap.containsKey(code)) {
      final catName = categoryMap[code]!;
      final result = await db.getByCategory(catName);
      setState(() {
        activeCategory = catName;
        products = result;
      });
      controller.clear();
      return;
    }

    final product = await db.getProduct(code);

    if (product != null) {
      Provider.of<CartProvider>(context, listen: false).add(product);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Product not found")),
      );
    }

    controller.clear();
  }

  Future<void> printReceipt(cart) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (_) => pw.Column(
          children: [
            pw.Text("GROCERY SHOP",
                style: pw.TextStyle(
                    fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            ...cart.cart.map((item) => pw.Row(
              mainAxisAlignment:
              pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text("${item.name} x${item.quantity}"),
                pw.Text("Rs ${item.price * item.quantity}"),
              ],
            )),
            pw.Divider(),
            pw.Text("Total: Rs ${cart.total}"),
            pw.Text("Cash: Rs ${cashController.text}"),
            pw.Text("Balance: Rs $balance"),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("POS System"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              setState(() {
                activeCategory = null;
              });
              loadProducts();
            },
          ),
          IconButton(
            icon: const Icon(Icons.dashboard),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => HistoryScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => AddProductScreen()));
              loadProducts();
            },
          ),
        ],
      ),

      body: Row(
        children: [
          // LEFT
          Expanded(
            flex: 2,
            child: Column(
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                      hintText: "Scan / Type Code"),
                  onSubmitted: scan,
                ),

                TextField(
                  controller: searchController,
                  decoration:
                  const InputDecoration(hintText: "Search"),
                  onChanged: search,
                ),

                Expanded(
                  child: activeCategory == null
                      ? GridView.builder(
                    itemCount: categories.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2),
                    itemBuilder: (_, i) {
                      final cat = categories[i];
                      return Card(
                        color: Colors.blue[100],
                        child: InkWell(
                          onTap: () async {
                            final result =
                            await db.getByCategory(cat["name"]!);
                            setState(() {
                              activeCategory = cat["name"];
                              products = result;
                            });
                          },
                          child: Center(
                            child: Text(
                              "${cat["code"]} - ${cat["name"]}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                      : GridView.builder(
                    itemCount: products.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2),
                    itemBuilder: (_, i) {
                      final p = products[i];
                      return Card(
                        color: Colors.orange[100],
                        child: InkWell(
                          onTap: () => cart.add(p),
                          child: Column(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Text(p.name),
                              Text("Rs ${p.price}"), // ✅ FIXED
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),

          // RIGHT
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.cart.length,
                    itemBuilder: (_, i) {
                      final item = cart.cart[i];
                      return ListTile(
                        title: Text(item.name),
                        trailing: Text(
                            "Rs ${item.price * item.quantity}"),
                      );
                    },
                  ),
                ),

                Text("Total: Rs ${cart.total}",
                    style: const TextStyle(fontSize: 22)),

                TextField(
                  controller: cashController,
                  decoration:
                  const InputDecoration(labelText: "Cash"),
                  onChanged: (value) {
                    final cash = double.tryParse(value) ?? 0;
                    setState(() {
                      balance = cash - cart.total;
                    });
                  },
                ),

                Text("Balance: Rs $balance"),

                ElevatedButton(
                  onPressed: () async {
                    final database = await db.database;

                    final saleId = await database.insert('sales', {
                      'date': DateTime.now().toString(),
                      'total': cart.total,
                      'cash':
                      double.tryParse(cashController.text) ?? 0,
                      'balance': balance,
                    });

                    for (var item in cart.cart) {
                      await database.insert('sale_items', {
                        'sale_id': saleId,
                        'name': item.name,
                        'price': item.price,
                        'quantity': item.quantity,
                      });
                    }

                    await printReceipt(cart);

                    cart.clear();
                    cashController.clear();
                    setState(() {
                      balance = 0;
                    });
                  },
                  child: const Text("CHECKOUT & PRINT"),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}