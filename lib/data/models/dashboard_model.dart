// lib/data/models/dashboard_model.dart
//
// PERUBAHAN UTAMA vs versi lama:
//   • SiswaDashboard.fromJson — Laravel kirim nested:
//       data.tugas.belum_dikumpulkan
//       data.nilai.rata_rata_bulan_ini
//       data.notifikasi.unread
//       data.rekap_bulan_ini.total_hari_efektif  (sudah include di dalam map)
//       data.rekap_bulan_ini.persentase_hadir
//       mata_pelajaran → field 'nama', bukan 'nama_mata_pelajaran'
//   • OrangTuaDashboard.fromJson — Laravel TETAP kirim { success, data: {...} }
//       wrapper sesuai kode PHP terbaru (response()->json(['success'=>true,'data'=>[...]]))
//       anak diambil dari data['anak_aktif'], bukan data['anak']
//       tugas_belum_dikumpulkan ada di data langsung
//   • JadwalItem — mata_pelajaran field 'nama' (bukan 'nama_mata_pelajaran')
//   • TugasItem   — mata_pelajaran field 'nama' (bukan 'nama_mata_pelajaran')

// ── Siswa Dashboard ────────────────────────────────────────────────────────
// Laravel: { success, data: {
//   siswa, jadwal_hari_ini, hari_ini, absensi_hari_ini,
//   rekap_bulan_ini: { hadir, izin, sakit, alfa, total_hari_efektif, persentase_hadir },
//   tugas: { belum_dikumpulkan, total_dikumpulkan_bulan_ini },
//   ujian: { aktif, mendatang },
//   materi_terbaru,
//   nilai: { terbaru, rata_rata_bulan_ini },
//   total_pelanggaran_tahun_ini,
//   notifikasi: { unread, terbaru }
// } }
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
  final SiswaInfo? siswaInfo;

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
    this.siswaInfo,
  });

  factory SiswaDashboard.fromJson(Map<String, dynamic> j) {
    // Laravel kirim { success: true, data: {...} }
    final data = (j['data'] as Map<String, dynamic>?) ?? j;

    // ── rekap_bulan_ini ─────────────────────────────────────────────────
    final rekap = data['rekap_bulan_ini'] as Map<String, dynamic>? ?? {};

    // ── tugas ────────────────────────────────────────────────────────────
    // Laravel: data.tugas.belum_dikumpulkan  (list)
    //          data.tugas.total_dikumpulkan_bulan_ini (int)
    final tugasMap = data['tugas'] as Map<String, dynamic>? ?? {};
    final rawTugas = tugasMap['belum_dikumpulkan'] as List? ?? [];

    // ── nilai ────────────────────────────────────────────────────────────
    // Laravel: data.nilai.rata_rata_bulan_ini (double)
    final nilaiMap = data['nilai'] as Map<String, dynamic>? ?? {};

    // ── notifikasi ────────────────────────────────────────────────────────
    // Laravel: data.notifikasi.unread (int)
    final notifMap = data['notifikasi'] as Map<String, dynamic>? ?? {};

    // ── siswa info ────────────────────────────────────────────────────────
    final siswaRaw = data['siswa'] as Map<String, dynamic>?;

    return SiswaDashboard(
      jadwalHariIni: (data['jadwal_hari_ini'] as List? ?? [])
          .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      absensiHariIni: data['absensi_hari_ini'] != null
          ? AbsensiHariIni.fromJson(
              data['absensi_hari_ini'] as Map<String, dynamic>)
          : null,
      rekapBulanIni: RekapAbsensi.fromJson(rekap),
      totalHariEfektif: rekap['total_hari_efektif'] as int? ?? 0,
      persentaseHadir: rekap['persentase_hadir'] as int? ?? 0,
      tugasBelumDikumpulkan: rawTugas
          .map((e) => TugasItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalTugasDikumpulkan:
          tugasMap['total_dikumpulkan_bulan_ini'] as int? ?? 0,
      rataRataNilai: (nilaiMap['rata_rata_bulan_ini'] as num? ?? 0).toDouble(),
      totalPelanggaran: data['total_pelanggaran_tahun_ini'] as int? ?? 0,
      unreadNotifikasi: notifMap['unread'] as int? ?? 0,
      siswaInfo: siswaRaw != null ? SiswaInfo.fromJson(siswaRaw) : null,
    );
  }
}

// ── Siswa Info (embedded di dashboard) ────────────────────────────────────
class SiswaInfo {
  final int id;
  final String namaLengkap;
  final String? nis;
  final String? kelas;

  const SiswaInfo({
    required this.id,
    required this.namaLengkap,
    this.nis,
    this.kelas,
  });

  factory SiswaInfo.fromJson(Map<String, dynamic> j) => SiswaInfo(
        id: j['id'] as int? ?? 0,
        namaLengkap: j['nama_lengkap'] as String? ?? '',
        nis: j['nis'] as String?,
        kelas: j['kelas'] as String?,
      );
}

// ── Admin Dashboard ────────────────────────────────────────────────────────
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
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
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
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    final statistik = data['statistik'] as Map<String, dynamic>? ?? {};
    return GuruDashboard(
      jadwalHariIni: (data['jadwal_hari_ini'] as List? ?? [])
          .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalTugas: statistik['total_tugas'] as int? ?? 0,
      belumDinilai: statistik['tugas_belum_nilai'] as int? ?? 0,
      ujianAktif: statistik['ujian_aktif'] as int? ?? 0,
      jurnalBulanIni: statistik['jurnal_bulan_ini'] as int? ?? 0,
      unreadNotifikasi: statistik['unread_notifikasi'] as int? ?? 0,
    );
  }
}

// ── Guru Piket Dashboard ───────────────────────────────────────────────────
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
    final stats = j['stats'] as Map<String, dynamic>? ?? {};
    return PiketDashboard(
      piketCheckinHariIni: stats['piket_checkin_hari_ini'] as int? ?? 0,
      pelanggaranHariIni: stats['pelanggaran_hari_ini'] as int? ?? 0,
      izinMenunggu: stats['izin_menunggu'] as int? ?? 0,
      izinSedangKeluar: stats['izin_sedang_keluar'] as int? ?? 0,
      unreadNotifikasi: j['unread_count'] as int? ?? 0,
      sudahCheckin: j['log_hari_ini'] != null,
    );
  }
}

// ── OrangTua Dashboard ─────────────────────────────────────────────────────
// Laravel kirim: { success: true, data: {
//   orang_tua, anak_aktif, jumlah_anak,
//   absensi_hari_ini, rekap_absensi_bulan_ini,
//   tugas_belum_dikumpulkan, total_pelanggaran,
//   rata_rata_nilai, unread_notifikasi
// } }
class OrangTuaDashboard {
  final AbsensiHariIni? absensiHariIni;
  final int totalPelanggaran;
  final double? rataRataNilai;
  final int unreadNotifikasi;
  final List<TugasItem> tugasBelumDikumpulkan;
  final String? namaAnak;
  final String? kelasAnak;
  final int jumlahAnak;
  final List<RekapAbsensiOrtu> rekapAbsensiBulanIni;

  const OrangTuaDashboard({
    this.absensiHariIni,
    required this.totalPelanggaran,
    this.rataRataNilai,
    required this.unreadNotifikasi,
    required this.tugasBelumDikumpulkan,
    this.namaAnak,
    this.kelasAnak,
    this.jumlahAnak = 1,
    this.rekapAbsensiBulanIni = const [],
  });

  factory OrangTuaDashboard.fromJson(Map<String, dynamic> j) {
    // Laravel kirim { success: true, data: {...} }
    final data = (j['data'] as Map<String, dynamic>?) ?? j;

    // anak_aktif = object siswa
    final anak = data['anak_aktif'] as Map<String, dynamic>?;

    // rekap_absensi_bulan_ini = list per anak
    final rekapRaw = data['rekap_absensi_bulan_ini'] as List? ?? [];

    return OrangTuaDashboard(
      absensiHariIni: data['absensi_hari_ini'] != null
          ? AbsensiHariIni.fromJson(
              data['absensi_hari_ini'] as Map<String, dynamic>)
          : null,
      totalPelanggaran: data['total_pelanggaran'] as int? ?? 0,
      rataRataNilai: (data['rata_rata_nilai'] as num?)?.toDouble(),
      unreadNotifikasi: data['unread_notifikasi'] as int? ?? 0,
      tugasBelumDikumpulkan: (data['tugas_belum_dikumpulkan'] as List? ?? [])
          .map((e) => TugasItem.fromJsonOrtu(e as Map<String, dynamic>))
          .toList(),
      // anak_aktif → id, nama_lengkap, kelas
      namaAnak: anak?['nama_lengkap'] as String?,
      kelasAnak: anak?['kelas'] as String?,
      jumlahAnak: data['jumlah_anak'] as int? ?? 1,
      rekapAbsensiBulanIni: rekapRaw
          .map((e) => RekapAbsensiOrtu.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ── Rekap absensi untuk OrangTua (per anak) ────────────────────────────────
class RekapAbsensiOrtu {
  final int siswaId;
  final String nama;
  final String? kelas;
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;

  const RekapAbsensiOrtu({
    required this.siswaId,
    required this.nama,
    this.kelas,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
  });

  factory RekapAbsensiOrtu.fromJson(Map<String, dynamic> j) => RekapAbsensiOrtu(
        siswaId: j['siswa_id'] as int? ?? 0,
        nama: j['nama'] as String? ?? '',
        kelas: j['kelas'] as String?,
        hadir: j['hadir'] as int? ?? 0,
        izin: j['izin'] as int? ?? 0,
        sakit: j['sakit'] as int? ?? 0,
        alfa: j['alfa'] as int? ?? 0,
      );

  int get total => hadir + izin + sakit + alfa;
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
    // mata_pelajaran: Laravel kirim field 'nama' (bukan 'nama_mata_pelajaran')
    String? mapel;
    final mp = j['mata_pelajaran'];
    if (mp is String) {
      mapel = mp;
    } else if (mp is Map<String, dynamic>) {
      // coba 'nama' dulu, fallback 'nama_mata_pelajaran'
      mapel = mp['nama'] as String? ?? mp['nama_mata_pelajaran'] as String?;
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
      id: j['id'] as int? ?? 0,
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
  final String? jamMasuk;
  final String? keterangan;

  const AbsensiHariIni({
    required this.status,
    this.tanggal,
    this.jamMasuk,
    this.keterangan,
  });

  factory AbsensiHariIni.fromJson(Map<String, dynamic> j) => AbsensiHariIni(
        status: j['status'] as String? ?? 'belum',
        tanggal: j['tanggal'] as String?,
        jamMasuk: j['jam_masuk'] as String?,
        keterangan: j['keterangan'] as String?,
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

  // Siswa: mata_pelajaran.nama (field 'nama', bukan 'nama_mata_pelajaran')
  factory TugasItem.fromJson(Map<String, dynamic> j) {
    String? mapel;
    final mp = j['mata_pelajaran'];
    if (mp is String) {
      mapel = mp;
    } else if (mp is Map<String, dynamic>) {
      mapel = mp['nama'] as String? ?? mp['nama_mata_pelajaran'] as String?;
    }
    return TugasItem(
      id: j['id'] as int? ?? 0,
      judul: j['judul'] as String? ?? '',
      batasWaktu: j['batas_waktu'] as String?,
      mataPelajaran: mapel,
    );
  }

  // OrangTua: mata_pelajaran.nama_mapel (field berbeda di ortu controller)
  factory TugasItem.fromJsonOrtu(Map<String, dynamic> j) {
    String? mapel;
    final mp = j['mata_pelajaran'];
    if (mp is String) {
      mapel = mp;
    } else if (mp is Map<String, dynamic>) {
      mapel = mp['nama_mapel'] as String? ??
          mp['nama'] as String? ??
          mp['nama_mata_pelajaran'] as String?;
    }
    return TugasItem(
      id: j['id'] as int? ?? 0,
      judul: j['judul'] as String? ?? j['nama'] as String? ?? '',
      batasWaktu: j['batas_waktu'] as String?,
      mataPelajaran: mapel,
    );
  }
}
