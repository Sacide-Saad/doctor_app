import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profil_sayfası.dart'; 
import 'doktor_merkezi.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isPatient = true; 
  bool isLogin = true;   
  final Color _bluePrimary = const Color(0xFF1976D2);

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  //  تعديل ميثود تسجيل الدخول للتمييز بين الرول 
  Future<void> _handleAuth() async {
    try {
      UserCredential userCredential;
      
      if (isLogin) {
        userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // تخزين الرول (Hasta أو Doktor)
        await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
          'adSoyad': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'rol': isPatient ? 'Hasta' : 'Doktor',
          'kayitTarihi': DateTime.now(),
        });
      }

      
      if (mounted) {
        // جلب بيانات المستخدم من Firestore للتأكد من الرول
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        String role = userDoc['rol'] ?? 'Hasta';

        if (role == 'Doktor') {
          // إذا كان دكتور، نرسله لصفحة الدكتور المركزية
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DoktorMerkezi()),
          );
        } else {
          // إذا كان مريض، نرسله لصفحة البروفايل العادية
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ProfilSayfasi()),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: ${e.toString()}"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (باقي كود الـ UI كما هو عندك في الملف السابق)
    return Scaffold(
      backgroundColor: Colors.white, 
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSimpleHeader(), 
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05), 
                      blurRadius: 15, 
                      offset: const Offset(0, 5)
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildToggleButtons(),
                      const SizedBox(height: 25),
                      _buildForm(),
                      const SizedBox(height: 30),
                      _buildSubmitButton(),
                      _buildSwitchAction(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // الويجيتس الفرعية (ToggleButtons, Form, TextField, SubmitButton) تبقى كما هي لديك
  Widget _buildSimpleHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: _bluePrimary,
            child: const Icon(Icons.medical_services, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 15),
          Text(
            "Saglik Platformu",
            style: TextStyle(color: _bluePrimary, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            "Giris yaparak devam edin",
            style: TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButtons() {
    return Row(
      children: [
        _toggleItem("Hasta", isPatient, () => setState(() => isPatient = true)),
        const SizedBox(width: 10),
        _toggleItem("Doktor", !isPatient, () => setState(() => isPatient = false)),
      ],
    );
  }

  Widget _toggleItem(String title, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active ? _bluePrimary : Colors.white, 
            borderRadius: BorderRadius.circular(10), 
            border: Border.all(color: _bluePrimary, width: 2)
          ),
          child: Center(
            child: Text(
              title, 
              style: TextStyle(
                color: active ? Colors.white : _bluePrimary, 
                fontWeight: FontWeight.bold, 
                fontSize: 16
              )
            )
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      key: ValueKey<bool>(isLogin),
      children: [
        if (!isLogin) 
          _customTextField("Ad Soyad", Icons.person_outline, _nameController, "name_key"),
        _customTextField("E-posta", Icons.mail_outline, _emailController, "email_key"),
        _customTextField("Sifre", Icons.lock_outline, _passwordController, "pass_key", obscure: true),
      ],
    );
  }

  Widget _customTextField(String hint, IconData icon, TextEditingController controller, String uniqueKey, {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        key: Key(uniqueKey),
        controller: controller,
        obscureText: obscure,
        cursorColor: Colors.black,
        style: const TextStyle(fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: _bluePrimary, size: 22),
          hintText: hint,
          hintStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFFF8FBFF),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _bluePrimary, width: 2)),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity, 
      height: 55, 
      child: ElevatedButton(
        onPressed: _handleAuth, 
        style: ElevatedButton.styleFrom(
          backgroundColor: _bluePrimary, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), 
          elevation: 2
        ), 
        child: Text(isLogin ? "Giris Yap" : "Kayit Ol", style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold))
      )
    );
  }

  Widget _buildSwitchAction() {
    return TextButton(
      onPressed: () {
        setState(() {
          isLogin = !isLogin;
          _emailController.clear();
          _passwordController.clear();
          _nameController.clear();
        });
      }, 
      child: Text(
        isLogin ? "Hesabiniz yok mu? Kayit Olun" : "Zaten hesabiniz var mi? Giris Yapin", 
        style: TextStyle(color: _bluePrimary, fontWeight: FontWeight.bold, fontSize: 14)
      )
    );
  }
}