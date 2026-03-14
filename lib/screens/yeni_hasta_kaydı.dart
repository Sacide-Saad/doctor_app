import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 

class HastaKayitEkrani extends StatefulWidget {
  const HastaKayitEkrani({super.key});

  @override
  _HastaKayitEkraniState createState() => _HastaKayitEkraniState();
}

class _HastaKayitEkraniState extends State<HastaKayitEkrani> {
  //  باليت الألوان الهادئ المعتمد للمشروع 
  final Color anaMor = const Color(0xFF3F51B5); 
  final Color pastelMor = const Color(0xFFE1BEE7); 
  final Color semaiRenk = const Color(0xFF26C6DA); 
  final Color yumusakMismis = const Color(0xFFFFCC80); 

  // المتحكمات (Kontrolcüler) 
  final _adSoyadKontrol = TextEditingController();   // الاسم والكنية
  final _tcNoKontrol = TextEditingController();      // رقم الهوية
  final _ePostaKontrol = TextEditingController();    // البريد
  final _sifreKontrol = TextEditingController();     // كلمة المرور
  final _dogumTarihiKontrol = TextEditingController(); // تاريخ الميلاد
  String _secilenKanGrubu = "A Rh+"; // زمرة الدم الافتراضية

  // دالة التسجيل (Gerçek Kayıt Fonksiyonu)
  void _yeniKaydiTamamla() async {
    try {
      // 1. إنشاء الحساب في نظام الحماية (Authentification)
      UserCredential kullaniciHesabi = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _ePostaKontrol.text.trim(),
        password: _sifreKontrol.text.trim(),
      );

      // 2. حفظ البيانات في Firestore 
      await FirebaseFirestore.instance.collection('kullanicilar').doc(kullaniciHesabi.user!.uid).set({
        'adSoyad': _adSoyadKontrol.text,
        'kimlikNo': _tcNoKontrol.text,
        'ePosta': _ePostaKontrol.text,
        'dogumTarihi': _dogumTarihiKontrol.text,
        'kanGrubu': _secilenKanGrubu,
        'rol': 'hasta',  
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: semaiRenk, content: const Text("Kayıt Başarılı!")),
      );
      Navigator.pop(context); 
    } catch (hata) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.redAccent, content: Text("Hata: $hata")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: anaMor),
        title: Text("Yeni Kayıt Formu", style: TextStyle(color: anaMor, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView( 
        physics: const BouncingScrollPhysics(), // سكرول ناعم Smooth
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            // هيدر بسيط للتسجيل
            Icon(Icons.app_registration_rounded, size: 80, color: pastelMor),
            const SizedBox(height: 20),
            
            _girdiAlani("Ad Soyad", _adSoyadKontrol, Icons.person_outline),
            const SizedBox(height: 15),
            _girdiAlani("TC Kimlik No", _tcNoKontrol, Icons.badge_outlined, max: 11),
            const SizedBox(height: 15),
            _girdiAlani("E-posta Adresi", _ePostaKontrol, Icons.email_outlined),
            const SizedBox(height: 15),
            _girdiAlani("Doğum Tarihi", _dogumTarihiKontrol, Icons.calendar_today_outlined),
            const SizedBox(height: 15),
            
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: pastelMor.withOpacity(0.5)),
              ),
              child: DropdownButtonFormField<String>(
                value: _secilenKanGrubu,
                decoration: const InputDecoration(border: InputBorder.none, labelText: "Kan Grubu"),
                items: ["A Rh+", "A Rh-", "B Rh+", "B Rh-", "AB Rh+", "AB Rh-", "0 Rh+", "0 Rh-"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _secilenKanGrubu = v!),
              ),
            ),
            const SizedBox(height: 15),
            _girdiAlani("Şifre", _sifreKontrol, Icons.lock_outline, gizli: true),
            const SizedBox(height: 35),
            
            
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: yumusakMismis,
                foregroundColor: Colors.black87,
                minimumSize: const Size(double.infinity, 58),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 2,
              ),
              onPressed: _yeniKaydiTamamla,
              child: const Text("KAYIT OL", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت حقل الإدخال المخصص (Input Widget)
  Widget _girdiAlani(String etiket, TextEditingController c, IconData ikon, {bool gizli = false, int? max}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: TextField(
        controller: c,
        obscureText: gizli,
        maxLength: max,
        decoration: InputDecoration(
          labelText: etiket,
          prefixIcon: Icon(ikon, color: anaMor),
          labelStyle: TextStyle(color: anaMor.withOpacity(0.6)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: pastelMor.withOpacity(0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: anaMor),
          ),
        ),
      ),
    );
  }
}