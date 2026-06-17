import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GrafikPenjualanWidget extends StatefulWidget {
  const GrafikPenjualanWidget({super.key});

  @override
  State<GrafikPenjualanWidget> createState() => _GrafikPenjualanWidgetState();
}

class _GrafikPenjualanWidgetState extends State<GrafikPenjualanWidget> {
  final _supabase = Supabase.instance.client;
  List<double> _weeklyData = List.filled(7, 0.0);
  List<String> _weeklyLabels = List.filled(7, '');
  bool _isLoading = true;
  double _maxVal = 1.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _getWeekdayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Sen';
      case 2:
        return 'Sel';
      case 3:
        return 'Rab';
      case 4:
        return 'Kam';
      case 5:
        return 'Jum';
      case 6:
        return 'Sab';
      case 7:
        return 'Min';
      default:
        return '';
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(const Duration(days: 6));
      final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      final startDateStr = startDate.toIso8601String().split('T')[0];

      final response = await _supabase
          .from('mutasi_stok')
          .select('jumlah, created_at, barang(harga_jual)')
          .eq('jenis_mutasi', 'keluar')
          .gte('created_at', startDateStr);

      List<double> tempWeekly = List.filled(7, 0.0);
      List<String> tempLabels = List.filled(7, '');

      for (int i = 0; i < 7; i++) {
        final day = startDate.add(Duration(days: i));
        tempLabels[i] = _getWeekdayName(day.weekday);
      }

      for (var item in response) {
        final dateStr = item['created_at'] as String;
        final date = DateTime.parse(dateStr).toLocal();
        final itemDate = DateTime(date.year, date.month, date.day);
        final difference = itemDate.difference(startDate).inDays;

        if (difference >= 0 && difference < 7) {
          final barang = item['barang'] as Map<String, dynamic>;
          final hargaJual = (barang['harga_jual'] as num).toDouble();
          final jumlah = item['jumlah'] as int;
          tempWeekly[difference] += (hargaJual * jumlah);
        }
      }

      double maxV = 1.0;
      for (var val in tempWeekly) {
        if (val > maxV) maxV = val;
      }

      setState(() {
        _weeklyData = tempWeekly;
        _weeklyLabels = tempLabels;
        _maxVal = maxV;
      });
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Omset 7 Hari Terakhir',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (index) {
                      final barHeightRatio = _weeklyData[index] / _maxVal;
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor:
                                  barHeightRatio > 0 ? barHeightRatio : 0.05,
                              child: Container(
                                width: 25,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(_weeklyLabels[index],
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold)),
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
    );
  }
}