import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import 'add_product_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final apiService = ApiService();
  
  // Controller untuk Form Submit Tugas
  final submitNameController = TextEditingController();
  final submitPriceController = TextEditingController();
  final githubController = TextEditingController();
  
  List<ProductModel> products = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getProducts();
  }

  String formatCurrency(int price) {
    String priceStr = price.toString();
    String result = "";
    int count = 0;
    for (int i = priceStr.length - 1; i >= 0; i--) {
      result = priceStr[i] + result;
      count++;
      if (count % 3 == 0 && i != 0) result = "." + result;
    }
    return result;
  }

  void getProducts() async {
    setState(() => isLoading = true);
    final token = await apiService.getToken();
    try {
      final response = await http.get(
        Uri.parse('https://task.itprojects.web.id/api/products'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawData = data['data']['products'];
        setState(() {
          products = rawData.map((e) => ProductModel.fromJson(e)).toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void deleteProduct(int id) async {
    final token = await apiService.getToken();
    await http.delete(
      Uri.parse('https://task.itprojects.web.id/api/products/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    getProducts();
  }

  // MODAL UNTUK INPUT NAMA, HARGA, GITHUB (SUBMIT TUGAS)
 // LOGIKA SUBMIT TUGAS: Input Produk Baru + Link GitHub
  void showSubmitDialog() {
    // Controller tambahan untuk deskripsi
    final nameSubmitCtrl = TextEditingController();
    final priceSubmitCtrl = TextEditingController();
    final descSubmitCtrl = TextEditingController();
    final githubSubmitCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // User tidak bisa asal klik luar untuk tutup
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 10),
            Text('Submit Tugas', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BOX PERINGATAN
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: const Text(
                  "⚠️ PERINGATAN: Submit tugas hanya dapat dilakukan 1 KALI. Pastikan data sudah benar!",
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              
              _buildPopupField(nameSubmitCtrl, "Nama Produk", Icons.shopping_bag),
              const SizedBox(height: 10),
              _buildPopupField(priceSubmitCtrl, "Harga Produk", Icons.payments, isNumber: true),
              const SizedBox(height: 10),
              _buildPopupField(descSubmitCtrl, "Deskripsi Tugas", Icons.description, maxLines: 2),
              const SizedBox(height: 10),
              _buildPopupField(githubSubmitCtrl, "Link GitHub Repo", Icons.link),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Batal', style: TextStyle(color: Colors.grey))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xffEC4899),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () async {
              if (nameSubmitCtrl.text.isEmpty || priceSubmitCtrl.text.isEmpty || 
                  githubSubmitCtrl.text.isEmpty || descSubmitCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Semua data wajib diisi!"))
                );
                return;
              }
              
              // Proses submit ke API
              bool success = await apiService.submitAssignment(
                name: nameSubmitCtrl.text,
                price: int.parse(priceSubmitCtrl.text),
                githubUrl: githubSubmitCtrl.text.trim(),
                // description: descSubmitCtrl.text, // Jika API kamu sudah support kirim deskripsi custom
              );

              if (!mounted) return;
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? "Berhasil Submit Tugas!" : "Gagal! Anda mungkin sudah pernah submit."),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
              if (success) getProducts();
            },
            child: const Text('Kirim Sekarang', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Helper Widget untuk TextField di dalam Popup
  Widget _buildPopupField(TextEditingController ctrl, String hint, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: const Color(0xffEC4899)),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFFF4F8),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xffEC4899),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductScreen()));
          getProducts();
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Produk', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xffEC4899), Color(0xffF472B6)]),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(35), bottomRight: Radius.circular(35)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Products', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  InkWell(
                    onTap: showSubmitDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: const Text('Submit Tugas', style: TextStyle(color: Color(0xffEC4899), fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xffEC4899)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            children: [
                              Container(
                                width: 60, height: 70,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: const LinearGradient(colors: [Color(0xffF9A8D4), Color(0xffEC4899)]),
                                ),
                                child: const Icon(Icons.category_rounded, color: Colors.white, size: 30),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    Text(product.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Rp ${formatCurrency(product.price)}', style: const TextStyle(color: Color(0xffDB2777), fontWeight: FontWeight.bold)),
                                        IconButton(onPressed: () => deleteProduct(product.id!), icon: const Icon(Icons.delete_outline, color: Colors.red)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}