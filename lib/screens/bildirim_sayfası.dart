import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BildirimlerSayfasi extends StatelessWidget {
  const BildirimlerSayfasi({super.key});

  final Color _bluePrimary = const Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Bildirimler", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: user == null 
          ? const Center(child: Text("Lütfen Giriş Yapın"))
          : StreamBuilder<QuerySnapshot>(
              // جلب الإشعارات الخاصة بالمستخدم مرتبة من الأحدث للأقدم
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('notifications')
                  .orderBy('tarih', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var bildirim = snapshot.data!.docs[index];
                    return _buildBildirimCard(bildirim);
                  },
                );
              },
            ),
    );
  }

  // كرت الإشعار
  Widget _buildBildirimCard(QueryDocumentSnapshot doc) {
    bool isRead = doc['isRead'] ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : const Color(0xFFE3F2FD), // لون مختلف للإشعارات غير المقروءة
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: isRead ? Colors.grey[200] : _bluePrimary,
          child: Icon(
            doc['tip'] == 'randevu' ? Icons.calendar_today : Icons.notifications_active, 
            color: isRead ? Colors.grey : Colors.white, 
            size: 20
          ),
        ),
        title: Text(
          doc['baslik'], 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isRead ? Colors.black87 : _bluePrimary)
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(doc['mesaj'], style: const TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 8),
            Text(doc['zaman'], style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
        onTap: () {
          // تحديث حالة الإشعار كـ "مقروء" في الفايربيز
          doc.reference.update({'isRead': true});
        },
      ),
    );
  }

  // واجهة في حال لا توجد إشعارات
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("Henüz bir bildiriminiz yok", 
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}