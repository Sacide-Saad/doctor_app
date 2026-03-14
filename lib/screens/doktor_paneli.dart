import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoktorMerkezi extends StatelessWidget {
  const DoktorMerkezi({super.key});

  final Color _darkBlue = const Color(0xFF1A237E);
  final Color _accentBlue = const Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      // القائمة الجانبية (Drawer) للوصول السريع
      drawer: _buildDoctorDrawer(context),
      appBar: AppBar(
        title: const Text("Hekim Çalışma Alanı", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: _darkBlue,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: user == null 
          ? const Center(child: CircularProgressIndicator()) 
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // 1. هيدر الطبيب العلوي
                  _buildDoctorHeader(user.uid),

                  // 2. قسم الإحصائيات الأسبوعية 
                  _buildQuickStats(user.uid),

                  // 3. جدول المواعيد القادمة (النشط) 
                  _sectionLabel("Randevularım (Bugün & Gelecek)"),
                  _buildAppointmentsList(user.uid, isPast: false),

                  const SizedBox(height: 10),

                  // 4. أرشيف المواعيد السابقة 
                  _sectionLabel("Geçmiş Randevular"),
                  _buildAppointmentsList(user.uid, isPast: true),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  // الهيدر: الصورة، الاسم، التخصص، وزر التعديل 
  Widget _buildDoctorHeader(String uid) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        var data = snapshot.data?.data() as Map<String, dynamic>?;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: _darkBlue,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white24,
                    child: const Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Dr. ${data?['adSoyad'] ?? '...'}", 
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        Text(data?['brans'] ?? "Tıbbi Uzman", 
                          style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_note, color: Colors.white, size: 30),
                    onPressed: () {},
                  )
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  
  Widget _buildQuickStats(String uid) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _statCard("Haftalık Randevu", "24", Icons.trending_up, Colors.green),
          const SizedBox(width: 15),
          _statCard("Bekleyen", "5", Icons.hourglass_top, Colors.orange),
        ],
      ),
    );
  }

  Widget _statCard(String label, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // قائمة المواعيد (الجدول)
  Widget _buildAppointmentsList(String uid, {required bool isPast}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('randevular')
          .where('doktorId', isEqualTo: uid)
          .where('isCompleted', isEqualTo: isPast)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(padding: EdgeInsets.all(20), child: Text("Kayıt bulunamadı", style: TextStyle(color: Colors.grey)));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var r = snapshot.data!.docs[index];
            return _buildAppointmentRow(r, isPast);
          },
        );
      },
    );
  }

  Widget _buildAppointmentRow(QueryDocumentSnapshot r, bool isPast) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
         
          Column(
            children: [
              Text(r['saat'], style: TextStyle(fontWeight: FontWeight.bold, color: _accentBlue)),
              const Text("Saat", style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r['hastaAdi'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("${r['tarih']} • ${r['tur'] ?? 'Yüz Yüze'}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          // أزرار التحكم 
          if (!isPast) ...[
            _actionButton(Icons.check, Colors.green, () {
              r.reference.update({'isCompleted': true});
            }),
            _actionButton(Icons.comment_outlined, Colors.blue, () {
              // إضافة ملاحظات طبية
            }),
            _actionButton(Icons.close, Colors.red, () {
               r.reference.delete();
            }),
          ] else
            const Icon(Icons.done_all, color: Colors.grey, size: 20),
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 25, 25, 10),
      child: Align(alignment: Alignment.centerLeft, child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
    );
  }

  //  القائمة الجانبية (Drawer) 
  Widget _buildDoctorDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: _darkBlue),
            currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.medical_services, color: Color(0xFF1A237E))),
            accountName: const Text("Doktor Paneli", style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text("Yönetim ve Takip Sistemi"),
          ),
          ListTile(leading: const Icon(Icons.dashboard), title: const Text("Dashboard"), onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.calendar_month), title: const Text("Randevu Takvimi"), onTap: () {}),
          ListTile(leading: const Icon(Icons.notifications_active), title: const Text("Bildirimler"), onTap: () {}),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red), 
            title: const Text("Çıkış Yap", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)), 
            onTap: () {
              FirebaseAuth.instance.signOut();
              Navigator.pop(context);
            }
          ),
        ],
      ),
    );
  }
}