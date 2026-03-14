import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriDoktorlarSayfasi extends StatelessWidget {
  const FavoriDoktorlarSayfasi({super.key});

  final Color _bluePrimary = const Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Favori Doktorlarım", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white, elevation: 0, centerTitle: true,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: user == null 
          ? const Center(child: Text("Lütfen Giriş Yapın"))
          : StreamBuilder<QuerySnapshot>(
              // جلب الدكاترة المفضلين المخزنين تحت حساب المستخدم
              stream: FirebaseFirestore.instance.collection('users').doc(user.uid).collection('favorites').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Henüz favori doktorunuz yok.", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    return _buildFavoriCard(doc);
                  },
                );
              },
            ),
    );
  }

  Widget _buildFavoriCard(QueryDocumentSnapshot doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: _bluePrimary.withOpacity(0.1), child: Icon(Icons.person, color: _bluePrimary)),
        title: Text(doc['doktorAdi'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(doc['brans'], style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.favorite, color: Colors.red),
      ),
    );
  }
}