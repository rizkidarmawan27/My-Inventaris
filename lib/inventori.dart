import 'dart:io';
import 'dart:convert'; // Untuk jsonEncode dan jsonDecode
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart'; // Tempat inventoryItems didefinisikan

class InventoriPage extends StatefulWidget {
  final Map<String, dynamic>? data;
  final int? index;

  const InventoriPage({super.key, this.data, this.index});

  @override
  State<InventoriPage> createState() => _InventoriPageState();
}

class _InventoriPageState extends State<InventoriPage> {
  final nama = TextEditingController();
  final stok = TextEditingController();
  final harga = TextEditingController();

  String kategori = 'Makanan';
  File? image;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      nama.text = widget.data!['nama'];
      stok.text = widget.data!['stok'].toString();
      harga.text = widget.data!['harga'].toString();
      kategori = widget.data!['kategori'];
      image = widget.data!['image'];
    }
  }

  // Fungsi untuk menyimpan seluruh list ke Local Storage
// Ubah fungsi simpanKeLocalStorage di inventori.dart
Future<void> simpanKeLocalStorage() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  
  List<Map<String, dynamic>> dataMap = inventoryItems.map((item) {
    return {
      'nama': item['nama'],
      'stok': item['stok'],
      'harga': item['harga'],
      'kategori': item['kategori'],
      'imagePath': item['image']?.path, 
      'updated': (item['updated'] as DateTime).toIso8601String(),
    };
  }).toList();

  // SAMAKAN KUNCI DISINI: 'inventory_storage'
  await prefs.setString('inventory_storage', jsonEncode(dataMap));
}

  void simpan() async {
    if (nama.text.isEmpty || stok.text.isEmpty || harga.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field wajib diisi!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final dataBaru = {
      'nama': nama.text,
      'stok': int.tryParse(stok.text) ?? 0,
      'harga': int.tryParse(harga.text) ?? 0,
      'kategori': kategori,
      'image': image,
      'updated': DateTime.now(),
    };

    // Update list di memory (main.dart)
    setState(() {
      if (widget.index == null) {
        inventoryItems.add(dataBaru);
      } else {
        inventoryItems[widget.index!] = dataBaru;
      }
    });

    // Simpan permanen ke SharedPreferences
    await simpanKeLocalStorage();

    if (!mounted) return;
    Navigator.pop(context, true); 
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.greenAccent),
      labelStyle: const TextStyle(color: Colors.grey),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.greenAccent, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.index != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F2),
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green, Colors.green],
            ),
          ),
        ),
        title: Text(
          isEdit ? 'Update Produk' : 'Tambah Produk Baru',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picked = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                      );
                      if (picked != null) {
                        setState(() => image = File(picked.path));
                      }
                    },
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 5,
                          )
                        ],
                        border: Border.all(color: Colors.orange.shade100, width: 2),
                        image: image != null
                            ? DecorationImage(
                                image: FileImage(image!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: image == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_rounded, color: Colors.green, size: 40),
                                SizedBox(height: 8),
                                Text('Upload Foto', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            )
                          : null,
                    ),
                  ),
                  if (image != null)
                    TextButton(
                      onPressed: () => setState(() => image = null),
                      child: const Text('Hapus Foto', style: TextStyle(color: Colors.green)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text('Informasi Produk', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800, fontSize: 16)),
            const SizedBox(height: 16),
            TextField(
              controller: nama,
              decoration: _inputStyle('Nama Produk', Icons.shopping_bag_outlined),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: kategori,
              decoration: _inputStyle('Kategori', Icons.category_outlined),
              items: ['Makanan', 'Minuman', 'Barang']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => kategori = v!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: stok,
                    keyboardType: TextInputType.number,
                    decoration: _inputStyle('Stok', Icons.inventory_2_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: harga,
                    keyboardType: TextInputType.number,
                    decoration: _inputStyle('Harga (Rp)', Icons.payments_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(
                  colors: [Colors.greenAccent, Colors.green],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: ElevatedButton(
                onPressed: simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  isEdit ? 'UPDATE DATA' : 'SIMPAN DATA',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}