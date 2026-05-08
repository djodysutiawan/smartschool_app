// lib/data/models/pengumuman_model.dart

class PengumumanItem {
  final int id;
  final String judul;
  final String isi;
  final String? targetRole;
  final String? dipublikasikanPada;
  final String? createdAt;

  const PengumumanItem({
    required this.id,
    required this.judul,
    required this.isi,
    this.targetRole,
    this.dipublikasikanPada,
    this.createdAt,
  });

  factory PengumumanItem.fromJson(Map<String, dynamic> j) => PengumumanItem(
        id: j['id'] as int,
        judul: j['judul'] as String? ?? '',
        isi: j['isi'] as String? ?? '',
        targetRole: j['target_role'] as String?,
        dipublikasikanPada: j['dipublikasikan_pada'] as String?,
        createdAt: j['created_at'] as String?,
      );
}

class PengumumanResponse {
  final List<PengumumanItem> pengumuman;
  final int currentPage;
  final int lastPage;
  final int total;

  const PengumumanResponse({
    required this.pengumuman,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory PengumumanResponse.fromJson(Map<String, dynamic> j) {
    // Fallback ke root jika 'data' null
    final data = (j['data'] as Map<String, dynamic>?) ?? j;

    // 'pengumuman' bisa paginated object atau list langsung
    final pengumumanRaw = data['pengumuman'];

    List rawList = [];
    int currentPage = 1;
    int lastPage = 1;
    int total = 0;

    if (pengumumanRaw is Map<String, dynamic>) {
      rawList = pengumumanRaw['data'] as List? ?? [];
      currentPage = pengumumanRaw['current_page'] as int? ?? 1;
      lastPage = pengumumanRaw['last_page'] as int? ?? 1;
      total = pengumumanRaw['total'] as int? ?? 0;
    } else if (pengumumanRaw is List) {
      rawList = pengumumanRaw;
      total = rawList.length;
    }

    return PengumumanResponse(
      pengumuman: rawList
          .map((e) => PengumumanItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
    );
  }
}
