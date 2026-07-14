import 'package:flutter/material.dart';
import 'saglik_asistani.dart'; // Dosya ismin farklıysa güncelle
import 'ev_asistani.dart';     // Dosya ismin farklıysa güncelle

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({Key? key}) : super(key: key);

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _seciliSayfa = 0;

  // Sayfa listesi
  final List<Widget> _sayfalar = [
    const DashboardOzet(),
    const SaglikAsistaniEkrani(),
    const EvAsistaniEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _sayfalar[_seciliSayfa],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _seciliSayfa,
        onTap: (index) => setState(() => _seciliSayfa = index),
        selectedItemColor: const Color(0xFF1A1A2E),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Özet'),
          BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'Sağlık'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ev'),
        ],
      ),
    );
  }
}

// --- Dashboard Özet Widget'ı ---
class DashboardOzet extends StatelessWidget {
  const DashboardOzet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Hoş Geldin Sueda', style: TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Günlük Özet", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  
                  // Sağlık Özeti Kartı
                  _ozetKart(
                    context,
                    "Sağlık Durumu",
                    "Bugün içilecek 2 ilaç var",
                    Icons.medication,
                    Colors.redAccent,
                    () => DefaultTabController.of(context).animateTo(1),
                  ),

                  const SizedBox(height: 12),

                  // Ev Özeti Kartı
                  _ozetKart(
                    context,
                    "Ev Durumu",
                    "3 cihaz açık, sıcaklık 22°C",
                    Icons.home_work,
                    Colors.blueAccent,
                    () => DefaultTabController.of(context).animateTo(2),
                  ),

                  const SizedBox(height: 25),
                  const Text("Hızlı Erişim", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  
                  Row(
                    children: [
                      _hizliErisimButon(Icons.qr_code_scanner, "Barkod Oku"),
                      _hizliErisimButon(Icons.local_pharmacy, "Nöbetçi Eczane"),
                      _hizliErisimButon(Icons.emergency, "Acil Yardım"),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ozetKart(BuildContext context, String baslik, String altBaslik, IconData ikon, Color renk, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: renk.withOpacity(0.1), child: Icon(ikon, color: renk)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(altBaslik, style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _hizliErisimButon(IconData ikon, String etiket) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade200)),
            child: Icon(ikon, color: const Color(0xFF1A1A2E)),
          ),
          const SizedBox(height: 8),
          Text(etiket, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}