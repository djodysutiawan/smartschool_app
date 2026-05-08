// lib/data/models/notifikasi_model.dart

class NotifikasiItem {
  final int id;
  final String judul;
  final String pesan;
  final String jenis;
  final bool sudahDibaca;
  final String? dibacaPada;
  final String createdAt;

  const NotifikasiItem({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.jenis,
    required this.sudahDibaca,
    this.dibacaPada,
    required this.createdAt,
  });

  factory NotifikasiItem.fromJson(Map<String, dynamic> j) => NotifikasiItem(
        id: j['id'] as int,
        judul: j['judul'] as String? ?? '',
        pesan: j['pesan'] as String? ?? '',
        jenis: j['jenis'] as String? ?? 'info',
        sudahDibaca: j['sudah_dibaca'] as bool? ?? false,
        dibacaPada: j['dibaca_pada'] as String?,
        createdAt: j['created_at'] as String? ?? '',
      );

  NotifikasiItem copyWith({bool? sudahDibaca}) => NotifikasiItem(
        id: id,
        judul: judul,
        pesan: pesan,
        jenis: jenis,
        sudahDibaca: sudahDibaca ?? this.sudahDibaca,
        dibacaPada: dibacaPada,
        createdAt: createdAt,
      );
}

class NotifikasiResponse {
  final List<NotifikasiItem> notifikasi;
  final int unread;
  final List<String> jenisList;
  final int currentPage;
  final int lastPage;

  const NotifikasiResponse({
    required this.notifikasi,
    required this.unread,
    required this.jenisList,
    required this.currentPage,
    required this.lastPage,
  });

  factory NotifikasiResponse.fromJson(Map<String, dynamic> j) {
    // ignore: avoid_print
    print('[NotifikasiModel] raw keys: ${j.keys.toList()}');

    // Coba ambil 'data', fallback ke root jika null
    final data = (j['data'] as Map<String, dynamic>?) ?? j;

    // ignore: avoid_print
    print('[NotifikasiModel] data keys: ${data.keys.toList()}');

    // 'notifikasi' bisa berupa paginated object atau list langsung
    final notifikasiRaw = data['notifikasi'];

    List rawList = [];
    int currentPage = 1;
    int lastPage = 1;

    if (notifikasiRaw is Map<String, dynamic>) {
      // Format paginated: { data: [...], current_page: x, last_page: x }
      rawList = notifikasiRaw['data'] as List? ?? [];
      currentPage = notifikasiRaw['current_page'] as int? ?? 1;
      lastPage = notifikasiRaw['last_page'] as int? ?? 1;
    } else if (notifikasiRaw is List) {
      // Format list langsung tanpa pagination
      rawList = notifikasiRaw;
    }

    return NotifikasiResponse(
      notifikasi: rawList
          .map((e) => NotifikasiItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      unread: data['unread'] as int? ?? 0,
      jenisList: List<String>.from(data['jenis_list'] as List? ?? []),
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }
}
