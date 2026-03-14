import 'package:flutter/material.dart';
import 'login_ekrani.dart'; 
import 'hakkımızda.dart';   
import 'doktor_arama_sonuclari.dart'; 
import 'profil_sayfası.dart';

class HastaPaneli extends StatefulWidget {
  const HastaPaneli({super.key});

  @override
  _HastaPaneliState createState() => _HastaPaneliState();
}

class _HastaPaneliState extends State<HastaPaneli> {
  String? secilenSehir;
  String? secilenBrans;

  final List<String> sehirListesi = ["İstanbul", "Ankara", "Antalya", "Konya", "Bursa"];
  final List<String> bransListesi = ["Genel Cerrahi", "Psikiyatri", "Kardiyoloji", "Göz Hastalıkları"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 30),
              color: const Color(0xFF1976D2),
              child: const Column(
                children: [
                  Icon(Icons.medical_services, size: 55, color: Colors.white), 
                  SizedBox(height: 12),
                  Text("Sağlik Platformu", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                  Text("doktorsitesi.com", style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.login, color: Color(0xFF1976D2)),
              title: const Text("Giriş Yap", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline, color: Color(0xFF1976D2)),
              title: const Text("Profilim", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilSayfasi()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF1976D2)),
              title: const Text("Hakkımızda", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const HakkimizdaScreen()));
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text("Sağlik Platformu", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1A237E)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 25),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Tek Tıkla Keşfedin", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text("Hızlı ve güvenilir randevu sistemi.", style: TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    _buildDropdown("Brans Seçin", bransListesi, secilenBrans, (v) => setState(() => secilenBrans = v)),
                    const Divider(color: Colors.grey),
                    _buildDropdown("Şehir Seçin", sehirListesi, secilenSehir, (v) => setState(() => secilenSehir = v)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // الربط الصحيح مع ملف النتائج وإرسال القيم المختارة
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DoktorAramaSonuclari(
                                arananBrans: secilenBrans,
                                arananSehir: secilenSehir, 
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFCC80), 
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text("Sonuçlari Göster", style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _bolumBasligi("Sağlik Kategorileri"),
            _kategorilerListesi(),
            const SizedBox(height: 30),
            _bolumBasligi("Sikça Sorulan Sorular"),
            _faqListesi(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String hint, List<String> items, String? val, Function(String?) onChange) {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.white, 
      decoration: InputDecoration(
        border: InputBorder.none, 
        hintText: hint, 
        filled: true, 
        fillColor: Colors.white
      ),
      value: val, 
      onChanged: onChange,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
    );
  }

  Widget _bolumBasligi(String text) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Align(alignment: Alignment.centerLeft, child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)))));
  }

  Widget _kategorilerListesi() {
    return SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(left: 20, top: 10), child: Row(children: ["Doktor Makaleleri", "Uzmanlik Türleri", "Hizmet Türleri"].map((e) => Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(25)), child: Text(e, style: const TextStyle(color: Color(0xFF1976D2), fontWeight: FontWeight.bold)))).toList()));
  }

  Widget _faqListesi() {
    return Padding(
      padding: const EdgeInsets.all(20), 
      child: Column(
        children: [
          _faqItem("Hizmetleriniz güvenli mi?", "Tüm verileriniz uçtan uca şifrelenir ve doktorlarımız uzmanlık belgelerine sahiptir."),
          _faqItem("Ücretli mi?", "Platform kullanımı tamamen ücretsizdir."),
          _faqItem("Nasıl randevu alabilirim?", "Hızlıca doktor seçip saati onaylayın.")
        ]
      )
    );
  }

  Widget _faqItem(String q, String a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12), 
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF), 
        borderRadius: BorderRadius.circular(12), 
        border: Border.all(color: Colors.grey.shade200)
      ), 
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent), 
        child: ExpansionTile(
          shape: const Border(), 
          title: Text(q, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF263238))), 
          children: [Padding(padding: const EdgeInsets.all(16), child: Text(a))]
        ),
      )
    );
  }
}