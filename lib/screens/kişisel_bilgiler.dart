import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class KisiselBilgilerSayfasi extends StatefulWidget {
  const KisiselBilgilerSayfasi({super.key});

  @override
  State<KisiselBilgilerSayfasi> createState() => _KisiselBilgilerSayfasiState();
}

class _KisiselBilgilerSayfasiState extends State<KisiselBilgilerSayfasi> {
  final Color _bluePrimary = const Color(0xFF1976D2);
  final _formKey = GlobalKey<FormState>();
  
  // Controllers لسحب النصوص
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // جلب بيانات المريض الحالية من الفايربيز ووضعها في الخانات
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          _nameController = TextEditingController(text: doc['adSoyad']);
          _emailController = TextEditingController(text: doc['email']);
          _phoneController = TextEditingController(text: doc['rol'] == 'Hasta' ? 'Hasta Hesabı' : 'Doktor Hesabı');
          _isLoading = false;
        });
      }
    }
  }

  // ميثود تحديث البيانات في Firestore
  Future<void> _updateData() async {
    if (_formKey.currentState!.validate()) {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
        'adSoyad': _nameController.text.trim(),
        'email': _emailController.text.trim(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bilgiler başarıyla güncellendi", style: TextStyle(fontWeight: FontWeight.bold))),
        );
        Navigator.pop(context); // العودة للبروفايل بعد الحفظ
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Kişisel Bilgiler", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // أيقونة بروفايل بسيطة في الأعلى
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: _bluePrimary.withOpacity(0.1),
                      child: Icon(Icons.person_outline, size: 40, color: _bluePrimary),
                    ),
                    const SizedBox(height: 30),

                    _buildTextField("Ad Soyad", Icons.person_outline, _nameController),
                    _buildTextField("E-posta", Icons.mail_outline, _emailController),
                    _buildTextField("Hesap Türü", Icons.info_outline, _phoneController, enabled: false),

                    const SizedBox(height: 40),

                   
                     SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _updateData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _bluePrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 0,
                        ),
                        child: const Text("Değişiklikleri Kaydet", 
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(String label, IconData icon, TextEditingController controller, {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        style: const TextStyle(fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          prefixIcon: Icon(icon, color: _bluePrimary),
          filled: true,
          fillColor: enabled ? const Color(0xFFF8FBFF) : Colors.grey[100],
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _bluePrimary, width: 2)),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade100)),
        ),
      ),
    );
  }
}