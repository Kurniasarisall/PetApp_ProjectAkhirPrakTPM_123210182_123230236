class Product {
  final String name;
  final int price; // dalam IDR

  Product(this.name, this.price);
}

class ProductService {
  static Future<List<Product>> getProducts(String category) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (category == "Makanan") {
      return [
        Product("Whiskas Wet Food", 12000),
        Product("Royal Canin Dry Food", 85000),
        Product("Pro Plan Cat Food", 95000),
        Product("Pedigree Dog Food", 78000),
      ];
    }

    if (category == "Kesehatan") {
      return [
        Product("Vitamin Kucing", 45000),
        Product("Obat Cacing", 30000),
        Product("Antibiotik Hewan", 75000),
        Product("Shampoo Anti Jamur", 55000),
      ];
    }

    // grooming tetap dummy
    return [
      Product("Grooming Basic", 100000),
      Product("Grooming Premium", 150000),
    ];
  }
}
