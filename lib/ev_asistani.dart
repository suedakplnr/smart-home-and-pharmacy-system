import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class EvAsistaniEkrani extends StatefulWidget {
  const EvAsistaniEkrani({Key? key}) : super(key: key);

  @override
  EvAsistaniEkraniState createState() => EvAsistaniEkraniState();
}

class EvAsistaniEkraniState extends State<EvAsistaniEkrani> {
  late final stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = 'Sizi dinliyorum...';
  
  // --- Durum Değişkenleri ---
  bool isLightOn = false;
  bool isTvOn = false;
  bool isAcOn = false;
  bool isDoorLocked = true;
  double temperature = 22.0;
  int energyUsage = 150; 
  String airQuality = "İyi";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // --- Senaryo Modları ---
  void _setScenario(String mode) {
    setState(() {
      if (mode == "Uyku") {
        isLightOn = false;
        isTvOn = false;
        isAcOn = false;
        isDoorLocked = true;
        temperature = 20.0;
        energyUsage = 40;
        _text = "Uyku modu aktif: Her şey kapatıldı, kapılar kilitlendi.";
      } else if (mode == "Film") {
        isLightOn = false;
        isTvOn = true;
        energyUsage = 210;
        _text = "Film modu aktif: Işıklar kapatıldı, TV açıldı.";
      } else if (mode == "Normal") {
        isLightOn = true;
        isTvOn = false;
        temperature = 23.0;
        energyUsage = 180;
        _text = "Normal moda dönüldü.";
      }
    });
  }

  // --- Ses Dinleme Fonksiyonu ---
  void _listen() async {
    if (!_isListening) {
      final available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (result) {
          setState(() {
            _text = result.recognizedWords;
            if (result.finalResult) {
              _isListening = false;
              _processCommand(result.recognizedWords.toLowerCase());
            }
          });
        });
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  // --- Komut İşleme Merkezi ---
  void _processCommand(String command) {
    setState(() {
      // Lamba Kontrolü
      if (command.contains('ışığı aç')) {
        isLightOn = true;
        energyUsage += 40;
        _text = "Işıklar açıldı 💡";
      } else if (command.contains('ışığı kapat')) {
        isLightOn = false;
        energyUsage -= 40;
        _text = "Işıklar kapatıldı 🌑";
      } 
      // Televizyon Kontrolü
      else if (command.contains('televizyonu aç') || command.contains('tv aç')) {
        isTvOn = true;
        energyUsage += 100;
        _text = "Televizyon açıldı 📺";
      } else if (command.contains('televizyonu kapat') || command.contains('tv kapat')) {
        isTvOn = false;
        energyUsage -= 100;
        _text = "Televizyon kapatıldı 📺";
      }
      // Klima Kontrolü
      else if (command.contains('klimayı aç')) {
        isAcOn = true;
        energyUsage += 500;
        _text = "Klima çalıştırıldı ✨";
      } else if (command.contains('klimayı kapat')) {
        isAcOn = false;
        energyUsage -= 500;
        _text = "Klima kapatıldı ❄️";
      }
      // Kapı Kontrolü
      else if (command.contains('kapıyı aç') || command.contains('kilidi aç')) {
        isDoorLocked = false;
        _text = "Kapı kilidi açıldı 🔓";
      } else if (command.contains('kapıyı kilitle')) {
        isDoorLocked = true;
        _text = "Kapı güvenle kilitlendi 🔒";
      }
      // Uyku Modu Kısayolu
      else if (command.contains('uyku modu')) {
        _setScenario("Uyku");
      }

      // Sıcaklık Ayarı (RegExp)
      final match = RegExp(r'\d+').firstMatch(command);
      if (match != null && command.contains('derece')) {
        temperature = double.parse(match.group(0)!);
        _text = "Sıcaklık $temperature dereceye ayarlandı 🌡️";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text('Akıllı Kontrol Paneli'),
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildQuickStats(),
            _buildVoicePanel(),
            _buildScenarioSection(),
            _buildDeviceGrid(),
            const SizedBox(height: 100), 
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _listen,
        backgroundColor: _isListening ? Colors.red : const Color(0xFF16213E),
        icon: Icon(_isListening ? Icons.stop : Icons.mic),
        label: Text(_isListening ? "Durdur" : "Komut Ver"),
      ),
    );
  }

  // --- Arayüz Bileşenleri ---

  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1A1A2E),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(Icons.bolt, "${energyUsage}W", "Tüketim", Colors.yellow),
          _statItem(Icons.air, airQuality, "Hava Kalitesi", Colors.cyan),
          _statItem(Icons.thermostat, "${temperature.toInt()}°C", "İç Sıcaklık", Colors.orange),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String val, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 5),
        Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildVoicePanel() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _isListening ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
            child: Icon(_isListening ? Icons.graphic_eq : Icons.chat_bubble_outline, color: _isListening ? Colors.red : Colors.blue),
          ),
          const SizedBox(width: 15),
          Expanded(child: Text(_text, style: TextStyle(color: Colors.grey.shade800))),
        ],
      ),
    );
  }

  Widget _buildScenarioSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _scenarioBtn("Uyku", Icons.bedtime),
          _scenarioBtn("Film", Icons.movie),
          _scenarioBtn("Normal", Icons.wb_sunny),
        ],
      ),
    );
  }

  Widget _scenarioBtn(String label, IconData icon) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _setScenario(label),
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
          child: Column(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF1A1A2E)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      children: [
        _deviceCard("Lamba", isLightOn ? "Açık" : "Kapalı", Icons.light, isLightOn ? Colors.yellow : Colors.grey),
        _deviceCard("Klima", isAcOn ? "Çalışıyor" : "Kapalı", Icons.ac_unit, isAcOn ? Colors.blue : Colors.grey),
        _deviceCard("Kapı", isDoorLocked ? "Kilitli" : "Açık", isDoorLocked ? Icons.lock : Icons.lock_open, isDoorLocked ? Colors.green : Colors.red),
        _deviceCard("TV", isTvOn ? "Açık" : "Beklemede", Icons.tv, isTvOn ? Colors.purple : Colors.grey),
      ],
    );
  }

  Widget _deviceCard(String title, String subtitle, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}