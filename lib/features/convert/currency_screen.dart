// ignore_for_file: deprecated_member_use, use_key_in_widget_constructors

import 'package:flutter/material.dart';
import '../../data/models/pet_model.dart'; // Pastikan path model ini sesuai dengan proyekmu
import '../../data/services/product_service.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  _CurrencyScreenState createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final TextEditingController amountController = TextEditingController();

  String selectedCategory = "Makanan";
  String fromCurrency = "IDR";
  String toCurrency = "USD";

  List<Product> products = [];
  Product? selectedProduct;

  String result = "";
  bool loading = false;

  // Konversi basis mata uang ke IDR nominal kasar (Sebagai Fallback)
  final Map<String, double> rates = {"IDR": 1, "USD": 15000, "EUR": 16000};

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() => loading = true);

    final data = await ProductService.getProducts(selectedCategory);

    setState(() {
      products = data;
      selectedProduct = data.isNotEmpty ? data.first : null;
      loading = false;
    });
  }

  void calculateCost() {
    if (selectedProduct == null) return;

    double qty = double.tryParse(amountController.text) ?? 1;
    double basePrice = selectedProduct!.price * qty;

    // Rumus konversi kurs mata uang
    double converted = basePrice * (rates[fromCurrency]! / rates[toCurrency]!);

    setState(() {
      result =
          "${converted.toStringAsFixed(2)} $toCurrency\n\n"
          "📦 ${selectedProduct!.name}\n"
          "💰 Total: Rp ${basePrice.toStringAsFixed(0)}";
    });
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.blue.shade400;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      // ===== APP BAR RESMI (Konsisten dengan halaman detail lainnya) =====
      appBar: AppBar(
        title: const Text(
          "Pet Cost Calculator",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade400,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== PANEL UTAMA =====
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // DROPDOWN KATEGORI
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: inputStyle("Kategori"),
                    items: ["Makanan", "Kesehatan", "Grooming"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      // Ditambahkan setState agar widget merender ulang saat kategori ganti
                      setState(() {
                        selectedCategory = val!;
                      });
                      loadProducts();
                    },
                  ),

                  const SizedBox(height: 16),

                  // DROPDOWN PRODUK ATAU LOADING INDIKATOR
                  if (loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: CircularProgressIndicator(),
                    )
                  else
                    DropdownButtonFormField<Product>(
                      value: selectedProduct,
                      decoration: inputStyle("Pilih Produk"),
                      isExpanded: true, // Mencegah teks meluber keluar layar
                      items: products
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text("${p.name} - Rp ${p.price}"),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => selectedProduct = val);
                      },
                    ),

                  const SizedBox(height: 16),

                  // INPUT JUMLAH / QTY
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: inputStyle("Jumlah Pembelian"),
                  ),

                  const SizedBox(height: 16),

                  // MATA UANG ASAL
                  DropdownButtonFormField<String>(
                    value: fromCurrency,
                    decoration: inputStyle("Dari Mata Uang"),
                    items: rates.keys
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => fromCurrency = val!),
                  ),

                  const SizedBox(height: 16),

                  // MATA UANG TUJUAN
                  DropdownButtonFormField<String>(
                    value: toCurrency,
                    decoration: inputStyle("Ke Mata Uang"),
                    items: rates.keys
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => toCurrency = val!),
                  ),

                  const SizedBox(height: 20),

                  // TOMBOL HITUNG KURS
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: calculateCost,
                      icon: const Icon(Icons.calculate, color: Colors.white),
                      label: const Text(
                        "Hitung Estimasi",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ===== TAMPILAN HASIL HITUNGAN =====
            if (result.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  children: [
                    Icon(Icons.payments_outlined, size: 36, color: primaryColor),
                    const SizedBox(height: 12),
                    Text(
                      result,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade700, fontSize: 14),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.blue.shade400, width: 1.5),
      ),
    );
  }
}