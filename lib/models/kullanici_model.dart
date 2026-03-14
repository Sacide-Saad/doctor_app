class KullaniciModeli {
  final String adSoyad;
  final String kimlikNo; // TC No
  final String ePosta;
  final String dogumTarihi;
  final String kanGrubu;
  final String rol; // دائماً "hasta" للمرضى

  KullaniciModeli({
    required this.adSoyad,
    required this.kimlikNo,
    required this.ePosta,
    required this.dogumTarihi,
    required this.kanGrubu,
    this.rol = "hasta",
  });

  // تحويل البيانات لـ Map لحفظها في Firestore
  Map<String, dynamic> toMap() {
    return {
      'adSoyad': adSoyad,
      'kimlikNo': kimlikNo,
      'ePosta': ePosta,
      'dogumTarihi': dogumTarihi,
      'kanGrubu': kanGrubu,
      'rol': rol,
    };
  }

  // جلب البيانات من Firestore وتحويلها لكائن (Object)
  factory KullaniciModeli.fromMap(Map<String, dynamic> map) {
    return KullaniciModeli(
      adSoyad: map['adSoyad'] ?? '',
      kimlikNo: map['kimlikNo'] ?? '',
      ePosta: map['ePosta'] ?? '',
      dogumTarihi: map['dogumTarihi'] ?? '',
      kanGrubu: map['kanGrubu'] ?? '',
      rol: map['rol'] ?? 'hasta',
    );
  }
}