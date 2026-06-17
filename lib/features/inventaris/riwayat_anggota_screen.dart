import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'barang_service.dart';

class RiwayatAnggotaScreen extends StatefulWidget {
  const RiwayatAnggotaScreen({super.key});

  @override
  State<RiwayatAnggotaScreen> createState() => _RiwayatAnggotaScreenState();
}

class _RiwayatAnggotaScreenState extends State<RiwayatAnggotaScreen> {
  final _supabase = Supabase.instance.client;
  final _barangService = BarangService();
  List<Map<String, dynamic>> _riwayatList = [];
  bool _isLoading = true;

  final List<String> _kategoriList = [
    'Jajanan Basah',
    'Camilan Kering',
    'Minuman',
    'Makanan Berat',
    'Lainnya'
  ];

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    setState(() => _isLoading = true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      final response = await _supabase
          .from('barang')
          .select('id, nama_barang, kategori, harga_setor, harga_jual, stok, is_approved, mutasi_stok(jumlah, jenis_mutasi)')
          .eq('pemilik_id', userId)
          .order('created_at', ascending: false);

      final List<Map<String, dynamic>> parsedData = [];

      for (var item in response) {
        int terjual = 0;
        final mutasi = item['mutasi_stok'] as List<dynamic>? ?? [];
        for (var m in mutasi) {
          if (m['jenis_mutasi'] == 'keluar') {
            terjual += m['jumlah'] as int;
          }
        }

        parsedData.add({
          'id': item['id'],
          'nama_barang': item['nama_barang'],
          'kategori': item['kategori'] ?? 'Lainnya',
          'status': item['is_approved'] ? 'Di etalase' : 'Menunggu ACC',
          'is_approved': item['is_approved'],
          'harga_setor': item['harga_setor'],
          'stok_sisa': item['stok'],
          'terjual': terjual,
          'pendapatan': terjual * (item['harga_setor'] as num).toDouble(),
        });
      }

      setState(() => _riwayatList = parsedData);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showDeleteDialog(String id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Pengajuan'),
          content: const Text('Yakin ingin membatalkan pengajuan barang ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);
                await _prosesHapus(id);
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesHapus(String id) async {
    try {
      await _barangService.hapusBarang(id);
      _loadRiwayat();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan dibatalkan'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showEditDialog(Map<String, dynamic> item) {
    final namaController = TextEditingController(text: item['nama_barang']);
    final hargaController = TextEditingController(text: item['harga_setor'].toString());
    String selectedKategori = item['kategori'];

    if (!_kategoriList.contains(selectedKategori)) {
      selectedKategori = 'Lainnya';
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Pengajuan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(labelText: 'Nama Barang'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedKategori,
                      items: _kategoriList.map((k) {
                        return DropdownMenuItem(value: k, child: Text(k));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedKategori = val);
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Kategori'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: hargaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Harga Setor'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  onPressed: () async {
                    if (namaController.text.isEmpty || hargaController.text.isEmpty) return;
                    Navigator.pop(context);
                    await _prosesEdit(
                      item['id'],
                      namaController.text,
                      double.parse(hargaController.text),
                      selectedKategori,
                    );
                  },
                  child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _prosesEdit(String id, String nama, double harga, String kategori) async {
    try {
      await _barangService.editBarang(
        barangId: id,
        namaBarang: nama,
        hargaSetor: harga,
        kategori: kategori,
      );
      _loadRiwayat();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan diperbarui'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    }
  }

  String _formatRupiah(double value) {
    return 'Rp ${value.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penjualan Saya')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _riwayatList.isEmpty
              ? const Center(child: Text('Belum ada barang yang diajukan.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _riwayatList.length,
                  itemBuilder: (context, index) {
                    final item = _riwayatList[index];
                    final isApproved = item['is_approved'] as bool;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(item['nama_barang'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isApproved ? Colors.green.shade100 : Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(item['status'], style: TextStyle(fontSize: 12, color: isApproved ? Colors.green.shade800 : Colors.orange.shade800)),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Terjual:'),
                                Text('${item['terjual']} pcs', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Sisa Stok:'),
                                Text('${item['stok_sisa']} pcs', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Uang Hak:'),
                                Text(_formatRupiah(item['pendapatan']), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
                              ],
                            ),
                            if (!isApproved) ...[
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _showEditDialog(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _showDeleteDialog(item['id']),
                                  ),
                                ],
                              ),
                            ]
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}