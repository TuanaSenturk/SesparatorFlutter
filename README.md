# Sesparator – Mobil Uygulama

Sesli Bankacılık Asistanı'nın Flutter ile geliştirilen Android uygulaması. Müşteriler işlemlerini konuşarak yapar, yöneticiler paneli telefondan izler.

BLM4587 dönem projesi – Tuana Şentürk, Ahmet Cevat Deniz

## Gereksinimler
- Flutter 3.44 veya üstü (Dart 3.13.7+)
- Android Studio (Android SDK ve emülatör)
- Çalışan Web API: https://github.com/TuanaSenturk/Sesparator

## Kurulum

### 1. Flutter
https://docs.flutter.dev/get-started adresindeki adımlarla kurun, sonra kontrol edin:
```
flutter doctor
```
"Android toolchain" satırında hata olmamalıdır.

### 2. Web API
Sesparator deposunun README'sine göre kurup `http` profiliyle çalıştırın. API `http://localhost:5231` adresinde açılır. Gemini anahtarı yalnızca API tarafındadır.

### 3. Mobil uygulama
```
git clone https://github.com/TuanaSenturk/SesparatorFlutter.git
cd SesparatorFlutter
flutter pub get
```

## Çalıştırma ve API adresi

### Emülatör
Ek ayar gerekmez. Varsayılan adres `http://10.0.2.2:5231`, emülatörden bilgisayarın localhost'una ulaşır.
```
flutter run
```

### Gerçek telefon (USB)
Telefonda USB hata ayıklamayı açıp kabloyu takın:
```
adb reverse tcp:5231 tcp:5231
flutter run --dart-define=API_ADRESI=http://127.0.0.1:5231
```
Kablo her takıldığında `adb reverse` komutunu yeniden çalıştırın.

## APK oluşturma
API adresi APK'ya derleme sırasında yazılır:
```
flutter build apk --dart-define=API_ADRESI=http://127.0.0.1:5231
```
Çıktı: `build/app/outputs/flutter-apk/app-release.apk`

Bu APK'yı kullanırken de `adb reverse` komutu gerekir.

## Test hesapları
Tüm şifreler: `Test123!`

| Rol | E-posta |
|---|---|
| Müşteri | ada.koc@sesparator.test |
| Yönetici | yonetici@sesparator.test |

## Klasör yapısı
- `lib/models`: API verilerinin sınıfları
- `lib/services`: API istekleri, oturum, ses kaydı ve çalma
- `lib/screens`: ekranlar
- `lib/widgets`: ortak arayüz parçaları
- `lib/utils`: biçimlendirme ve IBAN doğrulama

## Sık karşılaşılan hatalar
- **"Sunucuya bağlanılamadı":** API'nin çalıştığını, telefonda `adb reverse` komutunun verildiğini kontrol edin.
- **Mikrofon çalışmıyor:** Uygulama ayarlarından mikrofon iznini açın.
- **"Kotası tükendi":** Ücretsiz Gemini kotası dolmuştur.