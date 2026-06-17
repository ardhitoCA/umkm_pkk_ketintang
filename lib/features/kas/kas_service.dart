import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class KasService {
  final _supabase = Supabase.instance.client;

  // Ubah parameter File menjadi Uint8List (bisa dibaca Web & Mobile)
  Future<String?> uploadNota(Uint8List fileBytes, String namaFile) async {
    try {
      final path = 'nota_masuk/$namaFile'; 
      
      // Gunakan uploadBinary khusus untuk file bytes
      await _supabase.storage.from('nota_transaksi').uploadBinary(
        path,
        fileBytes,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
      );
      
      final publicUrl = _supabase.storage.from('nota_transaksi').getPublicUrl(path);
      return publicUrl;
      
    } catch (e) {
      throw Exception('Gagal upload nota: $e');
    }
  }

  Future<void> tambahTransaksi({
    required String kategoriId,
    required double nominal,
    required String keterangan,
    String? buktiNotaUrl,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User tidak terautentikasi');

      await _supabase.from('transaksi_kas').insert({
        'user_id': userId,
        'kategori_id': kategoriId,
        'nominal': nominal,
        'keterangan': keterangan,
        'bukti_nota': buktiNotaUrl,
      });
    } catch (e) {
      throw Exception('Gagal menyimpan record transaksi: $e');
    }
  }
}