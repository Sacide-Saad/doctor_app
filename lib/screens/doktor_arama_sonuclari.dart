import 'package:flutter/material.dart';
import '../services/veritabani_servisi.dart';
import '../models/doktor_modeli.dart';
import 'randevu_al.dart';

class DoktorAramaSonuclari extends StatelessWidget {
  final String? arananSehir;
  final String? arananBrans;

  const DoktorAramaSonuclari({super.key, this.arananSehir, this.arananBrans});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      appBar: AppBar(
        title: const Text(
          "Arama Sonuçları", 
          style: TextStyle(color: Color.fromARGB(255, 78, 118, 159), fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1976D2)),
      ),
      body: StreamBuilder<List<DoktorModeli>>(
        stream: VeritabaniServisi().doktorlariFiltrele(arananSehir, arananBrans),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF1976D2)));
          }
          
          final doktorlar = snapshot.data ?? [];
          if (doktorlar.isEmpty) {
            return const Center(child: Text("Aranan kriterlere uygun doktor bulunamadı."));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: doktorlar.length,
            itemBuilder: (context, index) => _doktorKarti(context, doktorlar[index]),
          );
        },
      ),
    );
  }

  Widget _doktorKarti(BuildContext context, DoktorModeli doktor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200), 
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: const Color(0xFFE3F2FD),
                  backgroundImage: NetworkImage(doktor.profilResmi),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doktor.adSoyad, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF263238))),
                      Text(doktor.brans, style: const TextStyle(color: Color(0xFF1976D2), fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          Text(" ${doktor.puan}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(" (${doktor.degerlendirmeSayisi} Değerlendirme)", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: Divider(height: 1, thickness: 0.5),
            ),
            Row(
              children: [
                _bilgiButonu(context, "Hakkında", Icons.school_outlined, () => _hakkindaGoster(context, doktor)),
                const SizedBox(width: 10),
                _bilgiButonu(context, "Yorum Yap", Icons.rate_review_outlined, () => _yorumYapGoster(context, doktor)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => RandevuAl(secilenDoktor: doktor))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2), // الأزرق الرسمي
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text("Randevu Al", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bilgiButonu(BuildContext context, String baslik, IconData ikon, VoidCallback tikla) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: tikla,
        icon: Icon(ikon, size: 18, color: const Color(0xFF1976D2)),
        label: Text(baslik, style: const TextStyle(color: Color(0xFF1976D2), fontSize: 13)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF1976D2)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  void _hakkindaGoster(BuildContext context, DoktorModeli doktor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Text("Prof. Dr. ${doktor.adSoyad} - Özgeçmiş", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1976D2))),
            const SizedBox(height: 15),
            
            Text(
              "Lisans eğitimini Ankara Üniversitesi Tıp Fakültesi'nde birincilikle tamamlamıştır. "
              "Ardından Hacettepe Üniversitesi'nde ${doktor.brans} üzerine uzmanlık eğitimini almış ve 'Yılın Genç Araştırmacısı' ödülünü kazanmıştır. "
              "Doktora çalışmalarını İstanbul Teknik Üniversitesi (İTÜ) Biyomedikal Mühendisliği ile ortak yürüterek 'Yapay Zeka Destekli Tanı Sistemleri' üzerine uluslararası makaleler yayınlamıştır. "
              "TÜBİTAK destekli birçok projede yürütücü olarak görev almış olup، halen ${doktor.sehir} ilinde hasta kabul etmektedir.",
              style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _yorumYapGoster(BuildContext context, DoktorModeli doktor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Deneyiminizi Paylaşın", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 15),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Doktor hakkındaki görüşleriniz...",
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1976D2), minimumSize: const Size(double.infinity, 50)),
                child: const Text("Gönder", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}