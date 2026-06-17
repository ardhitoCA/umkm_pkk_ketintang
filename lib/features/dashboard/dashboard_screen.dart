import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';
import '../kas/input_kas_screen.dart';
import '../inventaris/input_barang_screen.dart';
import '../inventaris/approval_barang_screen.dart';
import '../inventaris/data_stok_screen.dart';
import '../inventaris/penjualan_screen.dart';
import '../inventaris/retur_screen.dart';
import '../inventaris/laporan_screen.dart';
import 'grafik_penjualan_widget.dart';
import '../inventaris/riwayat_anggota_screen.dart';

class DashboardScreen extends StatelessWidget {
  final String namaUser;
  final String role;

  const DashboardScreen({
    super.key,
    required this.namaUser,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Dashboard PKK', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, size: 35, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hai, $namaUser!',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white30,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              role.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Ringkasan Hari Ini',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                const GrafikPenjualanWidget(),
                const SizedBox(height: 24),
                const Text(
                  'Menu Utama',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                    ],
                  ),
                 child: Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 15,
                    runSpacing: 20,
                    children: [
                      if (role == 'bendahara')
                        _buildMiniMenu(
                          context: context,
                          title: 'Input Kas',
                          icon: Icons.account_balance_wallet,
                          color: Colors.blue,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const InputKasScreen()),
                          ),
                        ),
                      if (role == 'anggota')
                        _buildMiniMenu(
                          context: context,
                          title: 'Pengajuan',
                          icon: Icons.add_box,
                          color: Colors.orange,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const InputBarangScreen()),
                          ),
                        ),
                      if (role == 'anggota')
                        _buildMiniMenu(
                          context: context,
                          title: 'Riwayat',
                          icon: Icons.history,
                          color: Colors.blue,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RiwayatAnggotaScreen()),
                          ),
                        ),
                      if (role == 'bendahara')
                        _buildMiniMenu(
                          context: context,
                          title: 'Data Stok',
                          icon: Icons.inventory_2,
                          color: Colors.orange,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const DataStokScreen()),
                          ),
                        ),
                      if (role == 'bendahara')
                        _buildMiniMenu(
                          context: context,
                          title: 'Retur',
                          icon: Icons.assignment_return,
                          color: Colors.brown,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ReturScreen()),
                          ),
                        ),
                      if (role == 'bendahara')
                        _buildMiniMenu(
                          context: context,
                          title: 'Penjualan',
                          icon: Icons.point_of_sale,
                          color: Colors.purple,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PenjualanScreen()),
                          ),
                        ),
                      if (role == 'ketua' || role == 'bendahara')
                        _buildMiniMenu(
                          context: context,
                          title: 'Laporan',
                          icon: Icons.assignment,
                          color: Colors.teal,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const LaporanScreen()),
                          ),
                        ),
                      if (role == 'ketua')
                        _buildMiniMenu(
                          context: context,
                          title: 'ACC Barang',
                          icon: Icons.fact_check,
                          color: Colors.redAccent,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ApprovalBarangScreen()),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniMenu({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 75,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}