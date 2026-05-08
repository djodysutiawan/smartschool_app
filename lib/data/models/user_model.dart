// lib/data/models/user_model.dart

class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? avatar;
  final String? avatarUrl;
  final SiswaModel? siswa;
  final GuruModel? guru;
  final OrangTuaModel? orangTua;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatar,
    this.avatarUrl,
    this.siswa,
    this.guru,
    this.orangTua,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) {
    return UserModel(
      id: j['id'] as int,
      name: j['name'] as String,
      email: j['email'] as String,
      role: j['role'] as String? ?? 'siswa',
      avatar: j['avatar'] as String?,
      avatarUrl: j['avatar_url'] as String?,
      siswa: j['siswa'] != null
          ? SiswaModel.fromJson(j['siswa'] as Map<String, dynamic>)
          : null,
      guru: j['guru'] != null
          ? GuruModel.fromJson(j['guru'] as Map<String, dynamic>)
          : null,
      orangTua: j['orang_tua'] != null
          ? OrangTuaModel.fromJson(j['orang_tua'] as Map<String, dynamic>)
          : null,
    );
  }

  // Nama tampilan sesuai role
  String get displayName {
    return switch (role) {
      'guru' => guru?.namaLengkap ?? name,
      'guru_piket' => guru?.namaLengkap ?? name,
      'siswa' => siswa?.namaLengkap ?? name,
      'orang_tua' => orangTua?.namaLengkap ?? name,
      _ => name,
    };
  }

  // FIX: Foto profil — avatar_url sudah di-prioritas-kan di Laravel (user avatar > guru foto > siswa foto)
  // Flutter cukup baca avatarUrl untuk semua role, dengan fallback ke foto spesifik role
  String? get fotoUrl {
    // Prioritas 1: avatar_url dari server (sudah handle prioritas di Laravel)
    if (avatarUrl != null && avatarUrl!.isNotEmpty) return avatarUrl;

    // Prioritas 2: foto spesifik role (fallback jika avatar_url null)
    return switch (role) {
      'guru' => guru?.fotoUrl,
      'guru_piket' => guru?.fotoUrl,
      'siswa' => siswa?.fotoUrl,
      _ => null,
    };
  }

  // Sub-info (kelas, NIS, NIP, dll)
  String? get subInfo {
    return switch (role) {
      'siswa' => siswa?.kelas != null ? 'Kelas ${siswa!.kelas}' : null,
      'guru' => guru?.mapel,
      'guru_piket' => 'Guru Piket',
      'orang_tua' => orangTua?.pekerjaan,
      'admin' => 'Administrator',
      _ => null,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? avatar,
    String? avatarUrl,
    SiswaModel? siswa,
    GuruModel? guru,
    OrangTuaModel? orangTua,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      siswa: siswa ?? this.siswa,
      guru: guru ?? this.guru,
      orangTua: orangTua ?? this.orangTua,
    );
  }
}

// ── Siswa ──────────────────────────────────────────────────────────────────
class SiswaModel {
  final int id;
  final String namaLengkap;
  final String? nis;
  final String? fotoUrl;
  final String? kelas;
  final int? kelasId;
  final String? tempatLahir;
  final String? tanggalLahir;
  final String? alamat;
  final String? noTelp;
  final String? jenisKelamin;

  const SiswaModel({
    required this.id,
    required this.namaLengkap,
    this.nis,
    this.fotoUrl,
    this.kelas,
    this.kelasId,
    this.tempatLahir,
    this.tanggalLahir,
    this.alamat,
    this.noTelp,
    this.jenisKelamin,
  });

  factory SiswaModel.fromJson(Map<String, dynamic> j) {
    // FIX: Laravel kirim 'kelas' sebagai String langsung (nama_kelas sudah di-extract di formatUser)
    // Tapi untuk jaga-jaga, handle kedua format: String langsung ATAU nested object
    String? kelasNama;
    final kelasRaw = j['kelas'];
    if (kelasRaw is String) {
      kelasNama = kelasRaw;
    } else if (kelasRaw is Map<String, dynamic>) {
      kelasNama = kelasRaw['nama_kelas'] as String?;
    }

    return SiswaModel(
      id: j['id'] as int,
      namaLengkap: j['nama_lengkap'] as String,
      nis: j['nis'] as String?,
      // FIX: baca foto_url (sudah full URL dari Laravel), fallback ke konstruksi manual
      fotoUrl: j['foto_url'] as String?,
      kelas: kelasNama,
      kelasId: j['kelas_id'] as int?,
      tempatLahir: j['tempat_lahir'] as String?,
      tanggalLahir: j['tanggal_lahir'] as String?,
      alamat: j['alamat'] as String?,
      noTelp: j['no_telp'] as String?,
      jenisKelamin: j['jenis_kelamin'] as String?,
    );
  }
}

// ── Guru ───────────────────────────────────────────────────────────────────
class GuruModel {
  final int id;
  final String namaLengkap;
  final String? nip;
  final String? fotoUrl;
  final String? mapel;
  final String? noTelp;
  final String? alamat;
  final String? jenisKelamin;

  const GuruModel({
    required this.id,
    required this.namaLengkap,
    this.nip,
    this.fotoUrl,
    this.mapel,
    this.noTelp,
    this.alamat,
    this.jenisKelamin,
  });

  factory GuruModel.fromJson(Map<String, dynamic> j) {
    // FIX: Laravel tidak load relasi mata_pelajaran untuk guru di formatUser,
    // jadi mata_pelajaran tidak ada di response. Cukup ambil foto_url yang sudah ada.
    return GuruModel(
      id: j['id'] as int,
      namaLengkap: j['nama_lengkap'] as String,
      nip: j['nip'] as String?,
      // FIX: baca foto_url (sudah full URL dari Laravel asset())
      fotoUrl: j['foto_url'] as String?,
      // FIX: handle jika mata_pelajaran ada (nested) atau tidak ada
      mapel: j['mata_pelajaran'] != null
          ? (j['mata_pelajaran'] as Map<String, dynamic>)['nama_mata_pelajaran']
              as String?
          : null,
      noTelp: j['no_telp'] as String?,
      alamat: j['alamat'] as String?,
      jenisKelamin: j['jenis_kelamin'] as String?,
    );
  }
}

// ── Orang Tua ──────────────────────────────────────────────────────────────
class OrangTuaModel {
  final int id;
  final String namaLengkap;
  final String? noTelp;
  final String? alamat;
  final String? pekerjaan;
  final String? hubungan;

  const OrangTuaModel({
    required this.id,
    required this.namaLengkap,
    this.noTelp,
    this.alamat,
    this.pekerjaan,
    this.hubungan,
  });

  factory OrangTuaModel.fromJson(Map<String, dynamic> j) => OrangTuaModel(
        id: j['id'] as int,
        // FIX: orang_tua tidak punya nama_lengkap di formatUser Laravel,
        // fallback ke field 'nama' jika nama_lengkap tidak ada
        namaLengkap: (j['nama_lengkap'] ?? j['nama'] ?? '') as String,
        noTelp: j['no_telp'] as String?,
        alamat: j['alamat'] as String?,
        pekerjaan: j['pekerjaan'] as String?,
        hubungan: j['hubungan'] as String?,
      );
}
