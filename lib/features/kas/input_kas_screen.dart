import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'kas_service.dart';

class InputKasScreen extends StatefulWidget {
  const InputKasScreen({super.key});

  @override
  State<InputKasScreen> createState() => _InputKasScreenState();
}

class _InputKasScreenState extends State<InputKasScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _keteranganController = TextEditingController();
  final _kasService = KasService();
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _kategoriList = [];
  String? _selectedKategoriId;
  Uint8List? _notaBytes;
  String? _notaFileName;
  bool _isLoading = false;
  bool _isLoadingKategori = true;

  @override
  void initState() {
    super.initState();
    _fetchKategori();
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _fetchKategori() async {
    try {
      final data = await _supabase.from('kategori_kas').select();
      setState(() {
        _kategoriList = List<Map<String, dynamic>>.from(data);
        _isLoadingKategori = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kategori: $e')),
      );
      setState(() => _isLoadingKategori = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _notaBytes = bytes;
        _notaFileName = pickedFile.name;
      });
    }
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKategoriId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori terlebih dahulu')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? notaUrl;
      
      if (_notaBytes != null && _notaFileName != null) {
        final ext = _notaFileName!.split('.').last;
        final uniqueName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
        notaUrl = await _kasService.uploadNota(_notaBytes!, uniqueName);
      }

      await _kasService.tambahTransaksi(
        kategoriId: _selectedKategoriId!,
        nominal: double.parse(_nominalController.text),
        keterangan: _keteranganController.text,
        buktiNotaUrl: notaUrl,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil disimpan!')),
      );
      Navigator.of(context).pop(); // Kembali ke halaman sebelumnya
      
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Transaksi Kas')),
      body: _isLoadingKategori 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Kategori Transaksi',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedKategoriId,
                    items: _kategoriList.map((kategori) {
                      return DropdownMenuItem<String>(
                        value: kategori['id'].toString(),
                        child: Text('${kategori['nama_kategori']} (${kategori['jenis']})'),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedKategoriId = val),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      border: OutlineInputBorder(),
                      prefixText: 'Rp ',
                    ),
                    validator: (val) => val == null || val.isEmpty ? 'Nominal wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _keteranganController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) => val == null || val.isEmpty ? 'Keterangan wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.receipt_long),
                    label: Text(_notaFileName ?? 'Upload Bukti Nota (Opsional)'),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitData,
                      child: _isLoading 
                        ? const CircularProgressIndicator()
                        : const Text('Simpan Transaksi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}