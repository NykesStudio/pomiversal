# Yayın hazırlığı: 2.6.0+10

Geliştirici: NykesStudio · Destek: senpaishouko@gmail.com
Gizlilik: https://nykesstudio.github.io/privacy-policy.html

Bu sürüm ücretsiz, reklamsız ve uygulama içi satın alma olmadan hazırlandı. Uygulama içinde Türkçe/İngilizce gizlilik ve destek metni var. Yayın paketinde internet izni yok. Yerel kayıtların Android yedek/cihaz aktarımı kapalıdır; uygulamayı kaldırmak kayıtları silebilir.

Paket kimliği com.nykesstudio.pomiversal olarak değiştirildi. Önceki deneme uygulamasından ayrı kurulur; eski kayıtlar otomatik taşınmaz. Film referanslı Gargantua durağı, özgün Eşik / Threshold durağına dönüştürüldü. Bu değişiklik marka/hak uygunluğuna dair hukuki garanti değildir.

Yayın imzası artık geliştirme anahtarına düşmez: android/key.properties veya POMIVERSAL_SIGNING_PROPERTIES ile özel yükleme anahtarı verilmelidir. Eksikse release derlemesi durur. Örnek dosya android/key.properties.example içindedir. Anahtarlar kaynak ZIP’inde bulunmaz.

Kullanıcı Samsung A36 üzerinde önceki deneme sürümünün iyi çalıştığını bildirdi. Yeni imzalı paketin test edilmesi ayrıca gerekir.

Mağaza açıklamaları, görseller, politika HTML’i ve Play Console adımları ayrı Play-Store-hazirlik paketindedir. Google hesabı, kimlik doğrulaması, gerekli kapalı test ve mağaza incelemesi tamamlanmadan yayın yapılmış sayılmaz.

---

# POMİVERSAL 2.6 — NykesStudio / Play hazırlığı

Bu sürüm Android için hazırlanmıştır. Kaynak ZIP'i Android projesini, testleri ve ekran önizlemelerini içerir. iOS geliştirme ve yayın hazırlığı bu sürümün kapsamına alınmadı.

## Denemek için

`POMIVERSAL-2.5-Android-deneme.apk` Android geliştirme paketidir. Uygulama kimliği önceki sürümle aynı ve sürüm numarası daha yüksektir. Aynı geliştirme imzasıyla kurulmuş 2.0 sürümünü kaldırmadan güncellenebilir. Uygulamayı kaldırmak yerel kayıtları silebilir.

Android Studio'da bu klasörü açarak da çalıştırabilirsin:

```sh
flutter pub get
flutter run
```

Flutter 3.47.2 / Dart 3.13.2 veya daha yenisi gerekir. Sadece `main.dart` değil, tüm proje dosyaları birlikte kullanılmalıdır.

## 2.5: Türkçe ve İngilizce

- Tek uygulamada iki dil bulunur. Varsayılan “Telefon dili”: Türkçe telefonlarda Türkçe, diğer dillerde İngilizce kullanılır.
- Ayarlar → Dil / Language → Telefon dili / Türkçe / English → Ayarları kaydet. Seçim yeniden açılışta korunur. Eski kayıtlarda dil tercihi yoksa Telefon dili kullanılır.
- Ana ekran, Atlas’taki 30 cisim ve Dünya, bilgi/kurgu etiketleri, 12 mola cümlesi, günlük, haftalık hedefler, ayarlar ve bildirimler çevrildi. Yazı tipi lisanslarının orijinal metinleri korunur.
- Dil değişimi aktif oturumun bitiş saatini ve keşif ilerlemesini değiştirmez. Bekleyen oturum bildirimi yeni dille yeniden ayarlanır.
- Çeviriler uygulama içinde bulunur; internet veya çeviri servisi gerekmez.
- İngilizce mola düğmeleri dar ekranlarda gerektiğinde alt satıra geçer.
- İngilizce Flutter önizlemeleri: onizlemeler/14-english-focus.png ile 18-english-break.png arası.
- Mağaza sayfasının İngilizce açıklamaları ve ülke dağıtım ayarları bu kod güncellemesinden ayrı yayın adımlarıdır.

## 2.4.1: Yeni ad

Uygulamanın Android başlatıcı, ana ekran ve lisanslar bölümündeki adı POMİVERSAL oldu. Eski kayıtlarla uyum için uygulama kimliği ve kayıt anahtarları korundu. Bu sürüm Türkçedir; İngilizce dil desteği henüz eklenmedi. İsim değişikliği marka uygunluğu incelemesinin yerine geçmez.

## 2.4: Kendi ritminde keşif

- Yeni koordinatlar toplam odak süresiyle açılır: her 25 dakika bir adım. Beş adet 5 dakikalık çalışma ile tek bir 25 dakikalık çalışma aynı ilerlemeyi sağlar. Kısmi çalışmaların süresi de birikir; mola süresi sayılmaz.
- İlk koordinat baştan açıktır; 30. koordinat toplam 725 dakikada açılır. Önceden kazanılmış koordinatlar korunur. Bu aktarım gerçek çalışma süresini veya günlük istatistikleri artırmaz.
- Tamamlanan her oturumda emeğin kaydedildiğini belirten bir mesaj gösterilir.
- Günlükte iki haftalık hedef vardır: üç farklı günde en az birer dakika odak ve hafta boyunca toplam 60 dakika odak. Hafta Pazartesi–Pazar aralığıdır. Tamamlanan hedeflerin rozetleri kalıcıdır; yeni hafta yalnızca yeni hedef dönemi başlatır.
- 30 koordinat açıldıktan sonra Yeni Ufuklar bölümünde ilave 120, 300 ve 600 dakikalık süresiz hedefler ve özgün yolculuk notları açılır. Bunlar yeni gök cismi görselleri değil, keşif sonrası kişisel hedeflerdir.
- Ara verilen günler kazanılmış ilerlemeyi silmez. Devam eden oturumun hedefi, bir koordinat açıldığında aniden değişmez.
- Atlas’taki 30 açıklama ve Dünya metni yenilendi. Bilgi notu ile kurgusal yolculuk metni ayrı gösterilir. Kurgu ve araştırılan modeller etiketlenir; uydular, yıldızlar ve kara delikler kendi türleriyle anılır. Kaynaklar: ICERIK_KAYNAKLARI.md.

## 2.3.1 bildirim düzeltmesi

Android sanal telefon testinde bitiş bildiriminin oluşturulduktan hemen sonra uygulama tarafından silindiği bulundu. Arka planda süre tamamlandığında artık Android bildirimi iptal edilmiyor; uygulamaya dönüldüğünde temizleniyor. Duraklatma ve sıfırlama hâlâ bekleyen alarmı iptal ediyor. 54 otomatik test geçti.

## 2.3 görünüm yenilemesi

- Kayalık yüzeylerde ince doku, gaz devlerinde katmanlı akışlar, buzlu cisimlerde yarı saydam yüzeyler eklendi. Dönerken yüzey izlerinin yer değiştirmesine yol açan rastgele sayı sırası düzeltildi.
- Dünya kıyıları piksel hücreleri yerine görünür yarımkürede kesilen vektör şekillerle çiziliyor; bulutlara yumuşak hacim eklendi. Coğrafya sanatsal ve yaklaşık bir temsildir.
- Bütün katı dünyalarda sol üstten gelen ortak ışık ve yumuşak gölge kullanılıyor.
- Aktif odakta günlük kart ve sonraki keşif açıklaması gizleniyor; gezegen, sayaç ve kontroller öne çıkıyor.
- Atlas, Dünya’dan başlayan bağlantılı koordinat rotasına dönüştürüldü. Aktif rota, açık ve kilitli koordinatlar ayrılıyor. İncelemek ilerlemeyi değiştirmiyor.
- Günlükte pazartesiden bugüne tamamlanan keşif, çalışılan gün ve odak dakikasıyla kişisel özet var. Geçmişte kaydı olmayan günler için veri uydurulmaz.
- Ayarlar → Keşfe varış: Kapalı, Kısa (1,8 sn), Sinematik (5,6 sn). Eski kayıtlarda Sinematik korunur; hareket azaltma tercihi ve sistem tercihi önceliklidir.

## 2.2 değişiklikleri

- Kısa ve uzun molalarda Dünya görünür. Tamamlanan keşfin adıyla eve dönüş karşılanır ve ayarlanan dinlenme süresi gösterilir.
- Her yeni molada 12 farklı motivasyon cümlesinden sıradaki gösterilir. Cümle mola sırasında ve uygulama yeniden açıldığında sabit kalır; 12 moladan sonra döngü yinelenir.
- Bildirimler ve düğmeler evde dinlenme konseptine uyarlandı.

## 2.1 değişiklikleri

- **00:01 takılması düzeltildi.** Önceki sürümde her zamanlayıcı çağrısında milisaniyenin altındaki fark kesiliyor, kayıplar birikiyordu. Artık kalan süre mutlak bitiş zamanından hesaplanıyor. Odak, kısa mola ve uzun mola süreleri bitince mod kendiliğinden değişiyor. Sonraki oturum, kullanıcı başlatana kadar bekliyor.
- **Takılmış eski kayıtlar toparlanıyor.** Bitiş zamanı geçmişse kalan artık süre tamamlanıyor ve oturum bir kez kaydediliyor. Son saniye ve gece yarısı toplamları korunuyor.
- **Satürn simgesi eklendi.** Flutter simgesi Android'in eski, uyarlanabilir ve temalı simge biçimlerinde değiştirildi. Mağaza için 512×512 PNG de var. Simge bu proje için kodla çizildi.
- **Gezegen giriş gösterisi eklendi.** Odak ekranında yeni bir cisim ilk kez gösterildiğinde yaklaşık 5,6 saniyelik tam ekran yakınlaşma, dönüş ve normal yerine yerleşme animasyonu oynuyor. Mola tamamlandığında veya “Rotaya dön” seçildiğinde yeni cisim tanıtılıyor. Normal sayaç güncellemeleri gösteriyi tekrarlamıyor. Gösteri atlanabiliyor; hareket azaltma açıksa ve devam eden bir oturuma dönülüyorsa oynatılmıyor.
- **Dünya, Atlas'a “Ana üs” olarak eklendi.** Önceki 30 keşfin sırası değişmedi. Dünya, elle çizilmiş basitleştirilmiş kıta sınırları, mavi okyanuslar, bulutlar ve kutup buzlarıyla çiziliyor. Ayrıntı ekranındaki küre sürüklenerek döndürülebiliyor. NASA veya başka bir kaynaktan alınmış fotoğraf kullanılmadı; coğrafi çizim sanatsal ve yaklaşık bir temsildir.
- **Mola dili yenilendi.** Kısa molada “Zaman genişlemesi”, uzun molada “Derin uzay geçişi” teması kullanılıyor. Gemi saatinin kazandırdığı dakika, o molanın gerçekten ayarlanmış süresinden alınıyor. Odak süresi uzatılmıyor; bu ifade mola için kurgusal anlatımdır. Uygulama içi bitiş mesajları ve bildirim metinleri de aynı konsepte uyarlandı.
- **Yazı tipi lisansları tamamlandı.** Space Grotesk ve Space Mono lisansları artık uygulama varlıkları içinde paketleniyor ve uygulamanın Lisanslar ekranına kaydediliyor.

Önceki sürümde eklenen süre ayarları, uzun mola, günlük hedef, geçmiş, günlere göre odak toplamları ve kazanılmış keşif sistemi korunuyor.

## Kontroller ve önizlemeler

```sh
flutter analyze
flutter test
```

Gerçek Flutter ekranlarından önizleme üretmek için:

```sh
flutter test test/preview_test.dart test/arrival_test.dart --dart-define=GENERATE_PREVIEWS=true
```

Satürn simgelerini yeniden üretmek için:

```sh
flutter test test/icon_test.dart --dart-define=GENERATE_ICONS=true
```

Önizlemeler örnek oturum verileri içerir. Yeni kurulum örnek verileri yüklemez.

## Güncel Android testi

2.3.1 sürümü Android 17 sanal cihazda arka plan, ekran kapalı mola, Doze ve PIN’li kilit + güç tasarrufu koşullarında denendi. Bildirimin erken silinmesi düzeltildi. Ayrıntılar: ANDROID_TEST_RAPORU.md. Fiziksel marka testleri ve ses/pil ölçümü henüz yapılmadı.

## Bildirim ve yayın durumu

Ayarlar → Oturum bitiş bildirimi ile etkinleştirilir. Kesin alarm izni verilmezse Android yaklaşık zamanlı bildirim kullanabilir; telefonun güç yönetimi teslimi geciktirebilir. Bildirim izni kapalı olsa da uygulamanın sayacı tamamlanır.

Kullanıcı önceki sürümde sayaç bitişinin, simgenin ve geçiş animasyonlarının düzeldiğini doğruladı. 2.4 sürümü henüz fiziksel cihazda denenmedi.

İlk denemelerdeki emülatör açılış sorunu giderildi ve 2.3.1 sanal cihaz testleri tamamlandı. 2.4 için otomatik testler ve Flutter ekran kontrolleri yapıldı; önceki sanal cihaz sonuçları bu yeni paketin yeniden cihazda sınandığı anlamına gelmez. Gerçek cihazda ses, pil tüketimi ve yeniden başlatma davranışları ayrıca denenmelidir.

Bu bir Play Store yayın paketi değildir. Proje geliştirme imzasını kullanır. Yayın için sana ait imzalama ayarlarıyla AAB hazırlanması, mağaza bilgileri, gizlilik politikası, veri güvenliği beyanı ve içerik/lisans kontrolünün tamamlanması gerekir. Önceki katalog açıklamaları, film referansları ve Aethel adı için kapsamlı hak/marka incelemesi bu güncellemenin parçası değildir.
