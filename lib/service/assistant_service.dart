import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_sound_record/flutter_sound_record.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';

class AssistantService {
  static const String _baseUrl = "http://10.0.2.2:5000";
  final FlutterSoundRecord _recorder = FlutterSoundRecord();  // SoundRecord kullanıyoruz
  final FlutterTts _tts = FlutterTts();

  AssistantService() {
    _initTTS();
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage("tr-TR");
    await _tts.setSpeechRate(0.5);
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  Future<String> recordAndProcess() async {
    try {
      // 1. Mikrofon izni kontrolü
      if (!await _recorder.hasPermission()) {
        return "Mikrofon izni verilmedi";
      }

      // 2. Geçici dosya yolu oluştur
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/recording.pcm'; // WAV yerine PCM16 kullanıyoruz

      // 3. Kayıt başlat
      await _recorder.start(
        path: path,
        encoder: AudioEncoder.AAC,
      );

      // 4. 3 saniye kayıt
      await Future.delayed(const Duration(seconds: 3));

      // 5. Kayıt durdur
      await _recorder.stop();

      // 6. Dosyayı kontrol et
      final audioFile = File(path);
      if (!await audioFile.exists()) {
        return "Kayıt dosyası oluşturulamadı";
      }

      // 7. Dosyayı oku ve base64'e çevir
      Uint8List audioBytes = await audioFile.readAsBytes();
      String audioBase64 = base64Encode(audioBytes);

      // 8. Dosyayı sil
      await audioFile.delete();

      // 9. API'ye gönder
      return await _sendAudioToAPI(audioBase64);
    } catch (e) {
      return "Hata: $e";
    }
  }

  // 10. API'ye gönderme fonksiyonu
  Future<String> _sendAudioToAPI(String audioBase64) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/ses_islem'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'audio': audioBase64}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          final metin = data['metin'] ?? '';
          final yanit = data['yanit'] ?? '';

          // Yanıtı konuştur
          await speak(yanit);

          return "🎤 Söylediğiniz: $metin\n\n🤖 $yanit";
        } else {
          return "Ses anlaşılamadı";
        }
      }

      return "Sunucu hatası: ${response.statusCode}";
    } catch (e) {
      return "Bağlantı hatası: $e";
    }
  }
}
