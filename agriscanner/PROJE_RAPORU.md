# 🌱 AgriScanner (Lensera) - Proje Raporu

**Proje Adı:** AgriScanner / Lensera  
**Platform:** Flutter (iOS & Android)  
**Geliştirme Tarihi:** 2026  
**Geliştirici:** Utku Atar  

---

## 📋 İçindekiler

1. [Proje Özeti](#proje-özeti)
2. [Teknoloji Altyapısı](#teknoloji-altyapısı)
3. [Uygulama Ekranları](#uygulama-ekranları)
4. [Servisler ve İş Mantığı](#servisler-ve-iş-mantığı)
5. [Yapay Zeka Modeli](#yapay-zeka-modeli)
6. [Veri Tabanları](#veri-tabanları)
7. [Güncel Çalışmalar (11-12 Ocak 2026)](#güncel-çalışmalar-11-12-ocak-2026)
8. [Güncel Çalışmalar (Mayıs 2026)](#güncel-çalışmalar-mayıs-2026)

---

## 📌 Proje Özeti

AgriScanner (Lensera), çiftçilere ve tarımla ilgilenen kullanıcılara yardımcı olmak için geliştirilmiş yapay zeka destekli bir mobil tarım uygulamasıdır.

### Temel Özellikler:
- 📷 **Toprak Analizi:** Kamera ile toprak fotoğrafı çekerek toprak türünü tespit etme
- 🌍 **81 İl İklim Verisi:** Türkiye'nin tüm illerinin iklim bilgilerini içeren kapsamlı veritabanı
- 🌾 **Ürün Önerisi:** Toprak ve iklim koşullarına göre en uygun bitkileri önerme
- 🔍 **Bitki Sorgusu:** "Bu bitkiyi yetiştirebilir miyim?" özelliği
- 📖 **Yetiştirme Rehberi:** Her bitki için detaylı yetiştirme kılavuzu
- 🤖 **AI Chatbot:** Gemini AI destekli tarım asistanı
- 📍 **GPS Konum:** Otomatik şehir tespiti
- 📊 **Geçmiş Takibi:** Yapılan analizlerin kaydedilmesi

---

## 🛠 Teknoloji Altyapısı

### Framework & Dil
- **Flutter** 3.10+ (Dart SDK)
- **iOS** ve **Android** desteği

### Bağımlılıklar (Dependencies)

| Paket | Versiyon | Açıklama |
|-------|----------|----------|
| `firebase_core` | ^4.3.0 | Firebase altyapısı |
| `firebase_auth` | ^6.1.3 | Kullanıcı kimlik doğrulama |
| `camera` | ^0.11.0+2 | Kamera erişimi |
| `tflite_flutter` | ^0.12.1 | TensorFlow Lite modeli |
| `geolocator` | ^14.0.2 | GPS konum servisi |
| `geocoding` | ^4.0.0 | Koordinat-adres dönüşümü |
| `google_generative_ai` | ^0.4.7 | Gemini AI entegrasyonu |
| `shared_preferences` | ^2.2.2 | Yerel veri depolama |
| `mobile_scanner` | ^7.0.0 | QR kod tarama |
| `google_fonts` | ^6.3.3 | Yazı tipleri |
| `image` | ^4.1.3 | Görüntü işleme |

---

### Kullanılan Teknolojiler ve Araçlar (Detaylı)

Bu bölüm, projede kullanılan yazılım teknolojilerini, kütüphaneleri ve geliştirme araçlarını “rapora eklenebilir” seviyede ayrıntılı şekilde açıklar.

#### 1) Uygulama Çatısı: Flutter + Dart
- **Flutter**: Tek kod tabanı ile iOS ve Android için native derlenen mobil uygulama geliştirme çatısıdır.
  - UI katmanı; **Widget** hiyerarşisi ile oluşturulur (`StatelessWidget` / `StatefulWidget`).
  - Navigasyon ve ekran akışları `Navigator` ile yönetilir.
- **Dart**: Flutter’ın dili olup asenkron işlemler için `Future`, `async/await` ve `Stream` altyapısı sunar.
  - Projede, kamera/konum/model yükleme gibi uzun süren işler asenkron yürütülür.
- **Hata Yakalama (Runtime Stabilitesi)**:
  - `runZonedGuarded` ile uygulama başlatılır; yakalanmayan hatalar loglanır ve kullanıcıya hata ekranı gösterilebilir.
  - `FlutterError.onError` ile Flutter framework hataları yakalanır.

#### 2) Kimlik Doğrulama ve Backend: Firebase
- **`firebase_core`**: Firebase’i uygulamada başlatmak için kullanılır.
  - Uygulama açılışında `Firebase.initializeApp(...)` ile platforma uygun seçeneklerle initialize edilir.
- **`firebase_auth`**: Kullanıcı yönetimi ve giriş/kayıt için kullanılır.
  - E-posta/şifre ile giriş ve kayıt akışı.
  - Şifre sıfırlama (Forgot Password) gibi akışlar.
- **`firebase_options.dart`**: Projede bulunan bu dosya, tipik olarak **FlutterFire CLI** tarafından üretilen platform-konfigürasyonlarını içerir.

#### 3) Yerel Veri Saklama: SharedPreferences
- **`shared_preferences`**: Küçük ölçekli anahtar-değer verilerini cihaz üzerinde saklamak için kullanılır.
  - “Oturumumu Açık Tut / Remember Me” gibi tercihler.
  - Tema tercihi (açık/koyu mod) gibi kullanıcı ayarları.
  - Analiz/geçmiş kayıtları: JSON listeleri olarak saklanarak uygulama içinde geçmiş görüntüleme sağlanır.

#### 4) Toprak Analizi (Makine Öğrenmesi) ve Görüntü İşleme
- **`tflite_flutter`**: TensorFlow Lite modelini cihaz üzerinde (offline) çalıştırmak için kullanılır.
  - Model dosyası uygulama içine asset olarak eklenmiştir: `assets/models/soil_classifier.tflite`.
  - Model, görüntüden toprak sınıfı olasılıkları üretir; projede örnek sınıflar: Alluvial / Black / Clay / Red.
  - Model çalıştırılamazsa (asset yoksa ya da interpreter açılmazsa) uygulama fallback stratejisine geçebilir.
- **`image`**: Görüntü decode/resize/piksel işleme için kullanılır.
  - Fotoğrafın yeniden boyutlandırılması, renk uzayı analizleri, piksel üzerinden hızlı “toprak mı?” kontrolü gibi adımlarda kullanılır.
  - Projede, TFLite modelinin yanı sıra **renk analizi temelli** alternatif sınıflandırma (fallback) yaklaşımı da bulunur.

#### 5) Kamera ve QR/Barcode Tarama
- **`camera`**: Cihaz kamerasına erişim ve fotoğraf çekmek için kullanılır.
  - Kamera başlatma/kapama, ön-arka kamera değiştirme, `CameraPreview` ile canlı görüntü.
  - Fotoğraf çekiminde `takePicture()` ile `XFile` alınır.
- **`mobile_scanner`**: QR/Barcode tarama için kullanılır.
  - Kamera üzerinden QR içerikleri okunur ve uygulama akışlarına entegre edilebilir.

#### 6) Konum Servisleri Açısından Teknoloji Altyapısı
- **`geolocator`**: GPS konumunu almak ve izin yönetimini yapmak için kullanılır.
  - İzin kontrolü (`checkPermission`, `requestPermission`) ve konum alma (`getCurrentPosition`).
  - Konum servisleri kapalıysa kullanıcı ayarlara yönlendirilebilir.
- **`geocoding`**: Enlem-boylam bilgisini şehir/il gibi adres bileşenlerine çevirmek için kullanılır.
  - Otomatik şehir tespiti (iklim verisi seçiminde kullanıcıya kolaylık sağlar).

#### 7) Yapay Zeka (Üretken AI) Entegrasyonu
- **`google_generative_ai`**: Google Gemini modeli ile sohbet tabanlı asistan deneyimi sağlar.
  - Projede model adı olarak `gemini-1.5-flash` kullanılmıştır.
  - Sistem talimatı (system prompt) ile asistanın rolü ve yanıt dili/üslubu belirlenir.
  - Not: API anahtarının uygulama içinde sabit tutulması (hard-coded) pratik olsa da güvenlik açısından önerilmez; üretim ortamında genellikle Remote Config / backend proxy / güvenli saklama yaklaşımı tercih edilir.

#### 8) Tipografi ve UI Tasarım Araçları
- **`google_fonts`**: Google Fonts üzerinden font kullanımı sağlar.
  - Tema içinde font/typography yönetimini kolaylaştırır.
- **Material Design**: Flutter’ın Material bileşenleri ile modern mobil UI.
  - Projede görsel olarak “glassmorphism” tarzı kartlar, animasyonlar ve custom widget arkaplanları bulunur.

#### 9) Dosya Yolları ve Depolama
- **`path`**: Dosya yolu işlemlerinde platform bağımsız path birleştirme/çözümleme.
- **`path_provider`**: Uygulamanın cihaz üzerindeki uygun dizinlerine (docs/cache vb.) erişim.
  - Çekilen görsellerin geçici/kalıcı saklanması gibi senaryolarda kullanılır.

#### 10) Proje Yapısı ve Mimari Yaklaşım
- **Sayfa (UI) Katmanı**: `lib/pages/` altında ekranlar; her ekran kendi kullanıcı akışını yönetir.
- **Servis Katmanı**: `lib/services/` altında iş mantığı ve dış bağımlılıkların (konum, TFLite, geçmiş, öneri vb.) toplandığı katman.
  - Bu yaklaşım, UI ile iş mantığını ayrıştırarak bakım/okunabilirliği artırır.
- **Tema Katmanı**: `lib/theme/` altında tema ve tema kontrolü; tema modu `SharedPreferences` ile persist edilir.

#### 11) Platform Build Zinciri (iOS / Android)
- **Android**:
  - Gradle tabanlı derleme (Android Studio/Gradle Wrapper üzerinden).
  - `android/` altında `build.gradle(.kts)` ve `settings.gradle(.kts)` yapılandırmaları.
- **iOS**:
  - Xcode ile derleme ve imzalama.
  - **CocoaPods** (Pods klasörü) ile iOS native bağımlılık yönetimi.
  - `ios/Runner.xcworkspace` üzerinden proje çalıştırma.

#### 12) Geliştirme Araçları ve Çalışma Ortamı
- **IDE/Editor**: Visual Studio Code (Flutter/Dart eklentileri ile).
- **Flutter SDK + Dart SDK**: `flutter pub get`, `flutter run`, `flutter build` komutları ile geliştirme/derleme.
- **Xcode**: iOS release build, cihazda kurulum ve code signing süreçleri.
- **Gradle / Android Toolchain**: Android derleme zinciri.
- **Git** (varsa): Versiyonlama, değişiklik takibi ve güvenli geri alma.

#### 13) Kod Kalitesi ve Statik Analiz
- **`flutter_lints`**: Dart analyzer lint kuralları ile kod kalitesi standardı.
- **`analysis_options.yaml`**: Analyzer ayarları ve lint etkinleştirmeleri.

## 📱 Uygulama Ekranları

### 1. Giriş Ekranı (login_page.dart)

**Dosya:** `lib/pages/login_page.dart` (593 satır)

**Görsel Özellikler:**
- 🌸 Animasyonlu çiçek tarlası arka planı (`FlowerFieldBackground`)
- 📱 Modern cam efektli (glassmorphism) kart tasarımı
- ✨ Fade ve slide animasyonları

**Fonksiyonlar:**
- E-posta ile giriş yapma (Firebase Authentication)
- "Oturumumu Açık Tut" checkbox'ı (Remember Me)
- Kayıtlı kullanıcı bilgilerini otomatik doldurma
- Şifreyi göster/gizle toggle butonu
- Şifremi unuttum linki
- Hesap oluştur yönlendirmesi

**Bileşenler:**
```
┌─────────────────────────────────────┐
│         🌱 LENSERA                  │
│      Çiçek Tarlası Arka Plan        │
├─────────────────────────────────────┤
│  ┌─────────────────────────────┐   │
│  │   📧 E-posta / Kullanıcı    │   │
│  └─────────────────────────────┘   │
│  ┌─────────────────────────────┐   │
│  │   🔒 Şifre          👁️      │   │
│  └─────────────────────────────┘   │
│  ☑️ Oturumumu açık tut              │
│  ┌─────────────────────────────┐   │
│  │       GİRİŞ YAP             │   │
│  └─────────────────────────────┘   │
│       Şifremi Unuttum              │
│    Hesabınız yok mu? Kaydolun      │
└─────────────────────────────────────┘
```

---

### 2. Kayıt Ekranı (register_page.dart)

**Dosya:** `lib/pages/register_page.dart` (619 satır)

**Fonksiyonlar:**
- Yeni kullanıcı kaydı oluşturma
- Ad Soyad, E-posta, Kullanıcı adı, Telefon girişi
- Şifre ve şifre tekrarı doğrulaması
- Firebase'e kullanıcı kaydetme
- Doğrulama kuralları (şifre uzunluğu, e-posta formatı vb.)

**Form Alanları:**
- 👤 Ad Soyad
- 📧 E-posta
- 🆔 Kullanıcı Adı
- 📱 Telefon Numarası
- 🔒 Şifre
- 🔒 Şifre Tekrarı

---

### 3. Şifremi Unuttum Ekranı (forgot_password_page.dart)

**Dosya:** `lib/pages/forgot_password_page.dart`

**Fonksiyonlar:**
- E-posta ile şifre sıfırlama bağlantısı gönderme
- Firebase Password Reset entegrasyonu

---

### 4. Ana Sayfa (home_page.dart)

**Dosya:** `lib/pages/home_page.dart` (1183 satır)

**Sayfa Yapısı:**
- Alt navigasyon çubuğu ile 3 sekme
- Modern glassmorphism tasarım

**Sekmeler:**

#### 4.1 Ana Sayfa Sekmesi 🏠
```
┌─────────────────────────────────────┐
│  ☀️ Günaydın, [Kullanıcı Adı]!      │
│     Bugün tarım için harika bir gün │
├─────────────────────────────────────┤
│  ┌───────────┐  ┌───────────┐      │
│  │ 🌿 Bitki  │  │ 🟤 Toprak │      │
│  │   Tara    │  │   Tara    │      │
│  └───────────┘  └───────────┘      │
│  ┌───────────┐  ┌───────────┐      │
│  │ 📱 QR Kod │  │ 🤖 Chatbot│      │
│  │   Tara    │  │           │      │
│  └───────────┘  └───────────┘      │
├─────────────────────────────────────┤
│  📊 Son Analizler                   │
│  • Toprak Analizi - Alüvyal        │
│  • Domates Sorgusu - %85           │
└─────────────────────────────────────┘
```

**Özellikler:**
- Saate göre selamlama (Günaydın, İyi günler, İyi akşamlar, İyi geceler)
- Kullanıcı adını gösterme
- 4 ana işlem kartı
- Son 3 analiz önizlemesi

#### 4.2 Geçmiş Sekmesi 📜
```
┌─────────────────────────────────────┐
│  📜 Geçmiş                    🗑️    │
├─────────────────────────────────────┤
│  ┌─────────────────────────────┐   │
│  │ 🟤 Toprak Analizi           │   │
│  │ Alüvyal Toprak - Antalya    │   │
│  │ 12 Ocak 2026, 14:30         │   │
│  └─────────────────────────────┘   │
│  ┌─────────────────────────────┐   │
│  │ 🌱 Domates Sorgusu          │   │
│  │ Uygunluk: %85 - İstanbul    │   │
│  │ 12 Ocak 2026, 13:15         │   │
│  └─────────────────────────────┘   │
└─────────────────────────────────────┘
```

**Özellikler:**
- Tüm analiz geçmişini listeleme
- Kayıt silme (swipe veya tıklama)
- Tüm geçmişi temizleme
- Kayıt detaylarını görüntüleme
- Tarih ve saat gösterimi

#### 4.3 Ayarlar Sekmesi ⚙️
```
┌─────────────────────────────────────┐
│  ⚙️ Ayarlar                         │
├─────────────────────────────────────┤
│  👤 Kullanıcı Adı                   │
│  📧 email@example.com               │
├─────────────────────────────────────┤
│  🌙 Karanlık Tema          [Toggle] │
│  🔔 Bildirimler           [Toggle]  │
│  🌍 Dil                   Türkçe    │
├─────────────────────────────────────┤
│  📄 Hakkında                        │
│  🔒 Gizlilik Politikası             │
│  📞 İletişim                        │
├─────────────────────────────────────┤
│  🚪 Çıkış Yap                       │
└─────────────────────────────────────┘
```

**Özellikler:**
- Açık/Karanlık tema geçişi
- Kullanıcı profil bilgileri
- Oturum kapatma

---

### 5. Tarama Ekranı (scan_page.dart)

**Dosya:** `lib/pages/scan_page.dart` (910 satır)

**3 Tarama Modu:**

#### 5.1 Bitki Tarama 🌿
- Kamera ile bitki fotoğrafı çekme
- (Henüz model entegre edilmedi - gelecek geliştirme)

#### 5.2 Toprak Tarama 🟤
```
┌─────────────────────────────────────┐
│  ← Toprak Tara                      │
├─────────────────────────────────────┤
│                                     │
│         [KAMERA ÖNİZLEME]           │
│                                     │
│    ┌─────────────────────────┐     │
│    │ Toprak yüzeyini net     │     │
│    │ görecek şekilde kamerayı│     │
│    │ konumlandırın.          │     │
│    └─────────────────────────┘     │
├─────────────────────────────────────┤
│  📍 Konum: İstanbul (GPS)           │
│     veya                            │
│  📍 Şehir Seçin ▼                   │
├─────────────────────────────────────┤
│         [📸 FOTOĞRAF ÇEK]           │
└─────────────────────────────────────┘
```

**Akış:**
1. Kamera açılır
2. Kullanıcı şehir seçer (GPS otomatik veya manuel)
3. Fotoğraf çekilir
4. TFLite modeli toprak türünü analiz eder
5. Sonuç sayfasına yönlendirilir

#### 5.3 QR Kod Tarama 📱
- `mobile_scanner` paketi ile QR kod okuma
- Ürün bilgisi veya bağlantı açma

---

### 6. Şehir Seçim Ekranı (city_selection_page.dart)

**Dosya:** `lib/pages/city_selection_page.dart`

**Özellikler:**
- Türkiye'nin 81 ili listeleme
- Arama özelliği
- İklim bilgisi önizlemesi
- GPS ile otomatik şehir tespiti butonu

```
┌─────────────────────────────────────┐
│  ← Şehir Seçimi                     │
├─────────────────────────────────────┤
│  🔍 [Şehir ara...]                  │
├─────────────────────────────────────┤
│  📍 Konumumu Kullan                 │
├─────────────────────────────────────┤
│  Adana          19.1°C  647mm      │
│  Adıyaman       17.5°C  685mm      │
│  Ankara         11.9°C  387mm      │
│  Antalya        18.7°C  1070mm     │
│  ...                               │
└─────────────────────────────────────┘
```

---

### 7. Analiz Sonuç Ekranı (analysis_result_page.dart)

**Dosya:** `lib/pages/analysis_result_page.dart` (976 satır)

**Ekran Bölümleri:**

#### 7.1 Toprak Analizi Kartı
```
┌─────────────────────────────────────┐
│  🟤 Toprak Türü           %87 ✓    │
│     Alüvyal Toprak                  │
│                                     │
│  Nehir yataklarında biriken verimli │
│  toprak. Tarım için idealdir.       │
│                                     │
│  [Yüksek verim] [İyi su tutma]      │
│  [Zengin mineral] [Kolay işleme]    │
└─────────────────────────────────────┘
```

#### 7.2 Bitki Sorgusu Kartı (YENİ ✨)
```
┌─────────────────────────────────────┐
│  🔍 Bu bitkiyi yetiştirebilir miyim?│
├─────────────────────────────────────┤
│  [Bitki adını yazın...        🔍]   │
│                                     │
│  ┌─ Öneriler ─────────────────┐    │
│  │ 🌱 Domates                 │    │
│  │ 🌱 Domuz Dikeni            │    │
│  └────────────────────────────┘    │
│                                     │
│  Hızlı seçim:                       │
│  [Domates] [Buğday] [Mısır]        │
│  [Patates] [Biber] [Üzüm]          │
└─────────────────────────────────────┘
```

**Autocomplete Özellikleri:**
- Yazarken eşleşen bitkiler listelenir
- Türkçe karakter desteği (ı, ğ, ü, ş, ö, ç)
- Hızlı seçim chip'leri

#### 7.3 Bitki Sorgu Sonucu Dialog
```
┌─────────────────────────────────────┐
│  🌱 Domates                    ✕   │
├─────────────────────────────────────┤
│  Uygunluk Oranı                     │
│  ████████████░░░░ %78              │
├─────────────────────────────────────┤
│  📊 Değerlendirme:                  │
│  Bu toprak türü için uygun,         │
│  Sıcaklık uygun, Yağış uygun,       │
│  pH değeri uygun                    │
├─────────────────────────────────────┤
│  💡 Kısa İpuçları:                  │
│  ✓ Sera veya açıkta yetişir        │
│  ✓ Düzenli sulama önemli           │
│  ✓ Destek sistemi gerekir          │
├─────────────────────────────────────┤
│  📖 YETİŞTİRME REHBERİ              │
│  ─────────────────────────────────  │
│  🌱 Ekim Zamanı:                    │
│  Mart-Mayıs (Açıkta), Yıl boyu     │
│  (Sera)                             │
│  ─────────────────────────────────  │
│  🌾 Hasat Zamanı:                   │
│  Haziran-Ekim (Açıkta)             │
│  ─────────────────────────────────  │
│  🏗️ Toprak Hazırlığı:               │
│  Derin, organik maddece zengin     │
│  toprak. Sıra arası 100-120 cm     │
│  ─────────────────────────────────  │
│  💧 Sulama:                         │
│  Düzenli ve damla sulama ideal     │
│  ─────────────────────────────────  │
│  🧪 Gübreleme:                      │
│  Dikimde taban gübresi, meyve      │
│  tutumunda potasyum ve kalsiyum    │
│  ─────────────────────────────────  │
│  🐛 Zararlı Kontrolü:               │
│  Yaprak küfü, beyaz sinek ve       │
│  domates güvesi ana sorunlar       │
│  ─────────────────────────────────  │
│  ✂️ Hasat İpuçları:                 │
│  Pembe olum döneminde sofralık,    │
│  kırmızı olumda salça için ideal   │
├─────────────────────────────────────┤
│              [Kapat]                │
└─────────────────────────────────────┘
```

#### 7.4 İklim Bilgisi Kartı
```
┌─────────────────────────────────────┐
│  📍 İstanbul            [İlkbahar] │
├─────────────────────────────────────┤
│  🌡️ Sıcaklık    💧 Yağış   💨 Nem  │
│     14.1°C        700mm      72%   │
└─────────────────────────────────────┘
```

#### 7.5 Toprak Özellikleri Kartı
```
┌─────────────────────────────────────┐
│  📊 Toprak Özellikleri              │
├─────────────────────────────────────┤
│  pH         ████████░░  6.7        │
│  Azot (N)   █████████░  90 mg/kg   │
│  Fosfor (P) █████░░░░░  45 mg/kg   │
│  Potasyum   ██████████  120 mg/kg  │
│  Nem        ██████░░░░  55%        │
│  Drenaj     ███████░░░  65%        │
└─────────────────────────────────────┘
```

#### 7.6 Önerilen Ürünler Listesi
```
┌─────────────────────────────────────┐
│  ✅ Önerilen Ürünler                │
├─────────────────────────────────────┤
│  1. 🌾 Buğday              %92     │
│     Kışlık ekim için ideal         │
│  ─────────────────────────────────  │
│  2. 🌻 Ayçiçeği            %88     │
│     Güneşli alanları sever         │
│  ─────────────────────────────────  │
│  3. 🥔 Patates             %85     │
│     Serin iklimi sever             │
└─────────────────────────────────────┘
```

#### 7.7 Önerilmeyen Ürünler
```
┌─────────────────────────────────────┐
│  ⚠️ Önerilmeyen Ürünler             │
├─────────────────────────────────────┤
│  🍊 Portakal               %25     │
│  Sıcaklık yetersiz, Don riski      │
└─────────────────────────────────────┘
```

---

### 8. Chatbot Ekranı (chatbot_page.dart)

**Dosya:** `lib/pages/chatbot_page.dart` (637 satır)

```
┌─────────────────────────────────────┐
│  ← Lensera Asistan          🤖     │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 🤖 Merhaba! Ben Lensera    │   │
│  │ yapay zeka asistanıyım.    │   │
│  │ Tarım hakkında sorularınızı│   │
│  │ yanıtlayabilirim.          │   │
│  └─────────────────────────────┘   │
│                                     │
│          ┌─────────────────────┐   │
│          │ Domates nasıl      │   │
│          │ yetiştirilir?      │   │
│          └─────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 🤖 Domates yetiştirmek için│   │
│  │ şu adımları izleyin:       │   │
│  │ 1. Fide dikimi Nisan-Mayıs │   │
│  │ 2. Güneşli alan seçin      │   │
│  │ 3. Düzenli sulama yapın    │   │
│  │ ...                        │   │
│  └─────────────────────────────┘   │
│                                     │
├─────────────────────────────────────┤
│  [Mesajınızı yazın...        📤]   │
└─────────────────────────────────────┘
```

**Özellikler:**
- Gemini AI (gemini-1.5-flash) entegrasyonu
- Türkçe tarım uzmanı sistem prompt'u
- Gerçek zamanlı sohbet
- Mesaj geçmişi
- Yazıyor animasyonu
- Hata durumunda fallback yanıtlar

**System Prompt Uzmanlık Alanları:**
- Bitki hastalıkları ve zararlıları
- Sulama teknikleri
- Toprak türleri
- Gübreleme
- Mevsimsel ekim/hasat
- 81 il iklim koşulları
- Sebze/meyve yetiştirme

---

## ⚙️ Servisler ve İş Mantığı

### 1. TFLiteSoilService (tflite_soil_service.dart)

**Dosya:** `lib/services/tflite_soil_service.dart` (436 satır)

**Amaç:** TensorFlow Lite modeli ile toprak sınıflandırması

**Sınıflandırılan Toprak Türleri:**
| Tür | Türkçe Adı | pH | Özellikler |
|-----|------------|-----|------------|
| Alluvial Soil | Alüvyal Toprak | 6.7 | Nehir yatakları, yüksek verimlilik |
| Black Soil | Siyah Toprak (Çernozyom) | 7.3 | Organik madde zengini |
| Clay Soil | Killi Toprak | 6.5 | Su tutar, ağır işlenir |
| Red Soil | Kırmızı Toprak | 6.0 | Demir oksit zengini |

**Fonksiyonlar:**
```dart
Future<void> initialize()           // Model yükleme
Future<SoilClassificationResult> classifyImage(File)  // Görüntü analizi
bool _isValidSoilImage(img.Image)   // Toprak doğrulama
Float32List _preprocessImage(img.Image)  // Görüntü ön işleme
```

---

### 2. CropRecommendationService (crop_recommendation_service.dart)

**Dosya:** `lib/services/crop_recommendation_service.dart` (700+ satır)

**Amaç:** Toprak ve iklime göre ürün önerisi

**Desteklenen Bitkiler (19 adet):**
- Tahıllar: Buğday, Arpa, Mısır, Pirinç
- Baklagiller: Mercimek, Nohut, Kuru Fasulye, Soya
- Yağlı Tohumlar: Ayçiçeği, Pamuk, Yer Fıstığı
- Meyveler: Üzüm, Karpuz, Nar, Portakal
- Sebzeler: Patates, Domates, Soğan, Biber

**Her Bitki İçin Saklanan Veriler:**
```dart
class CropRules {
  double? tempMin;    // Minimum sıcaklık
  double? tempMax;    // Maximum sıcaklık
  double? rainMin;    // Minimum yağış
  double? phMin;      // Minimum pH
  double? phMax;      // Maximum pH
}

class CropGrowingGuide {
  String plantingTime;      // Ekim zamanı
  String harvestTime;       // Hasat zamanı
  String soilPreparation;   // Toprak hazırlığı
  String wateringNeeds;     // Sulama
  String fertilization;     // Gübreleme
  String pestControl;       // Zararlı kontrolü
  String harvestingTips;    // Hasat ipuçları
}
```

**Fonksiyonlar:**
```dart
getRecommendations()      // Toprak+iklim bazlı öneri
querySingleCrop()         // Tek bitki sorgusu
searchCrops(query)        // Autocomplete arama
getGrowingGuide(name)     // Yetiştirme rehberi
turkishToEnglish(name)    // İsim dönüşümü
```

---

### 3. ClimateService (climate_service.dart)

**Dosya:** `lib/services/climate_service.dart` (362 satır)

**Amaç:** Türkiye'nin 81 ili için iklim verileri

**Her İl İçin Saklanan Veriler:**
```dart
class CityClimateData {
  String cityName;        // Şehir adı
  double avgTemperature;  // Yıllık ortalama sıcaklık
  double avgRainfall;     // Yıllık yağış (mm)
  double avgHumidity;     // Ortalama nem (%)
  String climateZone;     // İklim bölgesi
  int frostFreeDays;      // Don olmayan gün sayısı
  double minWinterTemp;   // Kış minimum
  double maxSummerTemp;   // Yaz maximum
}
```

**İklim Bölgeleri:**
- Akdeniz
- Karadeniz
- Marmara
- Karasal
- Sert Karasal
- Akdeniz-Karasal geçiş

---

### 4. HistoryService (history_service.dart)

**Dosya:** `lib/services/history_service.dart` (97 satır)

**Amaç:** Kullanıcı analiz geçmişini yönetme

**Veri Modeli:**
```dart
class HistoryRecord {
  String id;              // Benzersiz ID
  String title;           // Başlık
  String subtitle;        // Alt başlık
  String type;            // Tür (soil_analysis, crop_query)
  DateTime date;          // Tarih
  Map<String, dynamic>? data;  // Ek veriler
}
```

**Fonksiyonlar:**
```dart
getHistory()          // Tüm geçmişi getir
addRecord(record)     // Kayıt ekle
deleteRecord(id)      // Kayıt sil
clearHistory()        // Tüm geçmişi temizle
```

**Depolama:** SharedPreferences (JSON formatında)

---

### 5. UserService (user_service.dart)

**Dosya:** `lib/services/user_service.dart` (53 satır)

**Amaç:** Kullanıcı oturum yönetimi

**Fonksiyonlar:**
```dart
saveLoginCredentials(email, password, rememberMe)
getSavedCredentials()
clearCredentials()
getDisplayName()
```

---

### 6. LocationService (location_service.dart)

**Dosya:** `lib/services/location_service.dart` (53 satır)

**Amaç:** GPS ile konum tespiti

**Fonksiyonlar:**
```dart
requestLocationPermission()  // İzin isteme
getCurrentCity()             // Şehir adı alma
```

---

## 🤖 Yapay Zeka Modeli

### TensorFlow Lite Toprak Sınıflandırma Modeli

**Model Dosyası:** `assets/models/soil_classifier.tflite`

**Model Özellikleri:**
- **Giriş Boyutu:** 256x256 piksel
- **Giriş Formatı:** RGB görüntü, normalize edilmiş [0,1]
- **Çıkış:** 4 sınıf olasılık değeri
- **Güven Eşiği:** %45

**Sınıflar:**
1. Alluvial Soil (Alüvyal)
2. Black Soil (Çernozyom)
3. Clay Soil (Killi)
4. Red Soil (Kırmızı)

**Görüntü Doğrulama:**
- HSL renk uzayında toprak renk kontrolü
- Hue: 0-60° (kahverengi tonları)
- Saturation: min %5
- Lightness: %5-%75

---

## 📊 Veri Tabanları

### 1. Firebase Authentication
- Kullanıcı kaydı ve giriş
- E-posta doğrulama
- Şifre sıfırlama

### 2. SharedPreferences (Yerel)
- Oturum bilgileri (remember me)
- Analiz geçmişi
- Tema tercihi

### 3. Statik Veriler (Kod içinde)
- 81 il iklim verileri
- 19 bitki bilgisi ve kuralları
- 4 toprak türü özellikleri
- Yetiştirme rehberleri

---

## 🆕 Güncel Çalışmalar (11-12 Ocak 2026)

### 📍 1. Otomatik Konum Servisi

**Eklenen Dosya:** `lib/services/location_service.dart`

**Yapılanlar:**
- `geolocator` ve `geocoding` paketleri eklendi
- GPS izin yönetimi implementasyonu
- Koordinattan şehir adı dönüşümü
- iOS Info.plist konum izinleri eklendi
- Android Manifest konum izinleri eklendi

**Kullanım:** Toprak tarama ekranında "Konumumu Kullan" butonu

---

### 🔐 2. Oturumumu Açık Tut Özelliği

**Değiştirilen Dosyalar:**
- `lib/pages/login_page.dart`
- `lib/services/user_service.dart` (YENİ)

**Yapılanlar:**
- UserService sınıfı oluşturuldu
- "Oturumumu açık tut" checkbox'ı eklendi
- Kayıtlı kullanıcı bilgileri SharedPreferences'a kaydediliyor
- Uygulama açıldığında otomatik doldurma

---

### 📜 3. Analiz Geçmişi Sistemi

**Eklenen Dosya:** `lib/services/history_service.dart`

**Yapılanlar:**
- HistoryRecord veri modeli oluşturuldu
- CRUD operasyonları (Create, Read, Update, Delete)
- Maksimum 50 kayıt limiti
- JSON serileştirme
- Home sayfası Geçmiş sekmesi güncellendi
- Kayıt silme ve temizleme özellikleri

**Kaydedilen Veriler:**
- Toprak analizleri (soil_analysis)
- Bitki sorguları (crop_query)

---

### 🔍 4. Bitki Sorgusu Autocomplete

**Değiştirilen Dosya:** `lib/pages/analysis_result_page.dart`

**Yapılanlar:**
- TextField'a autocomplete özelliği eklendi
- Türkçe karakter normalizasyonu (ı→i, ğ→g, ü→u, ş→s, ö→o, ç→c)
- Yazarken eşleşen bitkiler listeleniyor
- Hızlı seçim chip'leri eklendi

---

### 📖 5. Yetiştirme Rehberi

**Değiştirilen Dosya:** `lib/services/crop_recommendation_service.dart`

**Yapılanlar:**
- `CropGrowingGuide` sınıfı oluşturuldu
- 19 bitki için detaylı yetiştirme rehberi
- Her rehber 7 bölüm içeriyor:
  - 🌱 Ekim Zamanı
  - 🌾 Hasat Zamanı
  - 🏗️ Toprak Hazırlığı
  - 💧 Sulama İhtiyacı
  - 🧪 Gübreleme
  - 🐛 Zararlı Kontrolü
  - ✂️ Hasat İpuçları

---

### 🐛 6. %0 Uygunluk Hatası Düzeltmesi

**Sorun:** Türkçe bitki ismi yazıldığında %0 sonuç dönüyordu

**Çözüm:**
- `cropNamesTrToEn` haritası eklendi (Türkçe→İngilizce)
- `turkishToEnglish()` metodu eklendi
- `querySingleCrop()` metodu güncellendi
- Türkçe isim otomatik İngilizce'ye çevriliyor

---

### 🤖 7. Gemini AI Chatbot Entegrasyonu

**Değiştirilen Dosya:** `lib/pages/chatbot_page.dart`

**Yapılanlar:**
- `google_generative_ai` paketi eklendi
- Gemini 1.5 Flash modeli entegre edildi
- Türkçe tarım uzmanı sistem prompt'u yazıldı
- Gerçek zamanlı AI yanıtları
- Hata durumunda fallback mekanizması

---

### 💾 8. Sorgu Geçmişe Kaydetme

**Yapılanlar:**
- Bitki sorguları otomatik geçmişe kaydediliyor
- Kaydedilen bilgiler:
  - Sorgulanan bitki adı
  - Uygunluk yüzdesi
  - Şehir
  - Toprak türü
  - Tarih/saat

---

## 📁 Proje Dosya Yapısı

```
agriscanner/
├── lib/
│   ├── main.dart                    # Uygulama giriş noktası
│   ├── firebase_options.dart        # Firebase yapılandırması
│   │
│   ├── pages/
│   │   ├── login_page.dart          # Giriş ekranı
│   │   ├── register_page.dart       # Kayıt ekranı
│   │   ├── forgot_password_page.dart # Şifre sıfırlama
│   │   ├── home_page.dart           # Ana sayfa (3 sekme)
│   │   ├── scan_page.dart           # Tarama ekranı
│   │   ├── city_selection_page.dart # Şehir seçimi
│   │   ├── analysis_result_page.dart # Analiz sonuçları
│   │   └── chatbot_page.dart        # AI asistan
│   │
│   ├── services/
│   │   ├── tflite_soil_service.dart # TFLite toprak analizi
│   │   ├── crop_recommendation_service.dart # Ürün önerisi
│   │   ├── climate_service.dart     # 81 il iklim verileri
│   │   ├── history_service.dart     # Geçmiş yönetimi
│   │   ├── user_service.dart        # Kullanıcı servisi
│   │   ├── location_service.dart    # GPS konum
│   │   └── soil_analysis_service.dart # (Eski servis)
│   │
│   ├── theme/
│   │   ├── app_theme.dart           # Tema tanımları
│   │   └── theme_controller.dart    # Tema kontrolcüsü
│   │
│   └── widgets/
│       └── flower_field_background.dart # Animasyonlu arka plan
│
├── assets/
│   ├── models/
│   │   ├── soil_classifier.tflite   # AI modeli
│   │   └── soil_labels.txt          # Sınıf etiketleri
│   └── images/                      # Görsel dosyaları
│
├── ios/                             # iOS platform dosyaları
├── android/                         # Android platform dosyaları
└── pubspec.yaml                     # Bağımlılıklar
```

---

## 📈 Özet İstatistikler

| Metrik | Değer |
|--------|-------|
| Toplam Sayfa | 8 |
| Toplam Servis | 7 |
| Desteklenen Şehir | 81 |
| Desteklenen Bitki | 19 |
| Toprak Türü | 4 |
| Toplam Satır Kod | ~6000+ |
| Uygulama Boyutu | ~35 MB (iOS) |

---

**Rapor Tarihi:** 12 Ocak 2026  
**Hazırlayan:** GitHub Copilot (Claude Opus 4.5)

---

## 🆕 Güncel Çalışmalar (Mayıs 2026)

### 🌱 1. Akıllı Bitki Sulama Takip Sistemi

**Eklenen Dosyalar:**
- `lib/services/watering_service.dart` (YENİ — 440 satır)
- `lib/pages/plant_growing_page.dart` (YENİ — 620 satır)

**Değiştirilen Dosyalar:**
- `lib/pages/home_page.dart`
- `lib/main.dart`
- `pubspec.yaml`
- `android/app/src/main/AndroidManifest.xml`

**Eklenen Bağımlılıklar:**

| Paket | Versiyon | Açıklama |
|-------|----------|----------|
| `flutter_local_notifications` | ^18.0.0 | Yerel bildirim yönetimi |
| `timezone` | ^0.10.0 | Zaman dilimi desteği |

Ana sayfaya "Ne Ekmek İstersiniz? 🌱" başlıklı yeni bir bölüm eklendi. Bu bölüm, uygulamanın bitki tanıma modelinde bulunan dört bitkiyi (Elma, Yaban Mersini, Kiraz/Vişne, Mısır) yatay kaydırılabilir gradient kartlar şeklinde sunmaktadır. Her kart, bitkinin emojisini, adını ve güncel sulama durumunu (kalan süre veya gecikme uyarısı) göstermektedir.

Kullanıcı bir bitkiye tıkladığında, o bitkiye özel tasarlanmış `PlantGrowingPage` sayfası açılmaktadır. Bu sayfa şu bölümlerden oluşmaktadır:

- **Gradient başlık:** Bitkinin emojisi ve bilimsel adı ile tasarlanmış, bitkiye özel renk paletinde gradient bir SliverAppBar.
- **Sulama durumu kartı:** Dairesel ilerleme göstergesi (CircularProgressIndicator) ile son sulamadan bu yana geçen süre ve bir sonraki sulamaya kalan süreyi gerçek zamanlı olarak gösteren bir kart. İlerleme rengi kalan süreye göre yeşilden turuncuya ve kırmızıya geçiş yapmaktadır.
- **"Suladım!" butonu:** Kullanıcı bu butona bastığında son sulama zamanı SharedPreferences'a kaydedilmekte, mevcut bildirimler iptal edilmekte ve iki yeni bildirim planlanmaktadır: birincisi sulama aralığı sonunda "Sulama zamanı geldi!" bildirimi, ikincisi sulama aralığı + 2 saat sonra "Sulama saatin geçti, koş ve sula!" acil bildirimi.
- **Bakım bilgileri:** Güneş ihtiyacı, sıcaklık aralığı, nem, toprak tipi, gübreleme ve budama bilgilerini içeren detaylı bakım kartı.
- **Yetiştirme ipuçları:** Bitkiye özel numaralı ipuçları listesi.
- **Hastalık uyarıları:** Bitkide sık görülen hastalıkları chip formatında gösteren uyarı kartı.

#### Bildirim Sistemi

Bildirim sistemi `flutter_local_notifications` paketi ile kurulmuş olup uygulama kapalı olsa bile çalışmaktadır. Bildirimler `zonedSchedule` yöntemiyle planlanmakta ve `AndroidScheduleMode.inexactAllowWhileIdle` modu ile pil optimizasyonuna uyumlu şekilde tetiklenmektedir. Android 13+ için `POST_NOTIFICATIONS`, zamanlanmış bildirimler için `RECEIVE_BOOT_COMPLETED` ve titreşim için `VIBRATE` izinleri AndroidManifest.xml dosyasına eklenmiştir.

#### Sulama Aralıkları

Her bitki için belirlenen sulama aralıkları şu şekildedir:

| Bitki | Sulama Aralığı | Gecikme Uyarısı |
|-------|---------------|-----------------|
| Elma | 48 saat | +2 saat |
| Yaban Mersini | 24 saat | +2 saat |
| Kiraz / Vişne | 48 saat | +2 saat |
| Mısır | 36 saat | +2 saat |

#### WateringService Teknik Detayları

`WateringService` sınıfı statik metotlarla çalışan bir singleton servis olarak tasarlanmıştır. Uygulama başlatılırken `main.dart` içinde `WateringService.initialize()` çağrısı ile timezone veritabanı ve bildirim kanalları yapılandırılmaktadır. Her bitki için sulama kaydı `WateringRecord` modeli ile JSON formatında saklanmaktadır. Bu model son sulama zamanı, bir sonraki sulama zamanı, ilerleme yüzdesi, gecikme süresi ve gecikme durumu bilgilerini hesaplayabilen getter metotları içermektedir.

---

### 🔐 2. Şifre Güvenliği Düzeltmesi

**Değiştirilen Dosya:** `lib/services/user_service.dart`

Uygulamanın önceki sürümünde "Oturumumu Açık Tut" özelliği için kullanıcı şifresi `SharedPreferences`'a düz metin (plain text) olarak kaydedilmekteydi. Bu durum ciddi bir güvenlik açığı oluşturuyordu çünkü SharedPreferences verileri cihazda şifrelenmeden saklanmakta ve kötü niyetli bir uygulamanın bu verilere erişebilme potansiyeli bulunmaktaydı.

Yapılan düzeltmede şifre artık hiçbir şekilde yerel depolamaya kaydedilmemektedir. Firebase Authentication, kullanıcı oturumlarını kendi güvenli token sistemi ile yönetmektedir. Kullanıcı bir kez giriş yaptığında Firebase Auth oturum token'ını güvenli şekilde saklamakta ve uygulama yeniden açıldığında `FirebaseAuth.instance.currentUser` üzerinden mevcut oturumu kontrol etmektedir. "Oturumumu Açık Tut" özelliği artık yalnızca e-posta adresini ön doldurma amacıyla saklamaktadır. Ayrıca eski sürümlerden cihazda kalmış olabilecek şifre verileri otomatik olarak temizlenmektedir.

---

### 👤 3. Kişiye Özel Hesap Sistemi (Per-User Data Isolation)

**Değiştirilen Dosyalar:**
- `lib/services/user_service.dart`
- `lib/services/history_service.dart`
- `lib/services/watering_service.dart`
- `lib/main.dart`

Uygulamanın önceki sürümünde tüm kullanıcı verileri (analiz geçmişi, sulama kayıtları) SharedPreferences'ta sabit anahtarlarla saklanmaktaydı. Bu durum aynı cihazda farklı hesaplarla giriş yapıldığında tüm kullanıcıların aynı verileri görmesine neden olmaktaydı.

Yapılan geliştirmede `UserService` sınıfına `userKey()` metodu eklenerek tüm SharedPreferences anahtarları kullanıcının Firebase UID'si ile ön eklenmektedir. Örneğin, daha önce `analysis_history` olarak saklanan veri artık `{uid}_analysis_history` formatında saklanmaktadır. Bu sayede her kullanıcı yalnızca kendi analiz geçmişini, sulama kayıtlarını ve tercihlerini görebilmektedir.

Ayrıca `main.dart` dosyasına otomatik giriş (auto-login) kontrolü eklenmiştir. Uygulama açıldığında `UserService.isLoggedIn()` metodu ile aktif Firebase oturumu kontrol edilmekte, oturum varsa doğrudan ana sayfaya, yoksa giriş sayfasına yönlendirme yapılmaktadır.

---

### ☁️ 4. Cloud Firestore Veritabanı Entegrasyonu

**Eklenen Dosyalar:**
- `lib/services/firestore_service.dart` (YENİ — 130 satır)

**Değiştirilen Dosyalar:**
- `lib/services/history_service.dart`
- `lib/pages/register_page.dart`
- `lib/pages/login_page.dart`
- `pubspec.yaml`

**Eklenen Bağımlılık:**

| Paket | Versiyon | Açıklama |
|-------|----------|----------|
| `cloud_firestore` | ^6.1.1 | Google Cloud Firestore veritabanı |

Uygulamadaki tüm kullanıcı verileri daha önce yalnızca cihaz üzerinde SharedPreferences ile saklanmaktaydı. Bu yaklaşımın iki temel sorunu bulunmaktaydı: veriler cihaz değiştirildiğinde kaybolmakta ve birden fazla cihazda senkronize edilememekteydi.

Cloud Firestore entegrasyonu ile kullanıcı profilleri, analiz geçmişleri ve sulama kayıtları artık bulut tabanlı bir NoSQL veritabanında saklanmaktadır. Firestore, Google'ın sunucusuz (serverless) altyapısı üzerinde çalışmakta olup otomatik ölçeklendirme, gerçek zamanlı senkronizasyon ve çevrimdışı destek sunmaktadır.

#### Firestore Veri Yapısı

Veritabanı yapısı kullanıcı bazlı alt koleksiyonlardan oluşmaktadır:

```
users/{uid}/
├── email, displayName, username, phone, role, createdAt, lastLogin
├── history/{recordId}/
│   ├── title, type, date, data
├── watering/{plantId}/
│   ├── lastWatered, nextWateringDue, updatedAt
└── activity_logs/{autoId}/
    ├── action, details, timestamp
```

#### FirestoreService

`FirestoreService` sınıfı şu işlevleri sağlamaktadır:

- **Kullanıcı profili yönetimi:** Kayıt sırasında `createUserProfile()` ile kullanıcı bilgileri (ad, e-posta, kullanıcı adı, telefon) Firestore'a kaydedilmektedir. Her giriş yapıldığında `updateLastLogin()` ile son giriş zamanı güncellenmektedir.
- **Veri senkronizasyonu:** `HistoryService` güncellenerek her analiz kaydı hem yerel SharedPreferences'a hem de Firestore'a yazılmaktadır. Bu sayede çevrimdışı kullanım desteği korunurken bulut yedekleme de sağlanmaktadır.
- **İşlem logları:** `logActivity()` metodu ile kullanıcı eylemleri (tarama, sorgu vb.) zaman damgası ile kaydedilebilmektedir.

#### Güvenlik Kuralları

Firebase Console'da yapılandırılan Firestore güvenlik kuralları, her kullanıcının yalnızca kendi verilerine erişebilmesini (`request.auth.uid == userId`) garanti altına almaktadır. Kimlik doğrulaması yapılmamış kullanıcılar hiçbir veriye erişememektedir.

---

### 🌿 5. Bitki Hastalık Tanıma Modeli Analizi

**Analiz Edilen Dosyalar:**
- `assets/models/model.tflite` (9.5 MB)
- `assets/models/labels.txt` (11 sınıf)
- `lib/services/tflite_plant_service.dart`

Uygulamada bulunan mevcut bitki hastalık tanıma modelinin performansı sistematik olarak analiz edilmiştir. Model, PlantVillage veri setinden eğitilmiş bir TensorFlow Lite modelidir ve 11 sınıfı (4 bitki, 7 hastalık durumu + 4 sağlıklı durum) desteklemektedir.

#### Model Teknik Özellikleri

| Özellik | Değer |
|---------|-------|
| Input Shape | [1, 224, 224, 3] |
| Input Type | Float32 (0-1 normalize) |
| Output Shape | [1, 11] |
| Output Type | Float32 (Softmax) |
| Dosya Boyutu | 9.5 MB |
| Sınıf Sayısı | 11 |

#### Teşhis Sonuçları

Modelin güvenilirliğini test etmek amacıyla random gürültü (noise) testi uygulanmıştır. Bu testte modele tamamen rastgele piksel değerlerinden oluşan bir görüntü verilmiş ve çıktısı incelenmiştir. Sonuç oldukça olumsuz çıkmıştır: model, rastgele gürültüye %59 güvenle `Corn_(maize)___healthy` (Sağlıklı Mısır) tahmini vermiştir. Bu durum, modelin güçlü bir sınıf bias'ına sahip olduğunu ve gerçek tahmin yeteneğinin son derece düşük olduğunu kanıtlamaktadır.

Yapılan kontrollerde Flutter tarafındaki preprocessing kodunun (0-1 normalizasyon, 224x224 boyutlandırma) doğru çalıştığı, label sayısının model çıkış boyutu ile eşleştiği ve softmax çıktısının toplamının 1.0 olduğu doğrulanmıştır. Sorunun kesinlikle modelin eğitiminden kaynaklandığı tespit edilmiştir.

#### Sorunun Muhtemel Nedenleri

1. **Sınıf dengesizliği:** Eğitim veri setinde mısır görselleri diğer sınıflara göre orantısız fazla olabilmektedir.
2. **Yetersiz veri artırma (augmentation):** Model eğitim verilerini ezberleyip genelleme yapamamaktadır.
3. **Hatalı transfer learning:** Base modelin freeze/unfreeze stratejisi düzgün uygulanmamış olabilmektedir.
4. **Yetersiz eğitim süresi:** Epoch sayısı yeterli olmamış olabilir.
5. **Yüksek öğrenme hızı:** Fine-tuning aşamasında öğrenme hızının çok yüksek tutulması önceki öğrenmenin kaybolmasına neden olmuş olabilir.

---

### 🤖 6. Yeni Model Eğitim Altyapısı

**Oluşturulan Dosyalar:**
- `plant_model/scripts/02_prepare_dataset.py`
- `plant_model/scripts/03_train_model.py`
- `plant_model/scripts/04_convert_tflite.py`
- `plant_model/scripts/05_test_tflite.py`

Mevcut modelin sorunlarını çözmek amacıyla profesyonel bir model eğitim pipeline'ı hazırlanmıştır. Bu pipeline VS Code üzerinden Python ile çalışmak üzere tasarlanmıştır.

#### Eğitim Mimarisi: MobileNetV2 Transfer Learning

Yeni model eğitimi için MobileNetV2 mimarisi seçilmiştir. Bu tercih şu gerekçelere dayanmaktadır: MobileNetV2, mobil cihazlar için optimize edilmiş hafif bir mimaridir, TFLite'a sorunsuz çevrilmektedir, ImageNet üzerinde önceden eğitilmiş ağırlıkları güçlü transfer learning imkânı sunmaktadır ve düşük bellek/işlem gücü gereksinimleri ile mobil uygulamalarda verimli çalışmaktadır.

#### Eğitim Stratejisi (İki Aşamalı)

Eğitim iki aşamalı olarak planlanmıştır:

**Aşama 1 — Transfer Learning (Frozen Base):** MobileNetV2'nin tüm katmanları dondurularak yalnızca üstteki sınıflandırma katmanları (Dense + Dropout) eğitilmektedir. Bu aşamada 1e-3 öğrenme hızı ile 10 epoch eğitim yapılmaktadır. Amaç, sınıflandırma katmanlarının temel ayırt edici özellikleri öğrenmesidir.

**Aşama 2 — Fine-Tuning:** MobileNetV2'nin son 30 katmanı açılarak 1e-5 gibi çok düşük bir öğrenme hızıyla 15 epoch daha eğitim yapılmaktadır. Bu aşama, modelin bitki yapraklarına özgü ince detayları (doku, renk değişimleri, leke şekilleri) öğrenmesini sağlamaktadır.

#### Veri İşleme

Eğitim sırasında şu veri artırma teknikleri uygulanmaktadır: yatay ve dikey çevirme (`RandomFlip`), %30'a kadar döndürme (`RandomRotation`), %20'ye kadar yakınlaştırma (`RandomZoom`), parlaklık ve kontrast değişimleri. Ayrıca sınıf dengesizliğini düzeltmek için `class_weights` hesaplanarak eğitimde kullanılmaktadır.

#### Preprocessing Tutarlılığı

Eğitim scriptinde `Rescaling(1.0/255.0)` katmanı kullanılarak görüntüler 0-1 aralığına normalize edilmektedir. Flutter tarafında da `pixel.r.toDouble() / 255.0` ile aynı normalizasyon uygulanmaktadır. Bu tutarlılık, eğitim ve çalışma zamanı (inference) arasındaki uyumun korunması açısından kritik öneme sahiptir.

#### TFLite Çevirme

Eğitilen Keras modeli `TFLiteConverter` ile Float16 quantization uygulanarak TFLite formatına çevrilmektedir. Float16 quantization, model boyutunu yaklaşık yarıya düşürürken performans kaybını minimumda tutmaktadır.

#### Test ve Doğrulama

Test scripti iki kritik doğrulama gerçekleştirmektedir:
1. **Random noise bias testi:** Modele rastgele gürültü verilerek en yüksek güvenlik değerinin %30'un altında kalmasını kontrol etmektedir.
2. **Test set doğruluk analizi:** Ayrılmış test veri setinde sınıf bazlı ve toplam doğruluk oranını hesaplamakta, en çok karıştırılan sınıf çiftlerini raporlamaktadır.

---

## 📁 Güncellenmiş Proje Dosya Yapısı

```
agriscanner/
├── lib/
│   ├── main.dart                          # Uygulama giriş noktası (auto-login)
│   ├── firebase_options.dart              # Firebase yapılandırması
│   │
│   ├── pages/
│   │   ├── login_page.dart                # Giriş ekranı (Firestore lastLogin)
│   │   ├── register_page.dart             # Kayıt ekranı (Firestore profil)
│   │   ├── forgot_password_page.dart      # Şifre sıfırlama
│   │   ├── home_page.dart                 # Ana sayfa (bitki seçim bölümü)
│   │   ├── scan_page.dart                 # Tarama ekranı
│   │   ├── city_selection_page.dart       # Şehir seçimi
│   │   ├── analysis_result_page.dart      # Analiz sonuçları
│   │   ├── plant_result_page.dart         # Bitki analiz sonuçları
│   │   ├── plant_growing_page.dart        # 🆕 Bitki yetiştirme rehberi
│   │   └── chatbot_page.dart              # AI asistan
│   │
│   ├── services/
│   │   ├── tflite_soil_service.dart       # TFLite toprak analizi
│   │   ├── tflite_plant_service.dart      # TFLite bitki analizi
│   │   ├── crop_recommendation_service.dart # Ürün önerisi
│   │   ├── climate_service.dart           # 81 il iklim verileri
│   │   ├── history_service.dart           # Geçmiş yönetimi (per-user + Firestore)
│   │   ├── user_service.dart              # Kullanıcı servisi (güvenli)
│   │   ├── location_service.dart          # GPS konum
│   │   ├── watering_service.dart          # 🆕 Sulama takip servisi
│   │   ├── firestore_service.dart         # 🆕 Firestore veritabanı servisi
│   │   └── soil_analysis_service.dart     # Toprak analiz servisi
│   │
│   ├── theme/
│   │   ├── app_theme.dart                 # Tema tanımları
│   │   └── theme_controller.dart          # Tema kontrolcüsü
│   │
│   └── widgets/
│       └── flower_field_background.dart   # Animasyonlu arka plan
│
├── assets/
│   ├── models/
│   │   ├── model.tflite                   # Bitki hastalık modeli
│   │   ├── labels.txt                     # Bitki sınıf etiketleri
│   │   ├── soil_classifier.tflite         # Toprak sınıflandırma modeli
│   │   └── soil_labels.txt               # Toprak sınıf etiketleri
│   └── images/
│
├── ios/
├── android/
└── pubspec.yaml

plant_model/                               # 🆕 Model eğitim projesi
├── dataset/
│   ├── train/
│   ├── val/
│   └── test/
├── scripts/
│   ├── 02_prepare_dataset.py
│   ├── 03_train_model.py
│   ├── 04_convert_tflite.py
│   └── 05_test_tflite.py
└── outputs/
```

---

## 📈 Güncellenmiş Özet İstatistikler

| Metrik | Değer |
|--------|-------|
| Toplam Sayfa | 10 |
| Toplam Servis | 10 |
| Desteklenen Şehir | 81 |
| Desteklenen Bitki (Öneri) | 19 |
| Desteklenen Bitki (Sulama) | 4 |
| Toprak Türü | 4 |
| Bitki Hastalık Sınıfı | 11 |
| Toplam Satır Kod | ~9000+ |
| Veritabanı | Firebase Auth + Cloud Firestore + SharedPreferences |

---

**Rapor Güncelleme Tarihi:** 11 Mayıs 2026  
**Hazırlayan:** Antigravity AI (Google DeepMind)
