import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // سطر مهم جداً للتخزين
import 'firebase_options.dart';
import 'screens/hasta_paneli.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  await initializeDateFormatting('tr_TR', null);

  // تهيئة الفايربيز
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // تفعيل خاصية التخزين المحلي (Persistence)

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const DoktorUygulamasi());
}

class DoktorUygulamasi extends StatelessWidget {
  const DoktorUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Doktor Sitesi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white, 
      ),
      // تشغيل صفحة لوحة المريض كصفحة رئيسية
      home: const HastaPaneli(),
    );
  }
}  