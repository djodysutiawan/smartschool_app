// lib/data/models/jadwal_model.dart

class JadwalItem {
  final int id;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final MataPelajaranItem? mataPelajaran;
  final GuruItem? guru;
  final RuangItem? ruang;

  const JadwalItem({
    required this.id,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    this.mataPelajaran,
    this.guru,
    this.ruang,
  });

  factory JadwalItem.fromJson(Map<String, dynamic> j) => JadwalItem(
        id: j['id'] as int,
        hari: j['hari'] as String? ?? '',
        jamMulai: j['jam_mulai'] as String? ?? '',
        jamSelesai: j['jam_selesai'] as String? ?? '',
        mataPelajaran: j['mata_pelajaran'] != null
            ? MataPelajaranItem.fromJson(j['mata_pelajaran'])
            : null,
        guru: j['guru'] != null ? GuruItem.fromJson(j['guru']) : null,
        ruang: j['ruang'] != null ? RuangItem.fromJson(j['ruang']) : null,
      );

  String get jamMulaiShort =>
      jamMulai.length >= 5 ? jamMulai.substring(0, 5) : jamMulai;
  String get jamSelesaiShort =>
      jamSelesai.length >= 5 ? jamSelesai.substring(0, 5) : jamSelesai;

  /// Apakah jadwal ini sedang berlangsung
  bool isOngoing(String jamSekarang) {
    return jamSekarang.compareTo(jamMulai) >= 0 &&
        jamSekarang.compareTo(jamSelesai) <= 0;
  }

  /// Apakah jadwal ini sudah selesai
  bool isFinished(String jamSekarang) {
    return jamSekarang.compareTo(jamSelesai) > 0;
  }
}

class MataPelajaranItem {
  final int id;
  final String nama;
  final String? kode;

  const MataPelajaranItem({required this.id, required this.nama, this.kode});

  factory MataPelajaranItem.fromJson(Map<String, dynamic> j) =>
      MataPelajaranItem(
        id: j['id'] as int,
        nama: j['nama_mata_pelajaran'] as String? ?? j['nama'] as String? ?? '',
        kode: j['kode'] as String?,
      );
}

class GuruItem {
  final int id;
  final String nama;
  final String? nip;
  final String? fotoUrl;

  const GuruItem(
      {required this.id, required this.nama, this.nip, this.fotoUrl});

  factory GuruItem.fromJson(Map<String, dynamic> j) => GuruItem(
        id: j['id'] as int,
        nama: j['nama_lengkap'] as String? ?? j['nama'] as String? ?? '',
        nip: j['nip'] as String?,
        fotoUrl: j['foto_url'] as String?,
      );
}

class RuangItem {
  final int id;
  final String nama;
  final String? gedung;
  final String? lantai;

  const RuangItem(
      {required this.id, required this.nama, this.gedung, this.lantai});

  factory RuangItem.fromJson(Map<String, dynamic> j) => RuangItem(
        id: j['id'] as int,
        nama: j['nama_ruang'] as String? ?? j['nama'] as String? ?? '',
        gedung: j['gedung'] as String?,
        lantai: j['lantai']?.toString(),
      );
}

class JadwalResponse {
  final Map<String, List<JadwalItem>> jadwalPerHari;
  final List<String> hariList;
  final String hariIni;
  final List<JadwalItem> jadwalHariIni;
  final String jamSekarang;

  const JadwalResponse({
    required this.jadwalPerHari,
    required this.hariList,
    required this.hariIni,
    required this.jadwalHariIni,
    required this.jamSekarang,
  });

  factory JadwalResponse.fromJson(Map<String, dynamic> j) {
    final data = j['data'] as Map<String, dynamic>;

    // Parse jadwal_per_hari
    final rawPerHari = data['jadwal_per_hari'] as Map<String, dynamic>? ?? {};
    final jadwalPerHari = <String, List<JadwalItem>>{};
    rawPerHari.forEach((hari, list) {
      if (list is List) {
        jadwalPerHari[hari] = list
            .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    });

    // Parse jadwal_hari_ini (bisa List atau Collection dari Laravel)
    final rawHariIni = data['jadwal_hari_ini'];
    List<JadwalItem> jadwalHariIni = [];
    if (rawHariIni is List) {
      jadwalHariIni = rawHariIni
          .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (rawHariIni is Map) {
      // Laravel Collection kadang return Map dengan index sebagai key
      jadwalHariIni = rawHariIni.values
          .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return JadwalResponse(
      jadwalPerHari: jadwalPerHari,
      hariList: List<String>.from(data['hari_list'] as List? ?? []),
      hariIni: data['hari_ini'] as String? ?? '',
      jadwalHariIni: jadwalHariIni,
      jamSekarang: data['jam_sekarang'] as String? ?? '',
    );
  }
}
