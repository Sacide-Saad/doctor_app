import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

//  استيراد الصفحات الأخرى للربط
import 'kişisel_bilgiler.dart';
import 'favori_doktorlar.dart';
import 'bildirim_sayfası.dart';

class ProfilSayfasi extends StatelessWidget {
  const ProfilSayfasi({super.key});

  final Color _bluePrimary = const Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Profilim", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: user == null 
          ? const Center(child: Text("Lütfen Giriş Yapın", style: TextStyle(fontWeight: FontWeight.bold)))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildUserHeader(user),

                  _sectionTitle("Randevularım"),
                  _buildAppointmentList(user.uid, isPast: false),

                  _sectionTitle("Geçmiş Randevular"),
                  _buildAppointmentList(user.uid, isPast: true),

                  _sectionTitle("Hesap Yönetimi"),
                  
                  // كرت المعلومات الشخصية
                  _buildMenuCard(context, Icons.person_outline, "Kişisel Bilgiler", "Bilgilerinizi güncelleyin", () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const KisiselBilgilerSayfasi()));
                  }),

                  // كرت المفضلة
                  _buildMenuCard(context, Icons.favorite_border, "Favori Doktorlar", "Kaydettiğiniz uzmanlar", () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoriDoktorlarSayfasi()));
                  }),

                  // كرت الإشعارات
                  _buildMenuCard(context, Icons.notifications_none, "Bildirimler", "Hatırlatıcılar ve güncellemeler", () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const BildirimlerSayfasi()));
                  }),

                  // كرت إعدادات الحساب 
                  _buildMenuCard(context, Icons.settings_outlined, "Hesap Ayarları", "Şifre ve güvenlik ayarları", () {
                    // Navigator.push(context, MaterialPageRoute(builder: (context) => const SifreDegistirSayfasi()));
                  }),

                  const SizedBox(height: 20),
                  _buildFooter(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  //ويدجت الهيدر 
  Widget _buildUserHeader(User user) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        String name = "Yükleniyor...";
        if (snapshot.hasData && snapshot.data!.exists) {
          name = snapshot.data!['adSoyad'] ?? "İsim Yok";
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: _bluePrimary.withOpacity(0.1),
                child: Icon(Icons.person, size: 60, color: _bluePrimary),
              ),
              const SizedBox(height: 15),
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
              Text(user.email ?? "", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        );
      },
    );
  }

  //  ويدجت المنيو المعدل مع خاصية الضغط 
  Widget _buildMenuCard(BuildContext context, IconData icon, String title, String sub, VoidCallback action) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
      ),
      child: ListTile(
        leading: Icon(icon, color: _bluePrimary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(sub, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: action, // تنفيذ الحركة عند الضغط
      ),
    );
  }

  Widget _buildAppointmentList(String uid, {required bool isPast}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('randevular')
          .where('userId', isEqualTo: uid)
          .where('isCompleted', isEqualTo: isPast)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Align(alignment: Alignment.centerLeft, child: Text("Kayıt bulunamadı", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var r = snapshot.data!.docs[index];
            return _buildRandevuCard(r, isPast);
          },
        );
      },
    );
  }

  Widget _buildRandevuCard(QueryDocumentSnapshot r, bool isPast) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(isPast ? Icons.history : Icons.calendar_today, color: isPast ? Colors.grey : _bluePrimary),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r['doktorAdi'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("${r['tarih']} - ${r['saat']}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 25, 25, 10),
      child: Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey))),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return TextButton(
      onPressed: () async {
        await FirebaseAuth.instance.signOut();
        Navigator.pop(context);
      },
      child: const Text("Çıkış Yap", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
    );
  }
}