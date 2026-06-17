import 'package:flutter/material.dart';
import 'barang_service.dart';

class ReturScreen extends StatefulWidget {
  const ReturScreen({super.key});

  @override
  State<ReturScreen> createState() => _ReturScreenState();
}

class _ReturScreenState extends State<ReturScreen> {
  final _barangService = BarangService();
  List<Map<String, dynamic>> _barangList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _barangService.getBarang(isApproved: true);
      setState(() {
        _barangList = data.where((item) => (item['stok'] as int) > 0).toList();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showReturDialog(Map<String, dynamic> barang) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Retur ${barang['nama_barang']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sisa Stok di Etalase: ${barang['stok']}'),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Barang Diretur',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
              onPressed: () async {
                if (controller.text.isEmpty) return;
                final jumlah = int.tryParse(controller.text);
                if (jumlah == null || jumlah <= 0 || jumlah > barang['stok']) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Jumlah tidak valid')),
                  );
                  return;
                }

                Navigator.pop(context);
                await _prosesRetur(barang['id'], jumlah);
              },
              child: const Text('Retur', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesRetur(String id, int jumlah) async {
    try {
      await _barangService.catatMutasi(
        barangId: id,
        jenisMutasi: 'retur',
        jumlah: jumlah,
      );
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Retur berhasil dicatat'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retur Sisa Barang'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _barangList.isEmpty
              ? const Center(child: Text('Tidak ada barang dengan sisa stok.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _barangList.length,
                  itemBuilder: (context, index) {
                    final item = _barangList[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.brown,
                          child: Icon(Icons.assignment_return, color: Colors.white),
                        ),
                        title: Text(item['nama_barang'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Sisa Stok: ${item['stok']}'),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.brown,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _showReturDialog(item),
                          child: const Text('Retur'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}