// lib/data/models/absensi_ortu_model.dart
//
// Model untuk fitur Kehadiran Orang Tua:
//   • AbsensiMapelHariIni  — GET /api/ortu/absensi/hari-ini
//   • AbsensiMapelRiwayat  — GET /api/ortu/absensi/riwayat
//   • AbsensiMapelRekap    — GET /api/ortu/absensi/rekap
//   • GerbangHariIni       — GET /api/ortu/kehadiran-gerbang/status-hari-ini
//   • GerbangRiwayat       — GET /api/ortu/kehadiran-gerbang/riwayat
//   • GerbangRekap         — GET /api/ortu/kehadiran-gerbang/rekap

// ── Shared: info anak ringkas ──────────────────────────────────────────────
class AnakInfo {
  final int id;
  final String namaLengkap;
  final String? nis;
  final String? kelas;
  final int? kelasId;

  const AnakInfo({
    required this.id,
    required this.namaLengkap,
    this.nis,
    this.kelas,
    this.kelasId,
  });

  factory AnakInfo.fromJson(Map<String, dynamic> j) => AnakInfo(
        id: j['id'] as int? ?? 0,
        namaLengkap: j['nama_lengkap'] as String? ?? '',
        nis: j['nis'] as String?,
        kelas: j['kelas'] as String?,
        kelasId: j['kelas_id'] as int?,
      );
}

// ── Shared: item absensi mapel ─────────────────────────────────────────────
class AbsensiMapelItem {
  final int id;
  final String? tanggal;
  final String status;
  final String? jamMasuk;
  final String? keterangan;
  final String? mataPelajaran;
  final String? dicatatOleh;

  const AbsensiMapelItem({
    required this.id,
    this.tanggal,
    required this.status,
    this.jamMasuk,
    this.keterangan,
    this.mataPelajaran,
    this.dicatatOleh,
  });

  factory AbsensiMapelItem.fromJson(Map<String, dynamic> j) => AbsensiMapelItem(
        id: j['id'] as int? ?? 0,
        tanggal: j['tanggal'] as String?,
        status: j['status'] as String? ?? 'belum',
        jamMasuk: j['jam_masuk'] as String?,
        keterangan: j['keterangan'] as String?,
        mataPelajaran: j['mata_pelajaran'] as String?,
        dicatatOleh: j['dicatat_oleh'] as String?,
      );

  String get statusLabel => switch (status) {
        'hadir' => 'Hadir',
        'telat' => 'Terlambat',
        'izin' => 'Izin',
        'sakit' => 'Sakit',
        'alfa' => 'Alfa',
        _ => 'Belum',
      };
}

// ── Rekap absensi mapel (hadir/izin/sakit/alfa) ────────────────────────────
class RekapMapel {
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;
  final int telat;

  const RekapMapel({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
    this.telat = 0,
  });

  factory RekapMapel.fromJson(Map<String, dynamic> j) => RekapMapel(
        hadir: j['hadir'] as int? ?? 0,
        izin: j['izin'] as int? ?? 0,
        sakit: j['sakit'] as int? ?? 0,
        alfa: j['alfa'] as int? ?? 0,
        telat: j['telat'] as int? ?? 0,
      );

  int get total => hadir + izin + sakit + alfa;
}

// ── Rekap per mapel (untuk halaman rekap) ─────────────────────────────────
class RekapPerMapel {
  final String namaMapel;
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;
  final int total;

  const RekapPerMapel({
    required this.namaMapel,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
    required this.total,
  });

  factory RekapPerMapel.fromJson(Map<String, dynamic> j) => RekapPerMapel(
        namaMapel: j['nama_mapel'] as String? ?? '',
        hadir: j['hadir'] as int? ?? 0,
        izin: j['izin'] as int? ?? 0,
        sakit: j['sakit'] as int? ?? 0,
        alfa: j['alfa'] as int? ?? 0,
        total: j['total'] as int? ?? 0,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// ABSENSI MAPEL — HARI INI
// Response: { success, data: { anak, anak_list, tanggal, hari, absensi_hari_ini } }
// ─────────────────────────────────────────────────────────────────────────────
class AbsensiMapelHariIni {
  final AnakInfo anak;
  final List<AnakInfo> anakList;
  final String tanggal;
  final String hari;
  final List<AbsensiMapelItem> absensiHariIni;

  const AbsensiMapelHariIni({
    required this.anak,
    required this.anakList,
    required this.tanggal,
    required this.hari,
    required this.absensiHariIni,
  });

  factory AbsensiMapelHariIni.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    return AbsensiMapelHariIni(
      anak: AnakInfo.fromJson(data['anak'] as Map<String, dynamic>? ?? {}),
      anakList: (data['anak_list'] as List? ?? [])
          .map((e) => AnakInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      tanggal: data['tanggal'] as String? ?? '',
      hari: data['hari'] as String? ?? '',
      absensiHariIni: (data['absensi_hari_ini'] as List? ?? [])
          .map((e) => AbsensiMapelItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ABSENSI MAPEL — RIWAYAT
// Response: { success, data: { anak, anak_list, rekap, absensi, pagination } }
// ─────────────────────────────────────────────────────────────────────────────
class AbsensiMapelRiwayat {
  final AnakInfo anak;
  final List<AnakInfo> anakList;
  final RekapMapel rekap;
  final List<AbsensiMapelItem> absensi;
  final int currentPage;
  final int lastPage;
  final int total;

  const AbsensiMapelRiwayat({
    required this.anak,
    required this.anakList,
    required this.rekap,
    required this.absensi,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory AbsensiMapelRiwayat.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    final pag = data['pagination'] as Map<String, dynamic>? ?? {};
    return AbsensiMapelRiwayat(
      anak: AnakInfo.fromJson(data['anak'] as Map<String, dynamic>? ?? {}),
      anakList: (data['anak_list'] as List? ?? [])
          .map((e) => AnakInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      rekap: RekapMapel.fromJson(data['rekap'] as Map<String, dynamic>? ?? {}),
      absensi: (data['absensi'] as List? ?? [])
          .map((e) => AbsensiMapelItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: pag['current_page'] as int? ?? 1,
      lastPage: pag['last_page'] as int? ?? 1,
      total: pag['total'] as int? ?? 0,
    );
  }

  bool get hasMore => currentPage < lastPage;
}

// ─────────────────────────────────────────────────────────────────────────────
// ABSENSI MAPEL — REKAP BULANAN
// Response: { success, data: { anak, anak_list, bulan, tahun, rekap,
//             hari_per_tanggal, rekap_tahunan } }
// ─────────────────────────────────────────────────────────────────────────────
class HariAbsensi {
  final String tanggal;
  final bool adaMasuk;
  final String? status;
  final String? jamMasuk;

  const HariAbsensi({
    required this.tanggal,
    required this.adaMasuk,
    this.status,
    this.jamMasuk,
  });

  factory HariAbsensi.fromJson(Map<String, dynamic> j) => HariAbsensi(
        tanggal: j['tanggal'] as String? ?? '',
        adaMasuk: j['ada_masuk'] as bool? ?? false,
        status: j['status'] as String?,
        jamMasuk: j['jam_masuk'] as String?,
      );
}

class AbsensiMapelRekap {
  final AnakInfo anak;
  final List<AnakInfo> anakList;
  final int bulan;
  final int tahun;
  final RekapMapel rekap;
  final List<HariAbsensi> hariPerTanggal;
  final List<RekapPerMapel> rekapPerMapel;

  const AbsensiMapelRekap({
    required this.anak,
    required this.anakList,
    required this.bulan,
    required this.tahun,
    required this.rekap,
    required this.hariPerTanggal,
    required this.rekapPerMapel,
  });

  factory AbsensiMapelRekap.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    return AbsensiMapelRekap(
      anak: AnakInfo.fromJson(data['anak'] as Map<String, dynamic>? ?? {}),
      anakList: (data['anak_list'] as List? ?? [])
          .map((e) => AnakInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      bulan: data['bulan'] as int? ?? DateTime.now().month,
      tahun: data['tahun'] as int? ?? DateTime.now().year,
      rekap: RekapMapel.fromJson(data['rekap'] as Map<String, dynamic>? ?? {}),
      hariPerTanggal: (data['hari_per_tanggal'] as List? ?? [])
          .map((e) => HariAbsensi.fromJson(e as Map<String, dynamic>))
          .toList(),
      rekapPerMapel: (data['rekap_per_mapel'] as List? ?? [])
          .map((e) => RekapPerMapel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GERBANG — shared scan item
// ─────────────────────────────────────────────────────────────────────────────
class GerbangScanItem {
  final int id;
  final String tipe; // masuk | pulang
  final String? waktuScan;
  final String? tanggalScan;
  final String? metode;
  final String? keterangan;

  const GerbangScanItem({
    required this.id,
    required this.tipe,
    this.waktuScan,
    this.tanggalScan,
    this.metode,
    this.keterangan,
  });

  factory GerbangScanItem.fromJson(Map<String, dynamic> j) => GerbangScanItem(
        id: j['id'] as int? ?? 0,
        tipe: j['tipe'] as String? ?? '',
        waktuScan: j['waktu_scan'] as String?,
        tanggalScan: j['tanggal_scan'] as String?,
        metode: j['metode'] as String?,
        keterangan: j['keterangan'] as String?,
      );

  /// Ambil jam HH:mm dari ISO string atau "HH:mm:ss"
  String get jamFormatted {
    if (waktuScan == null || waktuScan!.isEmpty) return '—';
    try {
      final dt = DateTime.parse(waktuScan!);
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return waktuScan!.length >= 5 ? waktuScan!.substring(0, 5) : waktuScan!;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GERBANG — HARI INI
// Response: { success, data: { anak, anak_list, scan_masuk, scan_pulang,
//             semua_scan, sudah_masuk, sudah_pulang } }
// ─────────────────────────────────────────────────────────────────────────────
class GerbangHariIni {
  final AnakInfo anak;
  final List<AnakInfo> anakList;
  final GerbangScanItem? scanMasuk;
  final GerbangScanItem? scanPulang;
  final List<GerbangScanItem> semuaScan;
  final bool sudahMasuk;
  final bool sudahPulang;

  const GerbangHariIni({
    required this.anak,
    required this.anakList,
    this.scanMasuk,
    this.scanPulang,
    required this.semuaScan,
    required this.sudahMasuk,
    required this.sudahPulang,
  });

  factory GerbangHariIni.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    return GerbangHariIni(
      anak: AnakInfo.fromJson(data['anak'] as Map<String, dynamic>? ?? {}),
      anakList: (data['anak_list'] as List? ?? [])
          .map((e) => AnakInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      scanMasuk: data['scan_masuk'] != null
          ? GerbangScanItem.fromJson(data['scan_masuk'] as Map<String, dynamic>)
          : null,
      scanPulang: data['scan_pulang'] != null
          ? GerbangScanItem.fromJson(
              data['scan_pulang'] as Map<String, dynamic>)
          : null,
      semuaScan: (data['semua_scan'] as List? ?? [])
          .map((e) => GerbangScanItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      sudahMasuk: data['sudah_masuk'] as bool? ?? false,
      sudahPulang: data['sudah_pulang'] as bool? ?? false,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GERBANG — RIWAYAT
// Response: { success, data: { anak, anak_list, riwayat, ringkasan, pagination } }
// ─────────────────────────────────────────────────────────────────────────────
class GerbangRiwayat {
  final AnakInfo anak;
  final List<AnakInfo> anakList;
  final List<GerbangScanItem> riwayat;
  final int totalHariMasuk;
  final int totalHariPulang;
  final int currentPage;
  final int lastPage;
  final int total;

  const GerbangRiwayat({
    required this.anak,
    required this.anakList,
    required this.riwayat,
    required this.totalHariMasuk,
    required this.totalHariPulang,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory GerbangRiwayat.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    final ringkasan = data['ringkasan'] as Map<String, dynamic>? ?? {};
    final pag = data['pagination'] as Map<String, dynamic>? ?? {};
    return GerbangRiwayat(
      anak: AnakInfo.fromJson(data['anak'] as Map<String, dynamic>? ?? {}),
      anakList: (data['anak_list'] as List? ?? [])
          .map((e) => AnakInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      riwayat: (data['riwayat'] as List? ?? [])
          .map((e) => GerbangScanItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalHariMasuk: ringkasan['total_hari_masuk'] as int? ?? 0,
      totalHariPulang: ringkasan['total_hari_pulang'] as int? ?? 0,
      currentPage: pag['current_page'] as int? ?? 1,
      lastPage: pag['last_page'] as int? ?? 1,
      total: pag['total'] as int? ?? 0,
    );
  }

  bool get hasMore => currentPage < lastPage;
}

// ─────────────────────────────────────────────────────────────────────────────
// GERBANG — REKAP BULANAN
// Response: { success, data: { anak, anak_list, bulan, tahun, rekap,
//             hari_per_tanggal, rekap_tahunan } }
// ─────────────────────────────────────────────────────────────────────────────
class HariGerbang {
  final String tanggal;
  final GerbangScanItem? masuk;
  final GerbangScanItem? pulang;

  const HariGerbang({
    required this.tanggal,
    this.masuk,
    this.pulang,
  });

  factory HariGerbang.fromJson(Map<String, dynamic> j) => HariGerbang(
        tanggal: j['tanggal'] as String? ?? '',
        masuk: j['masuk'] != null
            ? GerbangScanItem.fromJson(j['masuk'] as Map<String, dynamic>)
            : null,
        pulang: j['pulang'] != null
            ? GerbangScanItem.fromJson(j['pulang'] as Map<String, dynamic>)
            : null,
      );
}

class GerbangRekap {
  final AnakInfo anak;
  final List<AnakInfo> anakList;
  final int bulan;
  final int tahun;
  final int totalHariMasuk;
  final int totalHariPulang;
  final int totalScan;
  final List<HariGerbang> hariPerTanggal;

  const GerbangRekap({
    required this.anak,
    required this.anakList,
    required this.bulan,
    required this.tahun,
    required this.totalHariMasuk,
    required this.totalHariPulang,
    required this.totalScan,
    required this.hariPerTanggal,
  });

  factory GerbangRekap.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    final rekap = data['rekap'] as Map<String, dynamic>? ?? {};
    return GerbangRekap(
      anak: AnakInfo.fromJson(data['anak'] as Map<String, dynamic>? ?? {}),
      anakList: (data['anak_list'] as List? ?? [])
          .map((e) => AnakInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      bulan: data['bulan'] as int? ?? DateTime.now().month,
      tahun: data['tahun'] as int? ?? DateTime.now().year,
      totalHariMasuk: rekap['total_hari_masuk'] as int? ?? 0,
      totalHariPulang: rekap['total_hari_pulang'] as int? ?? 0,
      totalScan: rekap['total_scan'] as int? ?? 0,
      hariPerTanggal: (data['hari_per_tanggal'] as List? ?? [])
          .map((e) => HariGerbang.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
