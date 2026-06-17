import 'package:flutter/material.dart';
import 'barang_service.dart';

class ApprovalBarangScreen extends StatefulWidget {
  const ApprovalBarangScreen({super.key});

  @override
  State<ApprovalBarangScreen> createState() => _ApprovalBarangScreenState();
}

class _ApprovalBarangScreenState extends State<ApprovalBarangScreen> {
  final _barangService = BarangService();
  List<Map<String, dynamic>> _pendingList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingBarang();
  }

  Future<void> _loadPendingBarang() async {
    setState(() => _isLoading = true);
    try {
      // Hanya memanggil data yang belum di-ACC
      final data = await _barangService.getBarang(isApproved: false);
      setState(() => _pendingList = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Munculkan Pop-Up Konfirmasi (Tanpa perlu input manual, otomatis +500)
  void _tampilDialogApproval(Map<String, dynamic> barang) {
    // Sistem otomatis menghitung margin 500
    final double hargaJualOtomatis = barang['harga_setor'] + 500;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text('ACC ${barang['nama_barang']}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Penjual: ${barang['nama_pemilik']}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Divider(),
              Text('Harga Setor / Modal : Rp ${barang['harga_setor']}'),
              const Text(
                'Margin Kas PKK      : Rp 500',
                style: TextStyle(color: Colors.green),
              ),
              const Divider(),
              Text(
                'Harga Etalase       : Rp $hargaJualOtomatis',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context); // Tutup dialog
                _prosesApproval(barang['id'], hargaJualOtomatis);
              },
              child: const Text(
                'ACC Sekarang',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesApproval(String id, double hargaJual) async {
    try {
      await _barangService.approveBarang(barangId: id, hargaJual: hargaJual);
      _loadPendingBarang(); // Refresh daftar antrean

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barang disetujui & siap dijual!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal ACC: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Antrean ACC Barang')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pendingList.isEmpty
          ? const Center(child: Text('Tidak ada barang yang menunggu ACC.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _pendingList.length,
              itemBuilder: (context, index) {
                final item = _pendingList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.orange,
                      child: Icon(Icons.pending_actions, color: Colors.white),
                    ),
                    title: Text(
                      item['nama_barang'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Dari: ${item['nama_pemilik']}\nModal: Rp ${item['harga_setor']}',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _tampilDialogApproval(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('ACC'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
