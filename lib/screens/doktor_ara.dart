import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoktorAraSayfasi extends StatefulWidget {
  const DoktorAraSayfasi({super.key});

  @override
  State<DoktorAraSayfasi> createState() => _DoktorAraSayfasiState();
}

class _DoktorAraSayfasiState extends State<DoktorAraSayfasi> {
  final Color _bluePrimary = const Color(0xFF1976D2);
  String _searchText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Doktor Bul", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              onChanged: (val) => setState(() => _searchText = val.toLowerCase()),
              style: const TextStyle(fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: "Doktor veya branş ara...",
                prefixIcon: Icon(Icons.search, color: _bluePrimary),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ),
          
          // قائمة الدكاترة من Firestore
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Doktor bulunamadı", style: TextStyle(fontWeight: FontWeight.bold)));
                }

                // فلترة النتائج حسب البحث
                var filteredDocs = snapshot.data!.docs.where((doc) {
                  return doc['ad'].toString().toLowerCase().contains(_searchText) || 
                         doc['brans'].toString().toLowerCase().contains(_searchText);
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    var doc = filteredDocs[index];
                    return _buildDoktorCard(doc);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoktorCard(DocumentSnapshot doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: ListTile(
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: _bluePrimary.withOpacity(0.1),
          child: Icon(Icons.person, color: _bluePrimary, size: 30),
        ),
        title: Text(doc['ad'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        subtitle: Text(doc['brans'], style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        trailing: IconButton(
          icon: const Icon(Icons.favorite_border, color: Colors.redAccent),
          onPressed: () => _addToFavorites(doc),
        ),
      ),
    );
  }

  Future<void> _addToFavorites(DocumentSnapshot doc) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('favorites').doc(doc.id).set({
        'doktorAdi': doc['ad'],
        'brans': doc['brans'],
        'eklemeTarihi': DateTime.now(),
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Favorilere eklendi!")));
    }
  }
}