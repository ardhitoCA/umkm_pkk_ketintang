import 'package:supabase_flutter/supabase_flutter.dart';

class BarangService {
  final _supabase = Supabase.instance.client;

  Future<void> tambahBarang({
    required String namaBarang,
    required double hargaSetor,
    required String kategori,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User belum terautentikasi');

      final namaPemilik = user.userMetadata?['nama'] ?? 'Anggota PKK';

      await _supabase.from('barang').insert({
        'nama_barang': namaBarang,
        'pemilik_id': user.id,
        'nama_pemilik': namaPemilik,
        'harga_setor': hargaSetor,
        'harga_jual': 0,
        'is_approved': false,
        'kategori': kategori,
      });
    } catch (e) {
      throw Exception('Gagal menambah barang: $e');
    }
  }

  Future<void> editBarang({
    required String barangId,
    required String namaBarang,
    required double hargaSetor,
    required String kategori,
  }) async {
    try {
      await _supabase.from('barang').update({
        'nama_barang': namaBarang,
        'harga_setor': hargaSetor,
        'kategori': kategori,
      }).eq('id', barangId);
    } catch (e) {
      throw Exception('Gagal mengubah barang: $e');
    }
  }

  Future<void> hapusBarang(String barangId) async {
    try {
      await _supabase.from('barang').delete().eq('id', barangId);
    } catch (e) {
      throw Exception('Gagal menghapus barang: $e');
    }
  }

  Future<void> approveBarang({
    required String barangId, 
    required double hargaJual,
  }) async {
    try {
      await _supabase.from('barang').update({
        'is_approved': true,
        'harga_jual': hargaJual,
      }).eq('id', barangId);
    } catch (e) {
      throw Exception('Gagal menyetujui barang: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getBarang({bool? isApproved}) async {
    try {
      var query = _supabase.from('barang').select();
      
      if (isApproved != null) {
        query = query.eq('is_approved', isApproved);
      }
      
      final response = await query.order('created_at');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Gagal memuat data barang: $e');
    }
  }

  Future<void> catatMutasi({
    required String barangId,
    required String jenisMutasi, 
    required int jumlah,
    String? keterangan,
  }) async {
    try {
      await _supabase.from('mutasi_stok').insert({
        'barang_id': barangId,
        'jenis_mutasi': jenisMutasi,
        'jumlah': jumlah,
        'keterangan': keterangan,
      });
    } catch (e) {
      throw Exception('Gagal mencatat mutasi: $e');
    }
  }
}