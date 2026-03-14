import 'package:flutter/material.dart';
import '../models/doktor_modeli.dart';

class DoktorProfilEkrani extends StatefulWidget {
  final DoktorModeli doktor;
  const DoktorProfilEkrani({super.key, required this.doktor});

  @override
  _DoktorProfilEkraniState createState() => _DoktorProfilEkraniState();
}

class _DoktorProfilEkraniState extends State<DoktorProfilEkrani> {
  int secilenSekme = 0; 
  final TextEditingController _yorumKontrol = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(widget.doktor.adSoyad), backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.blue)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
           
            Row(
              children: [
                _sekmeButonu("Hakkında", 0),
                const SizedBox(width: 10),
                _sekmeButonu("Yorumlar", 1),
              ],
            ),
            const SizedBox(height: 25),
            
           
            secilenSekme == 0 ? _hakkindaBolumu() : _yorumlarBolumu(),
          ],
        ),
      ),
    );
  }

  Widget _sekmeButonu(String baslik, int index) {
    bool isSelected = secilenSekme == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => secilenSekme = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue : Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text(baslik, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold))),
        ),
      ),
    );
  }

  Widget _hakkindaBolumu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Özgeçmiş", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text(
          "${widget.doktor.adSoyad} lisans öncesi öğrenimlerinin ardından، Hacettepe Üniversitesi Sağlık Bilimleri Fakültesi'nde eğitimini başarıyla tamamlamıştır. Alanında uzmanlaşmış ve birçok başarılı operasyona imza atmıştır.",
          style: TextStyle(color: Colors.grey[700], height: 1.5),
        ),
        const SizedBox(height: 20),
        const Text("İlgi Alanları", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        // عرض التخصصات كـ Chips
        Wrap(
          spacing: 8,
          children: widget.doktor.uzmanlikHizmetleri.map((e) => Chip(label: Text(e), backgroundColor: Colors.blue[50])).toList(),
        ),
      ],
    );
  }

  Widget _yorumlarBolumu() {
    return Column(
      children: [
        // قسم إضافة تعليق
        TextField(
          controller: _yorumKontrol,
          decoration: InputDecoration(
            hintText: "Görüş ara veya ekle...",
            suffixIcon: IconButton(icon: const Icon(Icons.send, color: Colors.blue), onPressed: _yorumGonder),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        const SizedBox(height: 20),
        // قائمة التعليقات السابقة
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3, // مثال تجريبي
          itemBuilder: (c, i) => ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: const Text("Kullanıcı"),
            subtitle: const Text("Harika bir doktor، çok ilgili. (04.03.2026)"),
          ),
        ),
      ],
    );
  }

  void _yorumGonder() {
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Görüşünüz iletildi!")));
    _yorumKontrol.clear();
  }
}