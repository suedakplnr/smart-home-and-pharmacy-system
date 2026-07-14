"""
BASİT AKILLI ASİSTAN BACKEND
Flutter ile entegre çalışır
"""

import os
import json
import base64
import wave
import tempfile
from flask import Flask, request, jsonify
from flask_cors import CORS
import sqlite3
from datetime import datetime

# Flask uygulaması
app = Flask(__name__)
CORS(app)

print("=" * 50)
print("🤖 AKILLI ASİSTAN BACKEND BAŞLATILDI")
print("=" * 50)

# Veritabanı oluştur
def init_db():
    """Basit veritabanı oluştur"""
    conn = sqlite3.connect('asistan.db')
    c = conn.cursor()
    
    # İlaçlar tablosu
    c.execute('''CREATE TABLE IF NOT EXISTS ilaclar
                 (id INTEGER PRIMARY KEY, ad TEXT, stok INTEGER, fiyat REAL)''')
    
    # Cihazlar tablosu
    c.execute('''CREATE TABLE IF NOT EXISTS cihazlar
                 (id INTEGER PRIMARY KEY, ad TEXT, durum INTEGER)''')
    
    # Örnek veriler
    c.execute("SELECT COUNT(*) FROM ilaclar")
    if c.fetchone()[0] == 0:
        ilaclar = [
            ('Parasetamol', 50, 15.99),
            ('İbufen', 25, 28.50),
            ('Aspirin', 100, 12.75),
            ('Ventolin', 15, 45.00)
        ]
        c.executemany("INSERT INTO ilaclar (ad, stok, fiyat) VALUES (?, ?, ?)", ilaclar)
    
    c.execute("SELECT COUNT(*) FROM cihazlar")
    if c.fetchone()[0] == 0:
        cihazlar = [
            (1, 'Salon Işığı', 0),
            (2, 'Mutfak Işığı', 0),
            (3, 'Termostat', 0)
        ]
        c.executemany("INSERT INTO cihazlar (id, ad, durum) VALUES (?, ?, ?)", cihazlar)
    
    conn.commit()
    conn.close()
    print("✅ Veritabanı hazır")

# Vosk modelini yükle
def init_vosk():
    """Vosk modelini yükle"""
    try:
        from vosk import Model, KaldiRecognizer
        
        # Modeli indir (ilk çalıştırmada)
        model_path = "vosk-model"
        if not os.path.exists(model_path):
            print("📥 Vosk modeli indiriliyor...")
            import urllib.request
            import zipfile
            
            # Küçük model (10 MB)
            url = "https://alphacephei.com/vosk/models/vosk-model-small-tr-0.3.zip"
            urllib.request.urlretrieve(url, "model.zip")
            
            with zipfile.ZipFile("model.zip", 'r') as zip_ref:
                zip_ref.extractall(".")
            
            os.rename("vosk-model-small-tr-0.3", "vosk-model")
            os.remove("model.zip")
            print("✅ Vosk modeli indirildi")
        
        model = Model(model_path)
        print("✅ Vosk modeli yüklendi")
        return model
        
    except Exception as e:
        print(f"⚠️ Vosk yüklenemedi: {e}")
        return None

# Başlangıç işlemleri
init_db()
vosk_model = init_vosk()

# API Endpoint'leri
@app.route('/')
def home():
    return jsonify({
        "status": "online",
        "service": "Akıllı Asistan API",
        "endpoints": ["/ses_islem", "/metin_islem", "/cihazlar", "/ilaclar"]
    })

@app.route('/ses_islem', methods=['POST'])
def ses_islem():
    """Ses dosyasını al, metne çevir, işle"""
    try:
        print("\n🎤 Ses işleme isteği")
        
        # Ses verisini al
        data = request.json
        if not data or 'audio' not in data:
            return jsonify({"error": "Ses verisi yok"}), 400
        
        audio_base64 = data['audio']
        
        # Base64'ü decode et
        audio_bytes = base64.b64decode(audio_base64)
        
        # Geçici WAV dosyası oluştur
        with tempfile.NamedTemporaryFile(suffix='.wav', delete=False) as temp_file:
            temp_path = temp_file.name
            temp_file.write(audio_bytes)
        
        # Vosk ile metne çevir
        if vosk_model:
            wf = wave.open(temp_path, 'rb')
            rec = KaldiRecognizer(vosk_model, wf.getframerate())
            
            metin = ""
            while True:
                data = wf.readframes(4000)
                if len(data) == 0:
                    break
                if rec.AcceptWaveform(data):
                    result = json.loads(rec.Result())
                    metin = result.get('text', '')
            
            wf.close()
            os.unlink(temp_path)
            
            if metin:
                print(f"✅ Tanındı: {metin}")
                
                # Basit işlem yap
                yanit = isle_metin(metin)
                
                return jsonify({
                    "success": True,
                    "metin": metin,
                    "yanit": yanit
                })
        
        # Vosk yoksa veya tanıyamazsa
        return jsonify({
            "success": False,
            "error": "Ses tanınamadı",
            "alternatif": "Lütfen metin olarak gönderin"
        })
        
    except Exception as e:
        print(f"❌ Hata: {e}")
        return jsonify({"error": str(e)}), 500

@app.route('/metin_islem', methods=['POST'])
def metin_islem():
    """Metni işle"""
    try:
        data = request.json
        metin = data.get('text', '').lower()
        
        if not metin:
            return jsonify({"error": "Metin yok"}), 400
        
        print(f"📝 Metin işleniyor: {metin}")
        
        yanit = isle_metin(metin)
        
        return jsonify({
            "success": True,
            "yanit": yanit
        })
        
    except Exception as e:
        return jsonify({"error": str(e)}), 500

def isle_metin(metin):
    """Metni işle ve yanıt ver"""
    metin = metin.lower()
    
    # Işık kontrolü
    if 'ışık' in metin or 'lamba' in metin:
        if 'aç' in metin:
            conn = sqlite3.connect('asistan.db')
            c = conn.cursor()
            c.execute("UPDATE cihazlar SET durum = 1 WHERE ad LIKE '%ışık%'")
            conn.commit()
            conn.close()
            return "💡 Işıkları açtım!"
        elif 'kapat' in metin:
            conn = sqlite3.connect('asistan.db')
            c = conn.cursor()
            c.execute("UPDATE cihazlar SET durum = 0 WHERE ad LIKE '%ışık%'")
            conn.commit()
            conn.close()
            return "🌙 Işıkları kapattım!"
    
    # İlaç sorgulama
    elif any(kelime in metin for kelime in ['ilaç', 'hap', 'tablet', 'şurup']):
        ilac_ara = None
        for ilac in ['parasetamol', 'ibufen', 'aspirin', 'ventolin']:
            if ilac in metin:
                ilac_ara = ilac
                break
        
        conn = sqlite3.connect('asistan.db')
        c = conn.cursor()
        
        if ilac_ara:
            c.execute("SELECT ad, stok, fiyat FROM ilaclar WHERE LOWER(ad) LIKE ?", 
                     (f"%{ilac_ara}%",))
        else:
            c.execute("SELECT ad, stok FROM ilaclar LIMIT 3")
        
        ilaclar = c.fetchall()
        conn.close()
        
        if ilaclar:
            yanit = "İlaç bilgileri:\n"
            for ilac in ilaclar:
                if len(ilac) == 3:
                    yanit += f"• {ilac[0]}: {ilac[1]} adet, {ilac[2]} TL\n"
                else:
                    yanit += f"• {ilac[0]}: {ilac[1]} adet\n"
            return yanit
        else:
            return "İlaç bulunamadı."
    
    # Sıcaklık kontrolü
    elif any(kelime in metin for kelime in ['sıcaklık', 'termostat', 'derece']):
        return "🌡️ Termostat ayarlandı. İstenilen sıcaklık: 22°C"
    
    # Selam
    elif any(kelime in metin for kelime in ['merhaba', 'selam', 'hey']):
        return "👋 Merhaba! Ben akıllı ev ve eczane asistanınız. Nasıl yardımcı olabilirim?"
    
    # Teşekkür
    elif 'teşekkür' in metin or 'sağ ol' in metin:
        return "🙏 Rica ederim! Başka bir isteğiniz var mı?"
    
    # Yardım
    elif 'yardım' in metin or 'ne yapabilirsin' in metin:
        return """🤖 Yapabildiklerim:
• Işıkları açıp kapatmak
• İlaç stoklarını sorgulamak
• Termostatı ayarlamak
• Size yardımcı olmak!"""
    
    # Default
    else:
        return f"Anladım: '{metin}'. Bununla nasıl yardımcı olabilirim?"

@app.route('/cihazlar', methods=['GET'])
def get_cihazlar():
    """Cihaz durumlarını getir"""
    conn = sqlite3.connect('asistan.db')
    c = conn.cursor()
    c.execute("SELECT * FROM cihazlar")
    cihazlar = c.fetchall()
    conn.close()
    
    return jsonify({
        "success": True,
        "cihazlar": [
            {"id": c[0], "ad": c[1], "durum": bool(c[2])}
            for c in cihazlar
        ]
    })

@app.route('/ilaclar', methods=['GET'])
def get_ilaclar():
    """İlaç listesini getir"""
    conn = sqlite3.connect('asistan.db')
    c = conn.cursor()
    c.execute("SELECT * FROM ilaclar")
    ilaclar = c.fetchall()
    conn.close()
    
    return jsonify({
        "success": True,
        "ilaclar": [
            {"id": i[0], "ad": i[1], "stok": i[2], "fiyat": i[3]}
            for i in ilaclar
        ]
    })

if __name__ == '__main__':
    print("\n🌐 API Sunucusu başlatılıyor...")
    print("📱 Flutter'dan bağlanmak için:")
    print("   • Emulator: http://10.0.2.2:5000")
    print("   • Gerçek cihaz: http://<BİLGİSAYAR_IP>:5000")
    print("\n🚀 Hazır! Flutter uygulamanızı başlatın.")
    
    app.run(host='0.0.2.2', port=5000, debug=True)