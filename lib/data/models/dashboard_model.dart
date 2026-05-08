// lib/data/models/dashboard_model.dart

// ── Siswa Dashboard ────────────────────────────────────────────────────────
// Laravel: { success, data: { jadwal_hari_ini, absensi_hari_ini, rekap_bulan_ini,
//   total_hari_efektif, persentase_hadir, tugas_belum_dikumpulkan,
//   total_tugas_dikumpulkan, rata_rata_nilai, total_pelanggaran, unread_notifikasi } }
class SiswaDashboard {
  final List<JadwalItem> jadwalHariIni;
  final AbsensiHariIni? absensiHariIni;
  final RekapAbsensi rekapBulanIni;
  final int totalHariEfektif;
  final int persentaseHadir;
  final List<TugasItem> tugasBelumDikumpulkan;
  final int totalTugasDikumpulkan;
  final double rataRataNilai;
  final int totalPelanggaran;
  final int unreadNotifikasi;

  const SiswaDashboard({
    required this.jadwalHariIni,
    this.absensiHariIni,
    required this.rekapBulanIni,
    required this.totalHariEfektif,
    required this.persentaseHadir,
    required this.tugasBelumDikumpulkan,
    required this.totalTugasDikumpulkan,
    required this.rataRataNilai,
    required this.totalPelanggaran,
    required this.unreadNotifikasi,
  });

  factory SiswaDashboard.fromJson(Map<String, dynamic> j) {
    final data = j['data'] as Map<String, dynamic>;
    return SiswaDashboard(
      jadwalHariIni: (data['jadwal_hari_ini'] as List? ?? [])
          .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      absensiHariIni: data['absensi_hari_ini'] != null
          ? AbsensiHariIni.fromJson(
              data['absensi_hari_ini'] as Map<String, dynamic>)
          : null,
      rekapBulanIni: RekapAbsensi.fromJson(
          data['rekap_bulan_ini'] as Map<String, dynamic>? ?? {}),
      totalHariEfektif: data['total_hari_efektif'] as int? ?? 0,
      persentaseHadir: data['persentase_hadir'] as int? ?? 0,
      tugasBelumDikumpulkan: (data['tugas_belum_dikumpulkan'] as List? ?? [])
          .map((e) => TugasItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalTugasDikumpulkan: data['total_tugas_dikumpulkan'] as int? ?? 0,
      rataRataNilai: (data['rata_rata_nilai'] as num? ?? 0).toDouble(),
      totalPelanggaran: data['total_pelanggaran'] as int? ?? 0,
      unreadNotifikasi: data['unread_notifikasi'] as int? ?? 0,
    );
  }
}

// ── Admin Dashboard ────────────────────────────────────────────────────────
// Laravel: { success, data: { statistik, absensi.hari_ini, pelanggaran,
//   akademik, izin, notifikasi } }
class AdminDashboard {
  final int totalSiswa;
  final int totalGuru;
  final int totalKelas;
  final int totalUser;
  final AbsensiStats absensiHariIni;
  final int pelanggaranHariIni;
  final int totalTugas;
  final int tugasBelumDinilai;
  final int izinMenunggu;
  final int izinSedangKeluar;
  final int unreadNotifikasi;

  const AdminDashboard({
    required this.totalSiswa,
    required this.totalGuru,
    required this.totalKelas,
    required this.totalUser,
    required this.absensiHariIni,
    required this.pelanggaranHariIni,
    required this.totalTugas,
    required this.tugasBelumDinilai,
    required this.izinMenunggu,
    required this.izinSedangKeluar,
    required this.unreadNotifikasi,
  });

  factory AdminDashboard.fromJson(Map<String, dynamic> j) {
    final data = j['data'] as Map<String, dynamic>;
    final statistik = data['statistik'] as Map<String, dynamic>? ?? {};
    final pelanggaran = data['pelanggaran'] as Map<String, dynamic>? ?? {};
    final akademik = data['akademik'] as Map<String, dynamic>? ?? {};
    final izin = data['izin'] as Map<String, dynamic>? ?? {};
    final notifikasi = data['notifikasi'] as Map<String, dynamic>? ?? {};
    final absensiRaw =
        data['absensi']?['hari_ini'] as Map<String, dynamic>? ?? {};

    return AdminDashboard(
      totalSiswa: statistik['total_siswa'] as int? ?? 0,
      totalGuru: statistik['total_guru'] as int? ?? 0,
      totalKelas: statistik['total_kelas'] as int? ?? 0,
      totalUser: statistik['total_user'] as int? ?? 0,
      absensiHariIni: AbsensiStats.fromJson(absensiRaw),
      pelanggaranHariIni: pelanggaran['hari_ini'] as int? ?? 0,
      totalTugas: akademik['total_tugas'] as int? ?? 0,
      tugasBelumDinilai: akademik['tugas_belum_dinilai'] as int? ?? 0,
      izinMenunggu: izin['menunggu'] as int? ?? 0,
      izinSedangKeluar: izin['sedang_keluar'] as int? ?? 0,
      unreadNotifikasi: notifikasi['unread'] as int? ?? 0,
    );
  }
}

// ── Guru Dashboard ─────────────────────────────────────────────────────────
// Laravel: { success, data: { jadwal_hari_ini, statistik: { total_tugas,
//   tugas_belum_nilai (bukan belum_dinilai!), ujian_aktif, jurnal_bulan_ini,
//   absensi_hari_ini, unread_notifikasi }, jurnal_terbaru, pengumpulan_terbaru } }
class GuruDashboard {
  final List<JadwalItem> jadwalHariIni;
  final int totalTugas;
  final int belumDinilai;
  final int ujianAktif;
  final int jurnalBulanIni;
  final int unreadNotifikasi;

  const GuruDashboard({
    required this.jadwalHariIni,
    required this.totalTugas,
    required this.belumDinilai,
    required this.ujianAktif,
    required this.jurnalBulanIni,
    required this.unreadNotifikasi,
  });

  factory GuruDashboard.fromJson(Map<String, dynamic> j) {
    final data = j['data'] as Map<String, dynamic>;
    final statistik = data['statistik'] as Map<String, dynamic>? ?? {};
    return GuruDashboard(
      jadwalHariIni: (data['jadwal_hari_ini'] as List? ?? [])
          .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalTugas: statistik['total_tugas'] as int? ?? 0,
      // FIX: Laravel kirim 'tugas_belum_nilai', bukan 'belum_dinilai'
      belumDinilai: statistik['tugas_belum_nilai'] as int? ?? 0,
      ujianAktif: statistik['ujian_aktif'] as int? ?? 0,
      jurnalBulanIni: statistik['jurnal_bulan_ini'] as int? ?? 0,
      // FIX: unread_notifikasi ada di dalam statistik untuk guru
      unreadNotifikasi: statistik['unread_notifikasi'] as int? ?? 0,
    );
  }
}

// ── Guru Piket Dashboard ───────────────────────────────────────────────────
// Laravel: flat JSON (tanpa success/data wrapper):
// { guru_aktif, log_hari_ini, hari_ini, jadwal_hari_ini, jadwal_saya,
//   stats: { piket_checkin_hari_ini, pelanggaran_hari_ini, izin_menunggu,
//             izin_sedang_keluar },
//   unread_count, notifikasi_terbaru, pengumuman, izin_menunggu (list),
//   pelanggaran_hari_ini (list), guru_sedang_piket, laporan_hari_ini }
class PiketDashboard {
  final int piketCheckinHariIni;
  final int pelanggaranHariIni;
  final int izinMenunggu;
  final int izinSedangKeluar;
  final int unreadNotifikasi;
  final bool sudahCheckin;

  const PiketDashboard({
    required this.piketCheckinHariIni,
    required this.pelanggaranHariIni,
    required this.izinMenunggu,
    required this.izinSedangKeluar,
    required this.unreadNotifikasi,
    required this.sudahCheckin,
  });

  factory PiketDashboard.fromJson(Map<String, dynamic> j) {
    // Piket tidak pakai wrapper data/success — langsung root
    final stats = j['stats'] as Map<String, dynamic>? ?? {};
    return PiketDashboard(
      piketCheckinHariIni: stats['piket_checkin_hari_ini'] as int? ?? 0,
      pelanggaranHariIni: stats['pelanggaran_hari_ini'] as int? ?? 0,
      izinMenunggu: stats['izin_menunggu'] as int? ?? 0,
      izinSedangKeluar: stats['izin_sedang_keluar'] as int? ?? 0,
      unreadNotifikasi: j['unread_count'] as int? ?? 0,
      // sudah checkin jika log_hari_ini tidak null
      sudahCheckin: j['log_hari_ini'] != null,
    );
  }
}

// ── OrangTua Dashboard ─────────────────────────────────────────────────────
// Laravel: flat JSON (tanpa success/data wrapper):
// { orang_tua, anak_list, anak, absensi_hari_ini, rekap_absensi,
//   tugas_belum_dikumpulkan, total_pelanggaran, rata_rata_nilai,
//   unread_notifikasi }
class OrangTuaDashboard {
  final AbsensiHariIni? absensiHariIni;
  final int totalPelanggaran;
  final double? rataRataNilai;
  final int unreadNotifikasi;
  final List<TugasItem> tugasBelumDikumpulkan;
  final String? namaAnak;
  final String? kelasAnak;

  const OrangTuaDashboard({
    this.absensiHariIni,
    required this.totalPelanggaran,
    this.rataRataNilai,
    required this.unreadNotifikasi,
    required this.tugasBelumDikumpulkan,
    this.namaAnak,
    this.kelasAnak,
  });

  factory OrangTuaDashboard.fromJson(Map<String, dynamic> j) {
    // FIX: Ortu tidak pakai wrapper data/success — langsung root
    // 'anak' adalah object siswa pertama
    final anak = j['anak'] as Map<String, dynamic>?;

    return OrangTuaDashboard(
      absensiHariIni: j['absensi_hari_ini'] != null
          ? AbsensiHariIni.fromJson(
              j['absensi_hari_ini'] as Map<String, dynamic>)
          : null,
      totalPelanggaran: j['total_pelanggaran'] as int? ?? 0,
      rataRataNilai: (j['rata_rata_nilai'] as num?)?.toDouble(),
      unreadNotifikasi: j['unread_notifikasi'] as int? ?? 0,
      // FIX: tugas_belum_dikumpulkan dari Laravel adalah Tugas model
      // field-nya: id, judul (dari nama/judul), batas_waktu, mata_pelajaran (relasi)
      tugasBelumDikumpulkan: (j['tugas_belum_dikumpulkan'] as List? ?? [])
          .map((e) => TugasItem.fromJsonOrtu(e as Map<String, dynamic>))
          .toList(),
      // FIX: nama anak dari field 'nama_lengkap' pada object siswa
      namaAnak: anak?['nama_lengkap'] as String?,
      // FIX: kelas dari relasi kelas.nama_kelas
      kelasAnak:
          (anak?['kelas'] as Map<String, dynamic>?)?['nama_kelas'] as String?,
    );
  }
}

// ── Shared models ──────────────────────────────────────────────────────────

class JadwalItem {
  final int id;
  final String? mataPelajaran;
  final String? kelas;
  final String? ruang;
  final String? guru;
  final String? jamMulai;
  final String? jamSelesai;

  const JadwalItem({
    required this.id,
    this.mataPelajaran,
    this.kelas,
    this.ruang,
    this.guru,
    this.jamMulai,
    this.jamSelesai,
  });

  factory JadwalItem.fromJson(Map<String, dynamic> j) {
    // Laravel kirim relasi as nested object
    // mataPelajaran: j['mata_pelajaran'] bisa berupa Map atau String
    String? mapel;
    final mp = j['mata_pelajaran'];
    if (mp is String) {
      mapel = mp;
    } else if (mp is Map<String, dynamic>) {
      mapel = mp['nama_mata_pelajaran'] as String?;
    }

    String? kelasNama;
    final kls = j['kelas'];
    if (kls is String) {
      kelasNama = kls;
    } else if (kls is Map<String, dynamic>) {
      kelasNama = kls['nama_kelas'] as String?;
    }

    String? ruangNama;
    final rng = j['ruang'];
    if (rng is String) {
      ruangNama = rng;
    } else if (rng is Map<String, dynamic>) {
      ruangNama = rng['nama_ruang'] as String?;
    }

    String? guruNama;
    final g = j['guru'];
    if (g is String) {
      guruNama = g;
    } else if (g is Map<String, dynamic>) {
      guruNama = g['nama_lengkap'] as String?;
    }

    return JadwalItem(
      id: j['id'] as int,
      mataPelajaran: mapel,
      kelas: kelasNama,
      ruang: ruangNama,
      guru: guruNama,
      jamMulai: j['jam_mulai'] as String?,
      jamSelesai: j['jam_selesai'] as String?,
    );
  }
}

class AbsensiHariIni {
  final String status;
  final String? tanggal;

  const AbsensiHariIni({required this.status, this.tanggal});

  factory AbsensiHariIni.fromJson(Map<String, dynamic> j) => AbsensiHariIni(
        status: j['status'] as String? ?? 'belum',
        tanggal: j['tanggal'] as String?,
      );

  String get statusLabel => switch (status) {
        'hadir' => 'Hadir',
        'telat' => 'Terlambat',
        'izin' => 'Izin',
        'sakit' => 'Sakit',
        'alfa' => 'Alfa',
        _ => 'Belum Absen',
      };
}

class RekapAbsensi {
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;

  const RekapAbsensi({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
  });

  factory RekapAbsensi.fromJson(Map<String, dynamic> j) => RekapAbsensi(
        hadir: j['hadir'] as int? ?? 0,
        izin: j['izin'] as int? ?? 0,
        sakit: j['sakit'] as int? ?? 0,
        alfa: j['alfa'] as int? ?? 0,
      );

  int get total => hadir + izin + sakit + alfa;
}

class AbsensiStats {
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;

  const AbsensiStats({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
  });

  factory AbsensiStats.fromJson(Map<String, dynamic> j) => AbsensiStats(
        hadir: j['hadir'] as int? ?? 0,
        izin: j['izin'] as int? ?? 0,
        sakit: j['sakit'] as int? ?? 0,
        alfa: j['alfa'] as int? ?? 0,
      );

  int get total => hadir + izin + sakit + alfa;
}

class TugasItem {
  final int id;
  final String judul;
  final String? batasWaktu;
  final String? mataPelajaran;

  const TugasItem({
    required this.id,
    required this.judul,
    this.batasWaktu,
    this.mataPelajaran,
  });

  // Untuk siswa: Laravel kirim relasi mata_pelajaran as nested Map
  factory TugasItem.fromJson(Map<String, dynamic> j) => TugasItem(
        id: j['id'] as int,
        judul: j['judul'] as String? ?? '',
        batasWaktu: j['batas_waktu'] as String?,
        mataPelajaran: (j['mata_pelajaran']
            as Map<String, dynamic>?)?['nama_mata_pelajaran'] as String?,
      );

  // FIX: Untuk ortu: field 'nama' (bukan 'judul') dan relasi mataPelajaran sama
  factory TugasItem.fromJsonOrtu(Map<String, dynamic> j) => TugasItem(
        id: j['id'] as int,
        // Laravel Tugas model pakai field 'judul'
        judul: j['judul'] as String? ?? j['nama'] as String? ?? '',
        batasWaktu: j['batas_waktu'] as String?,
        mataPelajaran: (j['mata_pelajaran']
            as Map<String, dynamic>?)?['nama_mata_pelajaran'] as String?,
      );
}
