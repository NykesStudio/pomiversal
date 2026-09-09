# Kullanıcı cihaz bildirimi — 9 Eylül 2026

Kullanıcı arkadaşının Samsung A36 cihazında uygulamanın gayet iyi çalıştığını bildirdi. İşletim sistemi, kurulu paket sürümü ve tek tek denenmiş senaryolar belirtilmedi. Bu bildirim yeni 2.6 yayın paketinin veya tüm güç tasarrufu senaryolarının cihaz testi yerine geçmez.

# Aethel 2.3.1 — Android sanal cihaz testi

Tarih: 8 Eylül 2026. Paket: com.example.kozmik_pomodoro, sürüm 2.3.1 (6), geliştirme imzalı APK.

## Bulunan ve düzeltilen sorun

2.3 sürümünde Android bitiş bildirimini oluşturuyordu; uygulamanın arka plandaki süre tamamlanma işlemi hemen ardından bildirimi iptal ediyordu. Android kayıtlarında hem oluşturma hem uygulama tarafından kaldırma görüldü. Bu davranış odak ve kısa molada tekrarlandı.

2.3.1 sürümünde arka planda tamamlanan oturumun bildirimi korunuyor. Kullanıcı uygulamaya döndüğünde bildirim temizleniyor. Duraklatma ve sıfırlama için alarm iptali korunuyor.

## Ortam ve yöntem

- Android Studio emülatörü 37.1.11; Pixel 8 profili, Android 17 ARM64, 16 KB bellek sayfaları.
- Bildirim ve kesin alarm izinleri açık. Bu tur izin isteme ekranlarını veya izin reddini sınamıyor.
- Gerçek APK yüklenip Android AlarmManager ve bildirim kayıtları kontrol edildi; bildirimler taklit edilmedi.
- Süre ayarlamak için yalnızca sanal cihazdaki test kayıtları kullanıldı. Odak ve kısa mola 1 dakika; uzun mola 5 dakikalık oturumun son 1 dakikasından devam ettirildi. APK içindeki süre kodu değiştirilmedi.
- Doze, Android’in resmi test yaklaşımındaki zorlanmış derin uyku ile etkinleştirildi. Birleşik PIN testinde güç tasarrufu etkinliği sistem kaydında Enabled=true, cihaz IDLE ve şarja bağlı değil olarak doğrulandı.
- PIN yalnızca sanal cihazda test için oluşturuldu ve test sonunda kaldırıldı. Güç ve ekran ölçüsü değişiklikleri geri alındı.

## Sonuçlar

| Senaryo | Sonuç |
|---|---|
| Odak sürerken ana ekrana geçme | Bildirim kaldı; geri dönüşte kısa mola açıldı; tam 60 saniye odak kaydedildi |
| Ekran kapalı kısa mola | Bildirim kaldı; dönüşte odak ekranı açıldı |
| Uzun molanın son dakikası, zorlanmış Doze | Bildirim ulaştı; dönüşte odak ekranı açıldı |
| PIN’li kilit, Doze ve doğrulanmış güç tasarrufu birlikte | Bildirim kilit ekranında görüldü; mola tamamlandı |
| 320×568 dp dar ekran | Odak ve Atlas açıldı; alt kontroller kaydırmayla erişilebilir |
| 800×1280 dp tablet ölçüsü | Odak ve Atlas açıldı; geniş düzen görüntülendi |

54 otomatik test geçti; kod analizinde sorun yok. Yeni üç test, her oturum türünde arka plan bitişinin bildirimi iptal etmemesini ve uygulamaya dönüşün temizlemesini doğruluyor.

## Sınırlar

Bu sonuçlar tek Android sistem imajında sanal cihaz testidir. Samsung, Xiaomi veya başka üreticilerin özel pil yönetimini, eski Android sürümlerini ve fiziksel cihaz pil tüketimini doğrulamaz. Emülatör sessiz çalıştırıldığı için duyulabilir ses ve titreşim doğrulanmadı. Yeniden başlatma, işletim sisteminin uygulama sürecini sonlandırması, kullanıcı tarafından zorla durdurma ve kesin alarm izni kapalıyken teslim zamanı bu turda sınanmadı. Bildirimin görünür kalması doğrulandı; tüm koşullarda saniyesi saniyesine teslim garantisi değildir.

Kilit ekranı kanıtı: onizlemeler/11-android-kilit-bildirimi.png
Arka plan bildirimi: onizlemeler/12-android-arka-plan-bildirimi.png

Yöntem kaynağı: [Android — Doze ve App Standby testleri](https://developer.android.com/training/monitoring-device-state/doze-standby).
