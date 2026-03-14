import 'package:flutter/material.dart';

class HakkimizdaScreen extends StatelessWidget {
  const HakkimizdaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Hakkımızda", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFF1976D2), 
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          
          Container(
            height: 12, 
            decoration: const BoxDecoration(
              color: Color(0xFF1976D2),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(50), 
                bottomRight: Radius.circular(50),
              ),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 35),
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7FF), 
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF1976D2).withOpacity(0.15), width: 1),
                    ),
                    child: Icon(
                      Icons.handshake_outlined, 
                      size: 70,
                      color: const Color(0xFF1976D2).withOpacity(0.7), 
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  
                  const Text(
                    "Sağlık Platformu",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A237E), 
                      letterSpacing: 0.5,
                    ),
                  ),
                  
                 
                  const SizedBox(height: 12),
                  Container(
                    width: 35,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFCC80),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                 
                  const Text(
                    "Bu platform, hastalarla doktorları en hızlı ve güvenilir şekilde bir araya getirmek amacıyla geliştirilmiştir.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600, 
                      color: Color(0xFF455A64), 
                      height: 1.6, 
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  
                  const Text(
                    "Randevu yönetimi, tıbbi geçmiş takibi özellikleriyle sağlığınız bizim için önceliktir.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF607D8B), 
                      height: 1.6,
                    ),
                  ),
                  
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}