import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// --- MODEL DATA ---
class ProductModel {
  final int? id;
  final String name;
  final String description;
  final int price;
  final String? githubUrl; // Untuk menampung link github saat submit

  ProductModel({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    this.githubUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] is int 
          ? json['price'] 
          : double.parse(json['price'].toString()).toInt(),
      githubUrl: json['github_url'],
    );
  }
}

// --- API SERVICE ---
class ApiService {
  final String baseUrl = 'https://task.itprojects.web.id/api';

  // Ambil token dari memori HP
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // FUNGSI LOGIN (Pastikan field 'username' dan 'password' benar)
  Future<bool> login(String nim, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': nim.trim(), // API biasanya pakai field 'username' untuk NIM
          'password': password.trim(),
        }),
      );

      print("Login Status: ${response.statusCode}");
      print("Login Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Sesuaikan dengan struktur JSON API kamu
        if (data['success'] == true || data['data'] != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', data['data']['token']);
          return true;
        }
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // FUNGSI SUBMIT TUGAS (Dipakai di Tombol Header)
  Future<bool> submitAssignment({
    required String name,
    required int price,
    required String githubUrl,
    String description = "Tugas Flutter",
  }) async {
    final token = await getToken();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products/submit'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'price': price,
          'description': description,
          'github_url': githubUrl,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // FUNGSI TAMBAH PRODUK BIASA (Dipakai di AddProductScreen / Tombol +)
  Future<bool> addProduct(ProductModel product) async {
    final token = await getToken();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': product.name,
          'price': product.price,
          'description': product.description,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}