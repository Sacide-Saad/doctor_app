import 'package:cloud_firestore/cloud_firestore.dart';

class DoktorModeli {
  final String id;
  final String adSoyad;
  final String brans;
  final String sehir;
  final String profilResmi;
  final String hakkinda;
  final double puan;
  final int degerlendirmeSayisi;
  final String tamAdres;
  final List<String> uzmanlikHizmetleri;

  DoktorModeli({
    required this.id,
    required this.adSoyad,
    required this.brans,
    required this.sehir,
    required this.profilResmi,
    required this.hakkinda,
    this.puan = 5.0,
    this.degerlendirmeSayisi = 0,
    required this.tamAdres,
    required this.uzmanlikHizmetleri,
  });

  // هذا هو التعديل المطلوب ليتعرف عليه ملف السيرفس ويختفي الخط الأحمر
  factory DoktorModeli.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DoktorModeli(
      id: doc.id,
      adSoyad: data['adSoyad'] ?? '',
      brans: data['brans'] ?? '',
      sehir: data['sehir'] ?? '',
      profilResmi: data['profilResmi'] ?? '',
      hakkinda: data['hakkinda'] ?? '',
      puan: (data['puan'] ?? 5.0).toDouble(),
      degerlendirmeSayisi: data['degerlendirmeSayisi'] ?? 0,
      tamAdres: data['tamAdres'] ?? '',
      // تحويل القائمة بشكل صحيح من Firebase
      uzmanlikHizmetleri: List<String>.from(data['uzmanlikHizmetleri'] ?? []),
    );
  }
}