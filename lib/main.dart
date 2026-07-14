import 'package:flutter/material.dart';
import 'ev_asistani.dart';
import 'saglik_asistani.dart';

void main() {
  runApp(const EvSaglikAsistaniApp());
}

class EvSaglikAsistaniApp extends StatelessWidget {
  const EvSaglikAsistaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Debug bandını kaldırır
      title: 'Ev & Sağlık Asistanı',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1A1A2E), // Modern koyu lacivert tema
      ),
      home: const AnaEkran(),
    );
  }
}

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: CustomScrollView(
        slivers: [
          // Şık Üst Başlık (SliverAppBar)
          SliverAppBar(
            expandedHeight: 180.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Akıllı Ev & Sağlık', 
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                  ),
                ),
                child: const Icon(Icons.auto_awesome, size: 80, color: Colors.white10),
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Hoş Geldin Sueda", 
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
                  ),
                  const Text(
                    "Bugün her şey kontrol altında.",
                    style: TextStyle(color: Colors.grey, fontSize: 16)
                  ),
                  const SizedBox(height: 30),

                  // --- SAĞLIK ASİSTANI KARTI ---
                  _menuKarti(
                    context,
                    baslik: "Sağlık Asistanı",
                    ozet: "İlaç hatırlatıcı, Barkod okuyucu ve Eczaneler",
                    ikon: Icons.medical_information,
                    renk: const Color(0xFFE94560),
                    sayfa: const SaglikAsistaniEkrani(),
                  ),

                  const SizedBox(height: 20),

                  // --- EV ASİSTANI KARTI ---
                  _menuKarti(
                    context,
                    baslik: "Ev Asistanı",
                    ozet: "Sesli komutlar, Işık ve Termostat kontrolü",
                    ikon: Icons.home_rounded,
                    renk: const Color(0xFF0F3460),
                    sayfa: const EvAsistaniEkrani(),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Alt Bilgi Notu (Mühendislik Detayı)
                  Center(
                    child: Text(
                      "Sistem Aktif • MQTT Bağlantısı Hazır",
                      style: TextStyle(color: Colors.green.shade700, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Menü Kartı Tasarımı (Widget)
  Widget _menuKarti(BuildContext context, {
    required String baslik, 
    required String ozet, 
    required IconData ikon, 
    required Color renk,
    required Widget sayfa
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => sayfa));
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: renk.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: renk.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(ikon, color: renk, size: 35),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(baslik, 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(ozet, 
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
