import 'package:flutter/material.dart';

const privacyText = '''
Cüzdanım, kişisel bütçe ve gelir-gider takibi için Emre Erginler tarafından geliştirilen bir uygulamadır.

Finans kayıtlarınız (tutar, kategori, açıklama, tarih ve bütçe) uygulamanın cihazdaki özel depolama alanında saklanır. Uygulama bir kullanıcı hesabı açmanızı istemez; banka hesabınıza bağlanmaz. Bu sürümde uygulama geliştiricisine finans kayıtlarını gönderen bir sunucu, reklam veya analiz sistemi bulunmaz.

Sesli harcama girişi isteğe bağlıdır. Mikrofon izni yalnızca bu özelliği kullanmak istediğinizde istenir. Cihazın konuşma tanıma hizmeti, cihaz ve ayarlarına göre sesi işlemek için ağ bağlantısı ve kendi hizmet sağlayıcısını kullanabilir. Uygulama ses kaydı dosyası saklamaz; tanınan metin ve tutar, onaylayıp kaydettiğinizde harcama kaydı olarak cihazda kalır. İzin vermeden elle harcama girebilirsiniz.

Bir kaydı ilgili silme düğmesiyle kaldırabilirsiniz. Tüm yerel verileri silmek için Android Ayarlar > Uygulamalar > Cüzdanım > Depolama > Verileri temizle seçeneğini kullanabilirsiniz. Bu işlem geri alınamaz. Uygulama verilerinizin Android bulut yedeğine alınması kapatılmıştır; cihazdan cihaza aktarım davranışı Android sürümü ve üreticisine bağlı olabilir.

Bu açıklama Premium içermeyen sürüm için geçerlidir. Premium veya yeni veri işleme özellikleri yayımlanmadan önce güncellenir.
''';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gizlilik Politikası')),
    body: const SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: SelectableText(
        privacyText,
        style: TextStyle(fontSize: 15, height: 1.5),
      ),
    ),
  );
}
