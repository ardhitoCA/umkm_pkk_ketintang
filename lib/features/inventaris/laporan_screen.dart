import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:share_plus/share_plus.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _laporanList = [];
  bool _isLoading = true;
  double _totalOmset = 0;
  double _totalHakAnggota = 0;
  double _totalKasPkk = 0;

  @override
  void initState() {
    super.initState();
    _loadLaporan();
  }

  Future<void> _loadLaporan() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('mutasi_stok')
          .select('jumlah, created_at, barang(nama_barang, harga_setor, harga_jual, nama_pemilik)')
          .eq('jenis_mutasi', 'keluar');

      double tempOmset = 0;
      double tempHakAnggota = 0;
      double tempKasPkk = 0;

      Map<String, Map<String, dynamic>> groupedData = {};

      for (var item in response) {
        final barang = item['barang'] as Map<String, dynamic>;
        final int jumlah = item['jumlah'] as int;
        final double hargaJual = (barang['harga_jual'] as num).toDouble();
        final double hargaSetor = (barang['harga_setor'] as num).toDouble();
        final String pemilik = barang['nama_pemilik'];

        final omset = hargaJual * jumlah;
        final hakAnggota = hargaSetor * jumlah;
        final kasPkk = omset - hakAnggota;

        tempOmset += omset;
        tempHakAnggota += hakAnggota;
        tempKasPkk += kasPkk;

        if (!groupedData.containsKey(pemilik)) {
          groupedData[pemilik] = {
            'nama_pemilik': pemilik,
            'total_item_terjual': 0,
            'hak_anggota': 0.0,
            'kas_pkk': 0.0,
          };
        }

        groupedData[pemilik]!['total_item_terjual'] += jumlah;
        groupedData[pemilik]!['hak_anggota'] += hakAnggota;
        groupedData[pemilik]!['kas_pkk'] += kasPkk;
      }

      final sortedList = groupedData.values.toList()
        ..sort((a, b) => (b['hak_anggota'] as double).compareTo(a['hak_anggota'] as double));

      setState(() {
        _laporanList = sortedList;
        _totalOmset = tempOmset;
        _totalHakAnggota = tempHakAnggota;
        _totalKasPkk = tempKasPkk;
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

  void _exportLaporan() {
    if (_laporanList.isEmpty) return;

    StringBuffer csvData = StringBuffer();
    csvData.writeln('Nama Pemilik,Total Barang Terjual,Pencairan Anggota,Masuk Kas PKK');

    for (var item in _laporanList) {
      csvData.writeln('${item['nama_pemilik']},${item['total_item_terjual']},${item['hak_anggota']},${item['kas_pkk']}');
    }

    csvData.writeln('');
    csvData.writeln('TOTAL KESELURUHAN');
    csvData.writeln('Total Omset,$_totalOmset');
    csvData.writeln('Total Hak Anggota,$_totalHakAnggota');
    csvData.writeln('Total Kas PKK,$_totalKasPkk');

    Share.share(csvData.toString(), subject: 'Rekap Bagi Hasil UMKM');
  }

  String _formatRupiah(double value) {
    return 'Rp ${value.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekap Bagi Hasil UMKM'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _isLoading ? null : _exportLaporan,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.teal.shade50,
                  child: Column(
                    children: [
                      _buildSummaryRow('Total Omset Kotor', _totalOmset, Colors.black87),
                      const SizedBox(height: 8),
                      _buildSummaryRow('Total Pencairan Anggota', _totalHakAnggota, Colors.orange),
                      const Divider(),
                      _buildSummaryRow('Bersih Kas PKK', _totalKasPkk, Colors.green, isBold: true),
                    ],
                  ),
                ),
                Expanded(
                  child: _laporanList.isEmpty
                      ? const Center(child: Text('Belum ada data penjualan.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _laporanList.length,
                          itemBuilder: (context, index) {
                            final item = _laporanList[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Colors.teal,
                                  child: Icon(Icons.person, color: Colors.white),
                                ),
                                title: Text(item['nama_pemilik'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('Barang Terjual: ${item['total_item_terjual']} pcs\nMasuk Kas: ${_formatRupiah(item['kas_pkk'])}'),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text('Cairkan Uang:', style: TextStyle(fontSize: 10)),
                                    Text(_formatRupiah(item['hak_anggota']), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 15)),
                                  ],
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryRow(String title, double amount, Color color, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(
          _formatRupiah(amount),
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}