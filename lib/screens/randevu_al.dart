import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doktor_modeli.dart';

class RandevuAl extends StatefulWidget {
  final DoktorModeli secilenDoktor;
  const RandevuAl({super.key, required this.secilenDoktor});

  @override
  _RandevuAlState createState() => _RandevuAlState();
}

class _RandevuAlState extends State<RandevuAl> {
  List<String> canliTarihler = [];
  String? secilenTarih;
  final List<String> saatler = ["09:00", "09:30", "10:00", "10:30", "11:00", "11:30", "13:00", "13:30", "14:00", "14:30", "15:00", "15:30"];
  Map<String, bool> doluRandevular = {}; 

  final TextEditingController _adController = TextEditingController();
  final TextEditingController _dogumController = TextEditingController();
  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _telController = TextEditingController();

  final _bluePrimary = const Color(0xFF1976D2);

  @override
  void initState() {
    super.initState();
    _tarihleriOlustur();
    _doluRandevulariGetir(); 
  }

  void _tarihleriOlustur() {
    DateTime bugun = DateTime.now();
    for (int i = 0; i < 7; i++) {
      canliTarihler.add(DateFormat('dd MMM EEEE', 'tr_TR').format(bugun.add(Duration(days: i))));
    }
    secilenTarih = canliTarihler[0];
  }

  void _doluRandevulariGetir() {
    FirebaseFirestore.instance.collection('randevular')
        .where('doktorId', isEqualTo: widget.secilenDoktor.id)
        .snapshots().listen((snapshot) {
      Map<String, bool> tempDolu = {};
      for (var doc in snapshot.docs) {
        tempDolu["${doc['tarih']}-${doc['saat']}"] = true;
      }
      if (mounted) setState(() => doluRandevular = tempDolu);
    });
  }

  String? _getErrorText(String type) {
    if (type == "name" && _adController.text.isNotEmpty && (_adController.text.length < 3 || RegExp(r'[0-9]').hasMatch(_adController.text))) {
      return "En az 3 harf giriniz";
    }
    if (type == "mail" && _mailController.text.isNotEmpty && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_mailController.text)) {
      return "Gecerli e-posta giriniz";
    }
    if (type == "tel" && _telController.text.isNotEmpty && (!_telController.text.startsWith('05') || _telController.text.length != 11)) {
      return "05 ile baslayan 11 hane";
    }
    return null;
  }

  bool _isFormValid() {
    return _adController.text.length >= 3 && 
           RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_mailController.text) &&
           _telController.text.startsWith('05') && _telController.text.length == 11 &&
           _dogumController.text.length == 10;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Randevu Planla", style: TextStyle(color: _bluePrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white, elevation: 0, centerTitle: true,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: _bluePrimary, size: 18), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          _buildInfoCard(),
          _label("Tarih Secin"),
          _buildDates(),
          _label("Saat Secin"),
          _buildTimes(),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: _bluePrimary.withOpacity(0.1))),
      child: Row(children: [
        CircleAvatar(radius: 25, backgroundColor: _bluePrimary.withOpacity(0.05), child: Icon(Icons.person, color: _bluePrimary)),
        const SizedBox(width: 15),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.secilenDoktor.adSoyad, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _bluePrimary)),
          Text(widget.secilenDoktor.brans, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ])
      ]),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(left: 20, top: 10, bottom: 8), child: Align(alignment: Alignment.centerLeft, child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))));

  Widget _buildDates() => SizedBox(height: 85, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 15), itemCount: canliTarihler.length, itemBuilder: (context, index) {
    bool isSelected = secilenTarih == canliTarihler[index];
    return GestureDetector(onTap: () => setState(() => secilenTarih = canliTarihler[index]), child: Container(width: 80, margin: const EdgeInsets.symmetric(horizontal: 5), decoration: BoxDecoration(color: isSelected ? _bluePrimary : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(canliTarihler[index].split(' ')[0], style: TextStyle(color: isSelected ? Colors.white : _bluePrimary, fontSize: 16, fontWeight: FontWeight.bold)), Text(canliTarihler[index].split(' ')[2], style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontSize: 10))])));
  }));

  Widget _buildTimes() => Expanded(child: GridView.builder(padding: const EdgeInsets.all(20), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 2.5, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: saatler.length, itemBuilder: (context, index) {
    String saat = saatler[index]; String key = "$secilenTarih-$saat"; bool isFull = doluRandevular[key] ?? false;
    return GestureDetector(onTap: isFull ? null : () => _bilgiGirisPopUp(saat), child: Container(decoration: BoxDecoration(color: isFull ? Colors.grey[50] : Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: _bluePrimary.withOpacity(0.1))), child: Center(child: Text(saat, style: TextStyle(color: isFull ? Colors.grey[300] : _bluePrimary, fontWeight: FontWeight.bold)))));
  }));

  void _bilgiGirisPopUp(String saat) {
    showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setPopupState) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      
      insetPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 24),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text("Randevu Onayi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: _bluePrimary)),
            const SizedBox(height: 8),
            Text("${widget.secilenDoktor.adSoyad} | ${widget.secilenDoktor.brans}", style: TextStyle(color: _bluePrimary.withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.w600)),
            Text("$secilenTarih - $saat", style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const Divider(height: 35, thickness: 1),
            
            _field(_adController, "Ad Soyad", Icons.person_outline, _getErrorText("name"), FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')), (v) => setPopupState((){})),
            _field(_dogumController, "Dogum Tarihi", Icons.calendar_month_outlined, null, _DateFormatter(), (v) => setPopupState((){}), h: "GG/AA/YYYY"),
            _field(_mailController, "E-posta", Icons.mail_outline, _getErrorText("mail"), null, (v) => setPopupState((){})),
            _field(_telController, "Telefon", Icons.phone_iphone, _getErrorText("tel"), FilteringTextInputFormatter.digitsOnly, (v) => setPopupState((){}), h: "05XXXXXXXXX"),
            
            const SizedBox(height: 25),
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
              onPressed: _isFormValid() ? () => _randevuyuKaydet(saat) : null,
              style: ElevatedButton.styleFrom(backgroundColor: _bluePrimary, disabledBackgroundColor: Colors.grey[200], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
              child: Text("Onayla ve Kaydet", style: TextStyle(color: _isFormValid() ? Colors.white : Colors.grey[400], fontWeight: FontWeight.bold, fontSize: 16)),
            )),
          ]),
        ),
      ),
    )));
  }

  Widget _field(TextEditingController c, String l, IconData i, String? e, TextInputFormatter? f, Function(String) o, {String? h}) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(
      controller: c, 
      onChanged: o, 
      inputFormatters: f != null ? [f] : [], 
      cursorColor: Colors.black, // مؤشر الكتابة أسود
      style: const TextStyle(fontSize: 15), 
      decoration: InputDecoration(
        prefixIcon: Icon(i, color: _bluePrimary, size: 20), 
        labelText: l, 
        hintText: h, 
        errorText: e, 
        errorStyle: const TextStyle(fontSize: 11, color: Colors.red),
        filled: true, 
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _bluePrimary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
      ),
    ));
  }

  void _randevuyuKaydet(String saat) async {
    await FirebaseFirestore.instance.collection('randevular').add({
      'doktorId': widget.secilenDoktor.id, 'doktorAdi': widget.secilenDoktor.adSoyad,
      'hastaAdi': _adController.text, 'email': _mailController.text, 'telefon': _telController.text,
      'tarih': secilenTarih, 'saat': saat, 'olusturulmaTarihi': FieldValue.serverTimestamp(),
    });
    Navigator.pop(context); _success();
  }

  void _success() {
    showDialog(context: context, builder: (context) => AlertDialog(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), content: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.check_circle, color: Colors.green, size: 50), const SizedBox(height: 15), const Text("Randevu Basarili", style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 15), ElevatedButton(onPressed: () { Navigator.pop(context); Navigator.pop(this.context); }, child: const Text("Tamam"))])));
  }
}

class _DateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue newVal) {
    var t = newVal.text.replaceAll('/', ''); if (t.length > 8) t = t.substring(0, 8);
    var res = ''; for (int i = 0; i < t.length; i++) { res += t[i]; if ((i == 1 || i == 3) && i != t.length - 1) res += '/'; }
    return newVal.copyWith(text: res, selection: TextSelection.collapsed(offset: res.length));
  }
}