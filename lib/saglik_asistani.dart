import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'db_helper.dart'; 
import 'package:flutter/services.dart'; // Bu satırı ekle// Kendi dosyamızdan çekiyoruz

class SaglikAsistaniEkrani extends StatefulWidget {
  const SaglikAsistaniEkrani({Key? key}) : super(key: key);

  @override
  SaglikAsistaniEkraniState createState() => SaglikAsistaniEkraniState();
}

class SaglikAsistaniEkraniState extends State<SaglikAsistaniEkrani> {
  String barcodeResult = 'Barkod okutulması bekleniyor...';
  MobileScannerController cameraController = MobileScannerController();
  List<dynamic> nobetciEczaneler = [];
  bool yukleniyor = true;
  List<Map<String, dynamic>> kurulanAlarmlar = [];
  bool _isProcessingBarcode = false; // Sürekli okumayı engellemek için
  
  // Harici barkod okuyucudan gelen karakterleri biriktireceğimiz hafıza kutusu
  String _hardwareBarcodeBuffer = '';

  final FlutterTts flutterTts = FlutterTts();
  final DbHelper dbHelper = DbHelper();
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  final Map<String, String> ilacHafizasi = {
    "8699508010015": "Parol: Günde 3 kez tok karnına içilmeli.",
    "8699514010016": "Apranax: Ağrı kesici, 12 saat arayla.",
    "08699536510019": "Majezik: Günde 3 efa tok karnına için."
  };

  final List<Map<String, String>> acilRehber = [
    {"ad": "112 ACİL SERVİS", "no": "112"},
    {"ad": "Kırıkkale Yüksek İhtisas", "no": "03182338400"},
    {"ad": "114 ZEHİR DANIŞMA", "no": "114"},
  ];

  @override
  void initState() {
    super.initState();
    _initSystem();
  }

  Future<void> _initSystem() async {
    await _sesAyarlariniYap();
    await _bildirimAyarlariniYap();
    await _verileriYukle();
    kirikkaleEczaneleriniGetir();
  }

  Future<void> _verileriYukle() async {
    var veriler = await dbHelper.alarmlariGetir();
    setState(() => kurulanAlarmlar = veriler);
  }

  Future<void> _bildirimAyarlariniYap() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
    tz.initializeTimeZones();
  }

  Future<void> _sesAyarlariniYap() async {
    await flutterTts.setLanguage("tr-TR");
    await flutterTts.setPitch(1.0);
    await flutterTts.setSpeechRate(0.5);
  }

  Future<void> asistanKonus(String metin) async {
    await flutterTts.speak(metin);
  }

  Future<void> ilacBildirimiZamanla(String ilacAdi, TimeOfDay saat) async {
    final simdi = DateTime.now();
    var zamanlanmisZaman = DateTime(simdi.year, simdi.month, simdi.day, saat.hour, saat.minute);
    if (zamanlanmisZaman.isBefore(simdi)) zamanlanmisZaman = zamanlanmisZaman.add(const Duration(days: 1));

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'İlaç Vakti!',
      '$ilacAdi içme vaktiniz geldi.',
      tz.TZDateTime.from(zamanlanmisZaman, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'ilac_kanali', 'İlaç Hatırlatıcıları',
          importance: Importance.max, 
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Hem donanımdan hem kameradan gelen veriyi işleyen ortak havuz fonksiyonu
  void _barkoduMerkezdeIsle(String code) {
    if (_isProcessingBarcode) return;

    if (ilacHafizasi.containsKey(code)) {
      setState(() {
        _isProcessingBarcode = true;
        barcodeResult = ilacHafizasi[code]!;
      });
      asistanKonus(barcodeResult);
      
      // 5 saniye boyunca arka arkaya gelen mükerrer okumaları engeller
      Future.delayed(const Duration(seconds: 5), () {
        setState(() => _isProcessingBarcode = false);
      });
    } else {
      setState(() {
        barcodeResult = "Tanımsız Barkod: $code";
      });
      asistanKonus("Bu ilaç sistemde kayıtlı değil.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      // Sayfa açıldığında donanım sinyallerini yakalamak için odağı üzerine çeker
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (KeyEvent event) {
        if (event is KeyDownEvent) {
          final String character = event.character ?? '';
          
          // Donanımsal okuyucu barkodu bitirince otomatik olarak Enter (Submit) basar
          if (event.logicalKey.keyLabel == 'Enter' || event.logicalKey.keyLabel == 'Go') {
            if (_hardwareBarcodeBuffer.isNotEmpty) {
              _barkoduMerkezdeIsle(_hardwareBarcodeBuffer.trim());
              _hardwareBarcodeBuffer = ''; // Yeni okuma için tamponu sıfırla
            }
          } else if (character.isNotEmpty) {
            _hardwareBarcodeBuffer += character; // Karakterleri yan yana ekle
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text('Sağlık Asistanı'),
          backgroundColor: Colors.red.shade900,
          actions: [IconButton(icon: const Icon(Icons.emergency), onPressed: acilYardimGoster)],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Kamera Bölümü
              Container(
                height: 250,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
                clipBehavior: Clip.antiAlias,
                child: MobileScanner(
                  controller: cameraController,
                  onDetect: (capture) {
                    final String code = capture.barcodes.first.rawValue ?? "";
                    _barkoduMerkezdeIsle(code);
                  },
                ),
              ),

              // Bilgi Kartı
              _buildInfoCard(),

              _sectionHeader("İlaç Takvimim", Icons.calendar_today),
              _buildAlarmList(),

              _sectionHeader("Kırıkkale Nöbetçi Eczaneler", Icons.local_pharmacy),
              _buildPharmacyList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(barcodeResult, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              if (barcodeResult.contains(':')) 
                ElevatedButton(
                  onPressed: () => alarmKur(barcodeResult),
                  child: const Text("Alarm Kur"),
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlarmList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kurulanAlarmlar.length,
      itemBuilder: (context, index) => ListTile(
        title: Text(kurulanAlarmlar[index]['ilac']),
        subtitle: Text(kurulanAlarmlar[index]['saat']),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            await dbHelper.alarmSil(kurulanAlarmlar[index]['id']);
            _verileriYukle();
          },
        ),
      ),
    );
  }

  Widget _buildPharmacyList() {
    if (yukleniyor) return const CircularProgressIndicator();
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: nobetciEczaneler.length,
      itemBuilder: (context, index) {
        final e = nobetciEczaneler[index];
        return ListTile(
          title: Text(e['name']),
          subtitle: Text(e['address']),
          trailing: const Icon(Icons.phone, color: Colors.green),
          onTap: () => launchUrl(Uri.parse("tel:${e['phone']}")),
        );
      },
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return ListTile(leading: Icon(icon), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)));
  }

  void acilYardimGoster() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: acilRehber.map((e) => ListTile(
            title: Text(e['ad']!),
            subtitle: Text(e['no']!),
            onTap: () => launchUrl(Uri.parse("tel:${e['no']}")),
          )).toList(),
        ),
      ),
    );
  }

  Future<void> alarmKur(String ilacBilgisi) async {
    final TimeOfDay? secilen = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (secilen != null) {
      String ilacAdi = ilacBilgisi.split(":")[0];
      await dbHelper.alarmKaydet(ilacAdi, secilen.format(context));
      await ilacBildirimiZamanla(ilacAdi, secilen);
      _verileriYukle();
    }
  }

  Future<void> kirikkaleEczaneleriniGetir() async {
    const String apiKey = "4SQJEdxeYLsHeJMCjx3xho:6T2CUB72y5GHjvvmlQQzTr";
    try {
      final response = await http.get(
        Uri.parse("https://api.collectapi.com/health/dutyPharmacy?il=Kirikkale"),
        headers: {"authorization": "apikey $apiKey"}
      );
      if (response.statusCode == 200) {
        setState(() {
          nobetciEczaneler = json.decode(response.body)['result'];
          yukleniyor = false;
        });
      }
    } catch (e) { setState(() => yukleniyor = false); }
  }
}