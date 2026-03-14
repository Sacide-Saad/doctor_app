import 'package:flutter/material.dart';
import '../models/doktor_modeli.dart';
import '../services/veritabani_servisi.dart';

class Sonuclarim extends StatelessWidget {
  final String? sehir;
  final String? brans;

  const Sonuclarim({super.key, this.sehir, this.brans});

  @override
  Widget build(BuildContext context) {
    final Color anaMor = const Color(0xFF3F51B5);
    final Color yumusakMismis = const Color(0xFFFFCC80);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(brans ?? "Sonuçlar", style: TextStyle(color: anaMor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: anaMor),
      ),
      body: StreamBuilder<List<DoktorModeli>>(
        stream: VeritabaniServisi().doktorlariFiltrele(sehir, brans),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
          final List<DoktorModeli> doktorlar = snapshot.data ?? [];
          
          // إضافة دكتور تجريبي إذا القاعدة فاضية
          if (doktorlar.isEmpty) {
            doktorlar.add(DoktorModeli(
              id: "demo", adSoyad: "Uzm. Dr. Erhan Ünüvar", brans: brans ?? "Genel Cerrahi",
              sehir: sehir ?? "Antalya", profilResmi: "https://via.placeholder.com/150",
              hakkinda: "Uzman doktor", tamAdres: "Merkez, $sehir",
              uzmanlikHizmetleri: [], puan: 5.0, degerlendirmeSayisi: 10
            ));
          }

          return ListView.builder(
            itemCount: doktorlar.length,
            physics: const BouncingScrollPhysics(), // سكرول ناعم
            padding: const EdgeInsets.all(15),
            itemBuilder: (context, index) {
              final d = doktorlar[index];
              return _doktorKart(d, anaMor, yumusakMismis);
            },
          );
        },
      ),
    );
  }

  Widget _doktorKart(DoktorModeli d, Color mor, Color mismis) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            children: [
              Stack(children: [
                CircleAvatar(radius: 35, backgroundImage: NetworkImage(d.profilResmi)),
                const Positioned(right: 0, bottom: 0, child: Icon(Icons.verified, color: Colors.blue, size: 20)),
              ]),
              const SizedBox(width: 15),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.adSoyad, style: TextStyle(color: mor, fontWeight: FontWeight.bold, fontSize: 17)),
                Text("${d.brans} • ${d.sehir}", style: const TextStyle(color: Colors.grey)),
                Row(children: [Icon(Icons.star, color: mismis, size: 16), Text(" ${d.puan}")])
              ]))
            ],
          ),
          const Divider(height: 25),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text("En Yakın Müsaitlik: 10:00", style: TextStyle(fontSize: 12)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: mor),
              onPressed: () {}, 
              child: const Text("Randevu Al", style: TextStyle(color: Colors.white))
            )
          ])
        ],
      ),
    );
  }
}