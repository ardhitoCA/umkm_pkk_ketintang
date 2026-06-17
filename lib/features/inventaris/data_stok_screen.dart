import 'package:flutter/material.dart';
import 'barang_service.dart';

class DataStokScreen extends StatefulWidget {
  const DataStokScreen({super.key});

  @override
  State<DataStokScreen> createState() => _DataStokScreenState();
}

class _DataStokScreenState extends State<DataStokScreen> {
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
      setState(() => _barangList = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showInputStokDialog(Map<String, dynamic> barang) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Setoran: ${barang['nama_barang']}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah Barang Masuk',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.isEmpty) return;
                final jumlah = int.tryParse(controller.text);
                if (jumlah == null || jumlah <= 0) return;

                Navigator.pop(context);
                await _prosesInputStok(barang['id'], jumlah);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesInputStok(String id, int jumlah) async {
    try {
      await _barangService.catatMutasi(
        barangId: id,
        jenisMutasi: 'masuk',
        jumlah: jumlah,
      );
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok berhasil ditambahkan'), backgroundColor: Colors.green),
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
        title: const Text('Kelola Stok Barang'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _barangList.isEmpty
              ? const Center(child: Text('Belum ada barang yang di-ACC.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _barangList.length,
                  itemBuilder: (context, index) {
                    final item = _barangList[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(item['nama_barang'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Kategori: ${item['kategori'] ?? 'Lainnya'}\nStok Saat Ini: ${item['stok']}'),
                        trailing: ElevatedButton(
                          onPressed: () => _showInputStokDialog(item),
                          child: const Text('+ Stok'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}