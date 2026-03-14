import 'package:cloud_firestore/cloud_firestore.dart';

class RandevuModel {
  String? randevuId; // معرف الموعد الفريد
  String doktorId; // معرف الدكتور المرتبط بالموعد
  DateTime randevuZamani; // وقت وتاريخ الموعد
  String hastaAd; // اسم المريض
  String hastaTelefon; // رقم هاتف المريض

  RandevuModel({
    this.randevuId,
    required this.doktorId,
    required this.randevuZamani,
    required this.hastaAd,
    required this.hastaTelefon,
  });

  // تحويل البيانات من Map (Firebase) إلى كائن برمجى (Object)
  factory RandevuModel.fromMap(Map<String, dynamic> veri, String id) {
    return RandevuModel(
      randevuId: id,
      doktorId: veri['doktorId'] ?? '',
      randevuZamani: (veri['randevuTarihi'] as Timestamp).toDate(),
      hastaAd: veri['hastaAd'] ?? '',
      hastaTelefon: veri['hastaTelefon'] ?? '',
    );
  }

  // تحويل الكائن البرمجى إلى Map لإرساله إلى الفايربيز
  Map<String, dynamic> toMap() {
    return {
      'doktorId': doktorId,
      'randevuTarihi': Timestamp.fromDate(randevuZamani),
      'hastaAd': hastaAd,
      'hastaTelefon': hastaTelefon,
      'durum': 'aktif', // حالة الموعد افتراضياً فعال
    };
  }
}