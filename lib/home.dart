import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'inventori.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String kategori = 'Semua';
  String keyword = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ===== LOAD DATA =====
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString('inventory_storage');

    if (dataString != null) {
      List decoded = jsonDecode(dataString);
      setState(() {
        inventoryItems = decoded.map<Map<String, dynamic>>((item) {
          return {
            'nama': item['nama'],
            'stok': item['stok'],
            'harga': item['harga'],
            'kategori': item['kategori'],
            'image': item['imagePath'] != null ? File(item['imagePath']) : null,
            'updated': DateTime.parse(item['updated']),
          };
        }).toList();
      });
    }
  }

  // ===== SYNC STORAGE =====
  Future<void> _syncStorage() async {
    final prefs = await SharedPreferences.getInstance();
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
    await prefs.setString('inventory_storage', jsonEncode(dataMap));
  }

  // ===== LOGOUT =====
  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ===== FILTER + SEARCH =====
  List<Map<String, dynamic>> get items {
    List<Map<String, dynamic>> filtered = kategori == 'Semua'
        ? inventoryItems
        : inventoryItems.where((e) => e['kategori'] == kategori).toList();

    if (keyword.isEmpty) return filtered;

    return filtered
        .where((e) =>
            e['nama'].toString().toLowerCase().contains(keyword.toLowerCase()))
        .toList();
  }

  int get totalProduk => items.length;

  int get totalNilai =>
      items.fold(0, (s, e) => s + ((e['stok'] as int) * (e['harga'] as int)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F2),

      // ===== APP BAR =====
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.greenAccent, Colors.green],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Inventory Dash',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: () => _logout(context),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: DropdownButton<String>(
              value: kategori,
              dropdownColor: Colors.green,
              underline: const SizedBox(),
              icon: const Icon(Icons.filter_list, color: Colors.white),
              style: const TextStyle(color: Colors.white),
              items: ['Semua', 'Makanan', 'Minuman', 'Barang']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => kategori = v!),
            ),
          ),
        ],
      ),

      // ===== ADD BUTTON =====
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InventoriPage()),
          );
          if (result == true) _loadData();
        },
      ),

      // ===== BODY =====
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => keyword = v),
              decoration: InputDecoration(
                hintText: 'Cari barang...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // STAT
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _StatMini(
                  title: 'Total Produk',
                  value: totalProduk.toString(),
                  icon: Icons.inventory_2_rounded,
                  color: Colors.greenAccent,
                ),
                const SizedBox(width: 12),
                _StatMini(
                  title: 'Total Nilai',
                  value: 'Rp $totalNilai',
                  icon: Icons.account_balance_wallet_rounded,
                  color: Colors.green.shade600,
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Daftar Inventori',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          // LIST
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Data tidak ditemukan'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      final index = inventoryItems.indexOf(item);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              image: item['image'] != null
                                  ? DecorationImage(
                                      image: FileImage(item['image']),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: Colors.green.shade50,
                            ),
                            child: item['image'] == null
                                ? const Icon(Icons.inventory)
                                : null,
                          ),
                          title: Text(item['nama'],
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${item['kategori']} • Stok ${item['stok']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => InventoriPage(
                                        data: item,
                                        index: index,
                                      ),
                                    ),
                                  );
                                  _loadData();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    inventoryItems.removeAt(index);
                                  });
                                  _syncStorage();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ===== STAT CARD =====
class _StatMini extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatMini({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 12)),
            Text(value,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
