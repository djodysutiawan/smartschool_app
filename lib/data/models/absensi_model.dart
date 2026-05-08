// lib/data/models/absensi_model.dart

class AbsensiHariIni {
  final bool sudahAbsen;
  final AbsensiItem? absensiHariIni;

  const AbsensiHariIni({required this.sudahAbsen, this.absensiHariIni});

  factory AbsensiHariIni.fromJson(Map<String, dynamic> j) => AbsensiHariIni(
        sudahAbsen: j['sudah_absen'] as bool? ?? false,
        absensiHariIni: j['absensi_hari_ini'] != null
            ? AbsensiItem.fromJson(j['absensi_hari_ini'])
            : null,
      );
}

class AbsensiItem {
  final int id;
  final String tanggal;
  final String status;
  final String? metode;
  final String? jamMasuk;
  final String? catatan;
  final KelasItem? kelas;
  final MataPelajaranAbsensi? mataPelajaran;

  const AbsensiItem({
    required this.id,
    required this.tanggal,
    required this.status,
    this.metode,
    this.jamMasuk,
    this.catatan,
    this.kelas,
    this.mataPelajaran,
  });

  factory AbsensiItem.fromJson(Map<String, dynamic> j) => AbsensiItem(
        id: j['id'] as int,
        tanggal: j['tanggal'] as String? ?? '',
        status: j['status'] as String? ?? '',
        metode: j['metode'] as String?,
        jamMasuk: j['jam_masuk'] as String?,
        catatan: j['catatan'] as String?,
        kelas: j['kelas'] != null
            ? KelasItem.fromJson(j['kelas'] as Map<String, dynamic>)
            : null,
        mataPelajaran: j['jadwal_pelajaran']?['mata_pelajaran'] != null
            ? MataPelajaranAbsensi.fromJson(
                j['jadwal_pelajaran']['mata_pelajaran'] as Map<String, dynamic>)
            : null,
      );
}

class KelasItem {
  final int id;
  final String nama;

  const KelasItem({required this.id, required this.nama});

  factory KelasItem.fromJson(Map<String, dynamic> j) => KelasItem(
        id: j['id'] as int,
        nama: j['nama'] as String? ?? '',
      );
}

class MataPelajaranAbsensi {
  final int id;
  final String nama;

  const MataPelajaranAbsensi({required this.id, required this.nama});

  factory MataPelajaranAbsensi.fromJson(Map<String, dynamic> j) =>
      MataPelajaranAbsensi(
        id: j['id'] as int,
        nama: j['nama_mata_pelajaran'] as String? ?? j['nama'] as String? ?? '',
      );
}

class AbsensiRekap {
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;
  final int total;
  final double persenHadir;

  const AbsensiRekap({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
    required this.total,
    required this.persenHadir,
  });

  factory AbsensiRekap.fromJson(Map<String, dynamic> j) => AbsensiRekap(
        hadir: j['hadir'] as int? ?? 0,
        izin: j['izin'] as int? ?? 0,
        sakit: j['sakit'] as int? ?? 0,
        alfa: j['alfa'] as int? ?? 0,
        total: j['total'] as int? ?? 0,
        persenHadir: (j['persen_hadir'] as num?)?.toDouble() ?? 0.0,
      );
}

class AbsensiRiwayatResponse {
  final List<AbsensiItem> absensi;
  final AbsensiRekap rekap;
  final List<String> statusList;
  final List<int> tahunList;
  final int currentPage;
  final int lastPage;
  final int total;

  const AbsensiRiwayatResponse({
    required this.absensi,
    required this.rekap,
    required this.statusList,
    required this.tahunList,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory AbsensiRiwayatResponse.fromJson(Map<String, dynamic> j) {
    final data = j['data'] as Map<String, dynamic>;
    final paginate = data['absensi'] as Map<String, dynamic>;
    final rawList = paginate['data'] as List? ?? [];

    return AbsensiRiwayatResponse(
      absensi: rawList
          .map((e) => AbsensiItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      rekap: AbsensiRekap.fromJson(data['rekap'] as Map<String, dynamic>),
      statusList: List<String>.from(data['status_list'] as List? ?? []),
      tahunList: List<int>.from(data['tahun_list'] as List? ?? []),
      currentPage: paginate['current_page'] as int? ?? 1,
      lastPage: paginate['last_page'] as int? ?? 1,
      total: paginate['total'] as int? ?? 0,
    );
  }
}
