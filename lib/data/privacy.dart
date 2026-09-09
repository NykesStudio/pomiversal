// Shared policy text for the app and public policy document.
const privacySections = <List<String>>[
  [
    "Geliştirici ve kapsam",
    "Developer and scope",
    "POMİVERSAL, NykesStudio tarafından sunulan bir odak ve mola zamanlayıcısıdır. Bu politika 2.6 sürümünü kapsar. İletişim: senpaishouko@gmail.com. Son güncelleme: 9 Eylül 2026.",
    "POMİVERSAL is a focus and break timer provided by NykesStudio. This policy covers version 2.6. Contact: senpaishouko@gmail.com. Last updated: 9 September 2026.",
  ],
  [
    "Telefonunda tutulan kayıtlar",
    "Records on your device",
    "Odak süreleri, oturum geçmişi, günlük toplamlar, keşif ilerlemesi, rozetler, sayaç durumu ve dil/bildirim tercihleri telefonunun uygulamaya ayrılmış yerel alanında tutulur. Bunlar sayacı sürdürmek, istatistiklerini göstermek ve tercihlerini hatırlamak için kullanılır.",
    "Focus time, session history, daily totals, exploration progress, badges, timer state and language/notification preferences are stored in the app’s local storage on your phone. They are used to resume your timer, show your statistics and remember your choices.",
  ],
  [
    "Toplama ve paylaşım",
    "Collection and sharing",
    "Uygulama bu kayıtları NykesStudio’ya veya üçüncü taraflara göndermez. Hesap açılması gerekmez. Reklam, uygulama içi satın alma, analiz veya takip SDK’sı yoktur. Yayın sürümü internet izni istemez; çeviriler ve görseller uygulamanın içindedir.",
    "The app does not send these records to NykesStudio or third parties. No account is required. There are no ads, in-app purchases, analytics or tracking SDKs. The release app does not request internet permission; translations and artwork are bundled locally.",
  ],
  [
    "Bildirim izinleri",
    "Notification permissions",
    "İsteğe bağlı bildirimler Android’in yerel bildirim sistemiyle oluşturulur. Bildirim ve kesin alarm izinleri oturum sonunda zamanında haber vermek için kullanılır. İzinleri reddedebilir veya Android ayarlarından kapatabilirsin. Kesin alarm izni yoksa bildirim gecikebilir. Yeniden başlatma alıcısı, Android’in izin verdiği ölçüde planlanmış bildirimleri yeniden kurar.",
    "Optional alerts use Android’s local notification system. Notification and exact alarm permissions support timely session reminders. You may decline permissions or turn them off in Android settings. Without exact alarm permission, delivery may be delayed. A boot receiver restores scheduled alerts where Android permits it.",
  ],
  [
    "Saklama ve silme",
    "Retention and deletion",
    "Yerel kayıtlar, uygulama verilerini silene veya uygulamayı kaldırana kadar tutulur. Android Ayarlar → Uygulamalar → POMİVERSAL → Depolama → Verileri sil yoluyla silebilirsin; menü isimleri cihazına göre değişebilir. Bu işlem ilerlemeni de siler. NykesStudio bu yerel kayıtlara erişemez ve geri yükleyemez. 2.6 sürümünde uygulama kayıtları için Android bulut yedekleme ve cihaz aktarımı devre dışı bırakılmıştır.",
    "Local records remain until you clear app data or uninstall the app. You can use Android Settings → Apps → POMİVERSAL → Storage → Clear data; menu names may vary. This also removes your progress. NykesStudio cannot access or restore these local records. Android cloud backup and device transfer of app records are disabled in version 2.6.",
  ],
  [
    "Destek e-postaları ve web sitesi",
    "Support emails and website",
    "Bize e-posta gönderirsen e-posta adresin, mesajın ve kendi isteğinle eklediğin bilgiler destek talebini yanıtlamak ve gerekli takibi yapmak için işlenir. Hassas bilgi göndermemeni öneririz. Destek yazışmalarının silinmesini aynı adresten isteyebilirsin. E-posta sağlayıcısı ve bu sayfayı barındıran GitHub kendi gizlilik politikalarına göre teknik veriler işleyebilir; bu, uygulamanın çalışma kayıtlarını onlarla paylaştığı anlamına gelmez.",
    "If you email us, your email address, message and any information you choose to include are used to answer and follow up on your support request. Please avoid sending sensitive information. You may request deletion of support correspondence at the same address. The email provider and GitHub, which hosts this page, may process technical data under their own privacy policies; the app does not share your focus records with them.",
  ],
  [
    "Değişiklikler",
    "Changes",
    "Veri işleme biçimi değişirse bu politika ve ilgili mağaza beyanları güncellenir. Soruların veya gizlilik taleplerin için NykesStudio’ya senpaishouko@gmail.com adresinden ulaşabilirsin.",
    "If data handling changes, this policy and the relevant store declarations will be updated. For questions or privacy requests, contact NykesStudio at senpaishouko@gmail.com.",
  ],
];
