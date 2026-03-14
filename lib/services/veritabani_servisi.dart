import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doktor_modeli.dart';

class VeritabaniServisi {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // فلترة حسب 2 فقط: المدينة والتخصص
  Stream<List<DoktorModeli>> doktorlariFiltrele(String? sehir, String? brans) {
    // نبدأ بالكولكشن (تأكد أن الاسم Doktorlar بالظبط بالفايربيس)
    Query sorgu = _db.collection('Doktorlar');

    // 1. الفلترة حسب المدينة
    if (sehir != null && sehir.isNotEmpty) {
      sorgu = sorgu.where('sehir', isEqualTo: sehir);
    }

    // 2. الفلترة حسب التخصص
    if (brans != null && brans.isNotEmpty) {
      sorgu = sorgu.where('brans', isEqualTo: brans);
    }

    return sorgu.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return DoktorModeli.fromFirestore(doc);
      }).toList();
    });
  }
}