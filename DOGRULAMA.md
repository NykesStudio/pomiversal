# POMİVERSAL 2.6 — yayın kontrolü

9 Eylül 2026 · NykesStudio · com.nykesstudio.pomiversal · 2.6.0+10

- 70 regresyon testi ve iki yeni gizlilik/mağaza görseli testi geçti (72 ayrı test). Küçük ekran ve iki dil kontrolleri dahil.
- Kod analizinde sorun bulunmadı.
- Özel yükleme anahtarıyla imzalı AAB derlendi; bundletool doğrulaması ve imza doğrulaması geçti.
- AAB’den aynı yükleme anahtarıyla imzalı universal APK üretildi. Bu APK Play’e değil, doğrudan cihaz testine yöneliktir.
- Hedef API 36, minimum API 24; yayın manifestinde internet izni veya debuggable bayrağı yok.
- AAB PAGE_ALIGNMENT_16K yapılandırması ve içindeki 9 yerel kütüphanenin ELF LOAD hizalamaları doğrulandı.
- Yükleme anahtarı ve parolası kaynak ve mağaza ZIP’lerine dahil edilmedi.
- Türkçe/İngilizce mağaza metinleri, 1080×1920 telefon ekran görüntüleri, 1024×500 JPEG tanıtım görselleri ve 512×512 simge hazırlandı.
- Gizlilik/destek metni uygulamanın içinde çevrimdışı okunur; güncel web HTML’i teslim edildi. GitHub’da kullanıcı yüklemesi bekleniyor.

## Henüz tamamlanmayan dış adımlar

Google Play geliştirici hesabı, hesap/cihaz doğrulaması, güncel gizlilik dosyasının GitHub’a yüklenmesi, Play Console beyanları, dahili/kapalı test ve mağaza incelemesi. Yeni kişisel hesapta gerekli test süreci ayrıca yürütülmeli. Uygulama yayımlanmadı.

Samsung A36’daki olumlu sonuç kullanıcı bildirimidir ve önceki denemeye aittir. Yeni yayın APK’sı fiziksel cihazda/emülatörde yeniden çalıştırılmadı. Bildirim ses/pil/OEM davranışı için kapalı testte tekrar deneme gerekir.

Android yükleme anahtarları kendinden imzalı sertifika kullanır; JAR doğrulamasındaki sertifika zinciri/zaman damgası uyarıları bu biçimde beklenir. Gerçek Play kabulü, Play Console yüklemesi ve incelemesiyle doğrulanacaktır.


## Önceki sürümler

# POMİVERSAL 2.5 — Türkçe / English

9 Eylül 2026: 70 otomatik test geçti. Kod analizinde sorun bulunmadı. Android 2.5.0 (sürüm kodu 9) geliştirme APK’sı derlendi ve imzası doğrulandı.

- Telefon dili Türkçe/İngilizce seçimi, desteklenmeyen dilde İngilizceye geçiş ve açık dil tercihi doğrulandı.
- Eski kayıtlarda dil alanı yoksa Telefon dili seçilir; kaydedilmiş dil yeniden yüklenir.
- Gerçek ayarlar ekranından İngilizce seçilip kaydedildi; çalışan sayaç bitişi, planlanan bildirim zamanı ve toplam odak korundu.
- 30 Atlas girdisi ve Dünya için İngilizce içerik ile 12 farklı İngilizce mola cümlesi kontrol edildi.
- Android bildirim eklentisinin platform kanalına ilettiği başlık ve metin Türkçe/İngilizce olarak doğrulandı. Bu, fiziksel cihazda bildirimin teslim edildiği testi değildir.
- İngilizce odak, mola, Atlas ayrıntısı, günlük ve ayarlar 390×844 ve iki kat yazı ölçeğinde 320×568 boyutlarında kontrol edildi. Mola eylemleri dar ekranda satıra sığmadığında alt satıra geçer.
- Gerçek Flutter önizlemeleri üretildi; İngilizce odak, mola ve ayarlar görsel olarak incelendi.
- Önceki sayaç, kayıt aktarımı, ilerleme ve arka plan bildirim regresyonları geçti.

Bu yeni sürüm fiziksel Android cihazda veya emülatörde yeniden çalıştırılmadı. Önceki sürümlerin cihaz testi sonuçları aşağıda tarihsel olarak korunuyor.

# POMİVERSAL 2.4.1 — ad güncellemesi

Android etiketi, ana ekran, uygulama başlığı ve lisanslar adı güncellendi. 8 ekran testi geçti; küçük, yatay ve büyük ekran kontrolleri dahil. Önizleme görsel olarak kontrol edildi ve Android APK derlendi. İngilizce dil desteği henüz eklenmedi.

# Güncel: Aethel 2.4 (2.4.0+7)

9 Eylül 2026: 62 mevcut/ilerleme testi ve yeni hedef ekranının 2 testi geçti (toplam 64). Kod analizinde sorun bulunmadı. Android geliştirme APK’sı son değişikliklerle başarıyla derlendi.

- Beş kısa oturum ile aynı süreli tek uzun oturum aynı koordinatı açıyor.
- Bir dakikalık ve kısmi çalışmalar birikiyor; ara verilen günler toplamı azaltmıyor.
- Eski kayıt aktarımı açık koordinatları koruyor, gerçek odak süresini artırmıyor ve yeniden açılışta ek kredi üretmiyor.
- Haftalık hedefler takvim haftalarına göre hesaplanıyor; kazanılan rozetler sonraki haftalarda ve yeniden yüklemede kalıyor.
- Oturum sırasında açılan koordinat mevcut hedefi değiştirmiyor.
- 30 koordinat sonrası hedefler kalıcı süreye dayanıyor.
- Rozetleri açma, hedeflere kaydırma ve 320×568 boyutta iki kat yazı ölçeği kontrolleri geçti.
- Yazı tipleri yüklenerek gerçek Flutter önizlemeleri üretildi ve hedef/Dünya ekranları görsel olarak kontrol edildi.

2.4 APK’sı fiziksel telefonda veya Android emülatöründe yeniden çalıştırılmadı. Aşağıdaki 2.3.1 cihaz testleri önceki pakete aittir; arka plan bildirim davranışı için otomatik regresyon testleri bu sürümde de geçti.

# Önceki sürüm: 2.3.1

54 otomatik test ve dört Android sanal cihaz senaryosu tamamlandı. Ayrıntılar ANDROID_TEST_RAPORU.md dosyasında. Aşağıdaki bölümler önceki sürümlerin tarihsel doğrulama kayıtlarıdır.

# Aethel 2.3 doğrulaması

51 test geçti. Android 2.3.0 (sürüm kodu 5) geliştirme paketi başarıyla derlendi.

- Keşfe varış tercihlerinin eski kayıtlarla uyumu ve yeni kayıtlarda korunması test edildi.
- Kapalı ve 1,8 saniyelik gösteri gerçek widget akışında doğrulandı.
- Aktif odakta günlük kartın gizlenmesi doğrulandı.
- Kişisel haftalık özet yıl sınırını geçen takvim haftasında test edildi.
- Atlas önizlemesinin kilit açmaması ve devam eden sayacı değiştirmemesi test edildi.
- Dar/geniş ekranlar, büyük yazılar ve gerçek Flutter önizlemeleri kontrol edildi.
- Kod analizinde sorun bulunmadı.
- Fiziksel Android cihaz performansı ve pil tüketimi bu ortamda ölçülmedi.

## Önceki doğrulamalar

# Aethel 2.2 doğrulaması

- 47 testin tamamı geçti; kod analizinde sorun bulunmadı.
- Kısa ve uzun molalarda Dünya, tamamlanan keşfin adı ve doğru mola süresi doğrulandı.
- Motivasyon cümlesinin yeniden yüklemede ve sayaç ilerlerken sabit kalması, sonraki molada değişmesi doğrulandı.
- Mola bitiminde sıradaki keşfe dönüş ve yatay ekran düzeni kontrol edildi.
- Yeni sürüm bu ortamda fiziksel Android cihazda denenmedi. Kullanıcı 2.1 sürümünde sayaç, simge ve animasyonların iyi çalıştığını bildirdi.

## Önceki sürümün doğrulaması

# Aethel 2.1 doğrulaması

## Yeniden üretilen hata

Başlangıcı mikrosaniye içeren bir odak oturumunda, 1.000.101 mikrosaniye aralıklı çağrılarla önceki sayaç kodu çalıştırıldı. 60 saniyelik oturum, 70 saniye sonra hâlâ odak modundaydı ve 6 milisaniye kalmıştı. Ekrandaki yuvarlama bunu 00:01 gösteriyordu.

Düzeltme sonrası aynı çağrılar oturumu tamamlıyor ve kısa mola moduna geçiyor. Bitiş kararı artık yuvarlanmış süre parçalarının toplamına bağlı değil.

## Sonuç

- 45 testin tamamı geçti.
- Flutter kod analizinde sorun bulunmadı.
- Android APK 2.1.0 (sürüm kodu 3) başarıyla derlendi.
- APK arşiv bütünlüğü ve geliştirme imzası doğrulandı.
- Font lisansları ile eski/uyarlanabilir/temalı Satürn simge kaynaklarının APK içinde bulunduğu doğrulandı.

## Kontroller

- Kod analizi.
- Önceki sayaç, kayıt aktarımı, erişilebilirlik ve ekran düzeni testleri.
- Üç mod için kesirli zamanlayıcı çağrıları; 25 dakikalık oturumda rastgele gecikmeler; eski takılmış kaydın kurtarılması; mikrosaniyeli gece yarısı sınırı.
- Flutter test motorunda, elle `tick` çağırmadan, gerçek periyodik zamanlayıcıyla odak/kısa mola/uzun mola tamamlanması.
- Gösterinin sonlanması, atlanması, tekrarlanmaması, hareket azaltma tercihi ve mola sonrası yeni gezegen tanıtımı.
- Dünya dahil cisim çizimleri ve Satürn simge üretimi.
- Gerçek Flutter ekranlarından önizlemeler.

Android emülatörü açılışta çöktüğü için bu sonuçlar Android cihaz testi olarak sunulmuyor. Bildirim teslimi ve cihaz performansı ayrıca denenmelidir.
