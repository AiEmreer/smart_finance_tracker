# Cüzdanım — Google Play yayına hazırlık

## Sürüm ve Android

- Görünen ad: **Cüzdanım**
- Sürüm: **1.1.1 (3)** — Premium öncesi kategori ve açılış güncellemesi
- Planlanan üretim paket kimliği: `com.emreerginler.cuzdanim`
- Hedef API: en az 36 (Android 16); Flutter'ın varsayılan minimum API seviyesi korunur.
- Play için AAB, cihaz testi için APK üretin.
- Üretim derlemesi debug anahtarıyla imzalanmaz. Üretim yükleme anahtarı ve şifreler geliştiricinin kontrolünde kalmalıdır; repoya eklenmez.

**Eski APK:** Eski paket kimliği `com.example.smart_finance_tracker` idi. Yeni kimlik ayrı uygulama olarak kurulur; eski yerel kayıtları otomatik devralmaz. Eski APK'yı silmeyin veya verilerini temizlemeyin. Özellikle mevcut kayıtlar önemliyse önce eski APK'nın imzasını ve güvenli aktarım yolunu değerlendirin. Gerekirse orijinal imza ile eski paketi hedefleyen geçici bir geçiş derlemesi hazırlanabilir. Bu amaçla Gradle özelliği `cuzdanimApplicationId` kullanılabilir; farklı imza ile eski APK'nın üzerine yazılamaz. Play Console'da daha önce bir paket oluşturulduysa kimliği yayın öncesi kesinleştirin; yayın sonrası değiştirmeyin.

## İmzalama ve derleme

1. Play Console geliştirici hesabında yeni uygulama açmadan önce paket kimliğini onayla. Varsa mevcut uygulamanın upload key'ini kullan.
2. Yeni uygulama ise Flutter'ın [Android yayımlama rehberi](https://docs.flutter.dev/deployment/android) ile sahibi olunan kalıcı upload keystore oluştur, güvenli ve yedekli yerde sakla.
3. `android/key.properties.example` dosyasını `android/key.properties` olarak kopyala ve yalnızca yerelde keystore yolunu/şifrelerini doldur. Anahtar ve şifreleri hiçbir zaman GitHub'a yükleme.
4. `flutter pub get`, `flutter analyze`, `flutter test`.
5. `flutter build appbundle --release`. AAB: `build/app/outputs/bundle/release/app-release.aab`. İmza yoksa Play'e yükleme. `jarsigner -verify -verbose -certs ...` ile kontrol et. Debug ve test için `flutter build apk --debug`.
6. Android 16 dahil farklı sürümlerde gerçek telefon testi yap; küçük ekran, Türkçe ses, mikrofon reddi, kayıt düzenleme/silme, uygulamayı kapatıp açma. [16 KB sayfa boyutu](https://developer.android.com/guide/practices/page-sizes) ve hedef API kontrolü, oluşturulan AAB üzerinde yapılmalı.

## Mağaza metni taslağı

**Başlık:** Cüzdanım

**Kısa açıklama:** Gelir, harcama ve bütçeni takip et. Sesli harcama girişiyle kolayca kaydet.

**Açıklama:**

Cüzdanım, günlük harcamalarını ve gelirlerini tek bir yerde takip etmene yardımcı olur. Aylık bütçeni belirle, net bakiyeni gör ve harcamalarının hangi kategorilere dağıldığını incele.

- Gelir ve gider ekle, düzenle ve sil.
- Aylık kalan bütçeni ve net bakiyeni takip et.
- Kategori grafiğiyle harcamalarını incele.
- Türkçe sesli girişle harcama tutarı ve kategori önerisi al; kaydetmeden önce kontrol et.
- Hesap açmadan kullan. Finans kayıtların cihazdaki uygulama depolama alanında saklanır.

Cüzdanım bir ödeme veya bankacılık hizmeti değildir; kişisel bütçe takibi aracıdır.

**Kategori önerisi:** Finans.
**Uygulama simgesi:** [512 × 512 PNG](play-icon.png).
**Ekran görüntüleri:** [Açılış](previews/01-opening.png), [ana ekran](previews/02-dashboard.png) ve [harcama girişi](previews/03-expense.png), [fatura kategorileri](previews/04-bill-categories.png) Flutter arayüzünden örnek verilerle üretildi; gerçek Android cihaz ekran görüntüsü değildir. Kapalı testte gerçek cihaz ekran görüntülerini doğrula ve nihai Premium sürümle yenile. Mağaza için 1024 × 500 özellik görseli ekle (mevcut taslak: play-feature.png).

## İçerik ve gizlilik kontrolü

- [Gizlilik Politikası taslağı](PRIVACY.md) ve uygulama içindeki eşleşen açıklama. Geliştiricinin onayladığı kamuya açık destek e-posta adresi / gizlilik iletişimi ekle; ardından herkese erişilebilir URL'yi Play Console'a gir. Kişisel e-posta adresi otomatik olarak yayımlanmaz.
- [Veri güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469): Cihazdaki yerel gelir, gider ve bütçe verileri; kullanıcı hesabı, uygulamanın geliştirici sunucusuna gönderim, reklam/analiz yok. İsteğe bağlı sesli giriş cihazın konuşma tanıma hizmetine bağlıdır; audio collection/sharing ve sağlayıcı davranışını gerçek cihazda ve SDK belgelerinde doğrulamadan "veri toplanmıyor" beyanı verme. Premium/Billing eklendiğinde yeniden incele.
- [Finansal özellikler beyanı](https://support.google.com/googleplay/android-developer/answer/13849271): Kişisel bütçe takibi kapsamını doğru seç. Banka bağlantısı, ödeme, yatırım işlemi veya kredi hizmeti sunulmadığını belirt; formu gerçek nihai sürüme göre doldur.
- İçerik derecelendirmesi IARC, hedef kitle, reklamlar, erişim ve diğer zorunlu form alanları uygulamanın nihai davranışına göre tamamlanmalı.
- [İçerik hazırlığı](https://support.google.com/googleplay/android-developer/answer/9859455) ve [hedef API](https://support.google.com/googleplay/android-developer/answer/11926878).

## Yayın / test

Yeni kişisel geliştirici hesapları için [12 test kullanıcısının 14 gün kesintisiz kapalı teste katılması](https://support.google.com/googleplay/android-developer/answer/14151465) gerekebilir. Hesap türü ve Play Console durumu doğrulanmadan üretime açılma tarihi garanti edilemez. Önce iç test, gerekiyorsa kapalı test, sonra üretim erişimi ve inceleme.

29 Aralık için Premium özellikleri, Google Play Billing ürünleri (abonelik/tek seferlik satın alma tercihi, fiyat, geri yükleme), gerçek/iptal/bekleyen işlem testleri ve güncellenmiş gizlilik/veri güvenliği beyanları ayrı olarak tamamlanacak. Bu dosya bir gönderim veya yayımlama onayı değildir.

## 26 Aralık 2026 ilk sürüm (1.1.0) doğrulama sonucu

- Flutter 3.47.9 / Dart 3.13.7: `flutter analyze --no-pub` temiz; 10 otomatik test geçti, ayrıca Flutter önizleme testi çalıştı.
- `flutter build appbundle --release --no-pub` başarılı (50,9 MB, imzasız üretim AAB'si). `bundletool validate` ve ZIP bütünlük kontrolü başarılı.
- Üretim manifesti: `com.emreerginler.cuzdanim`, min API 24, hedef API 36, versionCode 2, versionName 1.1.0. AAB `PAGE_ALIGNMENT_16K`, tüm 12 yerel kütüphanenin ELF LOAD hizası en az 16 KB.
- AAB SHA-256: `7e646684427cf2dcc39d001d6d4c0d4bd16c9a51bcc5a024548d22c80be04e2e`.
- Fiziksel Android cihazda mikrofon/kurulum ve Play Console incelemesi henüz yapılmadı. Premium sonrası yeniden derle, doğrula ve gerçek yükleme anahtarıyla imzala.

## 1.1.1 (3) güncellemesi

- Açılış ekranı 12 saniye görünür; Emre Erginler adı ayrı, büyük ve kalın. Devam et düğmesi süreyi beklemeden geçiş sağlar.
- Kira, elektrik, su, telefon, doğalgaz, internet ve diğer faturalar ayrı; sesli öneri de destekler. Önceden kaydedilen Faturalar verileri korunur.
- Flutter statik analizi temiz, 14 otomatik test başarılı. Arayüz önizlemeleri güncellendi.

- 1.1.1 üretim AAB derlemesi (50,9 MB, imzasız), `bundletool validate`, ZIP kontrolü başarılı. Manifest sürümü 1.1.1+3, min API 24, hedef API 36. `PAGE_ALIGNMENT_16K`; 12 native kütüphanede en düşük LOAD hizası 16 KB. SHA-256: `ef3d912fe896f74a83f89cec09c48961bcb8031a55eb6dfa0e6cd9cf897f4d4a`. Fiziksel cihaz ve Play Console doğrulaması henüz yapılmadı.
