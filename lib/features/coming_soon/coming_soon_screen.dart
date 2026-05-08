import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.routePath});
  final String routePath;

  String get _pageTitle {
    final map = {
      '/notifikasi': 'Notifikasi',
      '/pengumuman': 'Pengumuman',
      '/jadwal': 'Jadwal',
      '/tugas': 'Tugas',
      '/nilai': 'Nilai',
      '/absensi': 'Absensi',
      '/materi': 'Materi',
      '/ujian': 'Ujian',
      '/kedisiplinan': 'Kedisiplinan',
      '/jurnal': 'Jurnal Mengajar',
      '/izin-keluar': 'Izin Keluar',
      '/ketersediaan': 'Ketersediaan',
      '/piket-log': 'Log Piket',
      '/piket-pelanggaran': 'Pelanggaran',
      '/piket-izin': 'Izin Keluar Siswa',
      '/piket-laporan': 'Laporan Harian',
      '/piket-absensi-guru': 'Absensi Guru',
      '/piket-scan-qr': 'Scan QR Guru',
      '/admin-users': 'Data Pengguna',
      '/admin-guru': 'Data Guru',
      '/admin-siswa': 'Data Siswa',
      '/admin-orang-tua': 'Data Orang Tua',
      '/admin-kelas': 'Data Kelas',
      '/admin-mapel': 'Mata Pelajaran',
      '/admin-jadwal': 'Jadwal Pelajaran',
      '/admin-absensi': 'Absensi Siswa',
      '/admin-pelanggaran': 'Pelanggaran',
      '/admin-laporan': 'Laporan & Analitik',
      '/admin-tugas': 'Tugas',
      '/admin-nilai': 'Nilai Siswa',
      '/admin-izin': 'Izin Keluar',
      '/admin-piket': 'Monitoring Piket',
      '/ortu-absensi': 'Kehadiran Anak',
      '/ortu-nilai': 'Nilai Anak',
      '/ortu-tugas': 'Tugas Anak',
      '/ortu-kedisiplinan': 'Kedisiplinan Anak',
    };
    return map[routePath] ?? 'Halaman';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.brand50,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.brand100, width: 2),
              ),
              child: const Center(
                child: Text('🚧', style: TextStyle(fontSize: 38)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _pageTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Fitur ini sedang dalam\npengembangan.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 14, color: AppColors.text3, height: 1.5),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.yellowBg,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: AppColors.yellow.withOpacity(0.3)),
              ),
              child: const Text(
                'Coming Soon',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.yellow,
                ),
              ),
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              onPressed: () => context.go('/dashboard'),
              icon: const Icon(Icons.arrow_back, size: 15),
              label: const Text('Kembali ke Dashboard'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brand600,
                side: const BorderSide(color: AppColors.brand600),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
