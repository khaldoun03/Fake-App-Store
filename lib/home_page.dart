import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'favorites_page.dart';
import 'product_model.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Box<Product> favoriteBox;
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    favoriteBox = Hive.box<Product>('favorites');
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('https://fakestoreapi.com/products'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          products = data.map((json) => Product.fromJson(json)).toList();
        });
        print('Fetched ${products.length} products from API');
      } else {
        print('Failed to fetch products: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching products: $e');
    }
  }

  void toggleFavorite(Product product) {
    if (favoriteBox.containsKey(product.id)) {
      favoriteBox.delete(product.id);
      print('Removed product ${product.title} from favorites');
    } else {
      favoriteBox.put(product.id, product);
      print('Added product ${product.title} to favorites');
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Products',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
      ),
      body: products.isEmpty
          ? Center(
        child: CircularProgressIndicator(),
      )
          : ListView.separated(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          final isFavorited = favoriteBox.containsKey(product.id);
          return ListTile(
            leading: Image.network(
              product.image,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
            ),
            title: Text(
              product.title,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              product.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: Icon(
                isFavorited ? Icons.favorite : Icons.favorite_border,
                color: isFavorited ? Colors.red : Colors.grey,
              ),
              onPressed: () => toggleFavorite(product),
            ),
          );
        },
        separatorBuilder: (context, index) => Divider(color: Colors.blue, thickness: 1),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FavoritesPage()),
            );
          }
        },
      ),
    );
  }
}