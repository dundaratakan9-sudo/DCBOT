# Tını • Discord müzik botu

**İlk kurulum için ZIP’i ayıkla ve KURULUM.html dosyasını tarayıcıda aç.** Rehber çevrimdışı çalışır. İşaretlediğin adımlar tarayıcında saklanır. Kod düzenlemen, bilgisayarını açık tutman veya yerel bir müzik sunucusu çalıştırman gerekmez.

## Railway ile kurulum

1. [Discord Developer Portal](https://discord.com/developers/applications) üzerinden müzik botuna özel bir uygulama seç. Başka işlevleri olan bir uygulamayı kullanma. Başlangıçta bu uygulamanın global komut listesi Tını’nın komutlarıyla güncellenir. Aynı tokenı kullanan eski işlemleri kapat.
2. Bot → Reset Token ile yeni token üret. Tokenı sohbete, ekran görüntüsüne, GitHub'a veya kod dosyasına koyma. Değeri gizli tut. Interactions Endpoint URL alanını boş bırak. Bot Gateway üzerinden bağlanır.
3. Installation → Guild Install kapsamında `applications.commands` ve `bot` seç. View Channels, Send Messages, Embed Links, Connect ve Speak izinlerini ver. Konu içinde kullanıyorsan Send Messages in Threads iznini de ekle. Sunucuya davet bağlantısını aç. Özel intent ve yönetici izni gerekmiyor.
4. [GitHub](https://github.com/new) üzerinde boş ve özel bir depo aç. Bu klasörün **içeriğini** yükle. Deponun kökünde Dockerfile, railway.json, start.sh, requirements.txt ve **tini/** ile **tests/** klasörleri olmalı.
5. [Railway](https://railway.com/new) → Deploy from GitHub repo üzerinden depoyu seç. Variables bölümünde **DISCORD_TOKEN** adında yeni bir değişken oluştur. Value alanına sadece en yeni bot tokenını yapıştır. Başına Bot ekleme, tırnak kullanma.
6. Servise yeni bir **Volume** ekle ve Mount Path olarak **/data** yaz. Serverless kapalı, replica sayısı 1 olsun. Özel Start Command, domain veya harici veritabanı gerekmiyor. Kaynak kullanımını ve ücretleri hesabında kontrol et.
7. Değişiklikleri dağıt. İlk dağıtım token eklenmeden başladıysa değişkeni ekledikten sonra yeniden dağıt. Deploy Logs içinde **Tını hazır** satırını bekle.
8. Bir ses kanalına gir. Metin kanalından önce `/test`, sonra `/dosya` ve `/cal` dene. Ses testinde dört saniyelik özgün bir melodi çalar. Test de sıraya girer. Hemen denemek için boş bir oturum kullan.

### Servis yapılandırması

| Değişken | Nereden gelir | Kullanımı |
| --- | --- | --- |
| DISCORD_TOKEN | Railway Variables | Tek zorunlu gizli değer |
| PORT | Railway | Hazır olma denetimi, yerel varsayılan 8080 |
| DATA_DIR | Dockerfile | /data olarak ayarlı, değiştirmene gerek yok |

Sağlık kontrolü `GET /health` ile yalnızca Discord bağlantısı hazırsa 200, aksi halde 503 döndürür. İçerik yalnızca hazır bilgisidir. Bu kontrol YouTube veya sesli katılım testi yapmaz. Railway ilk dağıtımda bekler. Kalıcı hata durumunda yapılandırma en çok beş yeniden başlatma ister.

## 26 komut

Discord’da komutu seç, ardından açılan alanları doldur. Yanıtlar kişisel, oynatıcı paneli ve oynatma hataları kanal içinde görünür.

| Komut | İşlev |
| --- | --- |
| /cal | Şarkı adıyla ilk sonucu, YouTube video bağlantısını ya da herkese açık oynatma listesini sıraya ekler. |
| /ara | Beş sonuca kadar seçim menüsü gösterir. Menü 90 saniye açık kalır. |
| /dosya | Discord’a yüklenen, en çok 20 MB boyutundaki MP3’ü ekler. Discord'un daha düşük yükleme sınırı geçerli olabilir. |
| /test | YouTube kullanmadan ses yolunu sınar. |
| /panel | Tek ortak oynatıcı panelini bu yazı kanalına taşır. |
| /sira | Bekleyen parçaları 10’ar gösterir. Sıra numaraları 1’den başlar. |
| /gecmis | Oturumdaki son 20 parçayı gösterir. |
| /duraklat · /devam | Çalmayı duraklatır veya sürdürür. |
| /gec · /geri | Şarkıyı atlar veya önceki parçayı açar. |
| /sar | Saniye, 2:15 veya 1:03:20 biçiminde konuma gider. |
| /ses | Anlık ses düzeyini %0–100 arasında değiştirir. |
| /efekt | Doğal, Bas, Vokal, Gece, Lo-fi veya Salon profilini seçer. |
| /tekrar | Kapalı, Parça veya Sıra moduna geçer. Elle geçilen parçayı tekrarlamaz. |
| /karistir | Bekleyen parçaları karıştırır. |
| /tasi · /sil | Sıra numaralarıyla taşır veya kaldırır. |
| /temizle | Bekleyenleri siler, çalan parçayı korur. |
| /cik | Çalmayı bitirir, sırayı kapatır ve kanaldan çıkar. |
| /favori | Çalan parçayı ekler. Göster, çal ve sil seçenekleri bulunur. Çal seçeneğinde numara boşsa tüm favoriler eklenir. |
| /liste | Listelerim, kaydet, göster, çal ve sil seçenekleri bulunur. Kaydet çalan ve bekleyen YouTube parçalarını içerir. Aynı ada kaydetmek için üzerine yazma seçeneğini aç. |
| /verilerimi_sil | Onay alanına SİL yazarak bu bottaki tüm kişisel listelerini ve favorilerini silersin. |
| /ayar | Sunucuyu Yönet yetkisiyle başlangıç sesini, boşta bekleme süresini ve DJ rolünü yönetir. |
| /durum | Gateway gecikmesi, ses bağlantısı ve çalışma süresini gösterir. |
| /yardim | Komut rehberini açar. |

## Çalışma biçimi

- Her sunucu bağımsız oynatıcı kullanır. Aynı sunucuda aynı anda bir ses kanalında çalışır. Sahne kanalları desteklenmez.
- Varsayılan olarak aynı ses kanalındaki herkes kontrol edebilir. DJ rolü ayarlanınca o rol ve Sunucuyu Yönet yetkisi kontrol sağlar. Diğer dinleyiciler parça ekleyebilir ve kendi listelerini yönetebilir. DJ rolü silinirse sunucu yöneticisi /ayar içinden kısıtlamayı kaldırabilir.
- Başlangıç sesi %65. Sıra boşalınca 180 saniye, kanalda yalnız kalınca 60 saniye, duraklatınca 15 dakika sonra otomatik çıkar. Boş sıra süresi 30–1800 saniye olarak ayarlanabilir.
- Çalanla birlikte 100 parça sınırı vardır. YouTube listelerinin ilk 30 girdisi taranır. Tek video ve liste kimliği birlikteyse sadece video açılır. Tüm liste için youtube.com/playlist?list=… biçimini kullan. Canlı yayınlar ve 3 saatten uzun videolar desteklenmez.
- Eşzamanlı kaynak çözümleme iki işlemle sınırlıdır. Kişi başına aramalar arasında en az dört saniye gerekir. Parça başına akış adresi yeniden alınır. Üç art arda hata kalan sırayı temizler.
- Her kullanıcı en fazla 20 liste ve 100 favori oluşturabilir. Bir listeye 100 parçaya kadar eklenir. Kişisel listeler aynı botun bağlı olduğu sunucularda kullanıcıya aittir.
- Süre göstergesi yaklaşık 25 saniyede bir yenilenir. Sarma ve efekt değişimi ses kaynağını yeniden açar. Kısa bir kesinti normaldir. MP3 eklerinin süre bilgisi gösterilmeyebilir. Discord ekinin bağlantısı zaman aşımına uğrarsa dosyayı yeniden yükle.
- Kalıcı SQLite dosyasına sunucu kimliği ve ayarları, kullanıcı kimliği, kaydedilen YouTube video kimlikleri, süreleri ve başlıkları yazılır. Ses kanalı konuşmaları kaydedilmez. MP3 içerikleri ve geçici akış adresleri kişisel arşive yazılmaz. Oturum, geçmiş ve bekleyen sıra yeniden başlatmada sıfırlanır.
- Yalnızca kullanma ve yayınlama hakkına sahip olduğun içerikleri çal. Kaynak hizmetlerinin koşullarını gözet.

## Sorun giderme

| Belirti | Kontrol |
| --- | --- |
| Discord girişi reddedildi | Bot sekmesinden son tokenı kopyala, Railway değişkenini güncelle ve Deploy uygula. Application ID ve Client Secret geçersizdir. |
| Komut yok | Doğru uygulama, Guild Install, applications.commands ve kullanıcının Uygulama Komutlarını Kullan iznini kontrol et. Discord’u yenile. |
| Ses kanalına giremiyor | Kanal kapasitesini, Connect ve Speak izinlerini, Discord ses bağlantısının gerektirdiği dış ağ trafiğini ve Railway servis loglarını kontrol et. |
| /test var ama YouTube yok | YouTube bulut IP’lerinde 403, 429 veya oturum açma hatası verebilir. Arama veya başlık başarılı olsa bile ses engellenebilir. /dosya ile MP3 kullan. Erişim hatası Discord tokenını yenilemeyi gerektirmez. |
| Kaynak işlemi kapanıyor | Railway bellek grafiğini ve yeniden başlatma kayıtlarını kontrol et. FFmpeg ile Deno kaynak tüketir. |
| Panel silindi | Aynı ses kanalında /panel çalıştır. DJ ayarlıysa yetkili kullanıcı yapmalı. |
| Listeler kayboluyor | Aynı serviste /data yoluna bağlı Volume ve tek replica olduğunu doğrula. Verileri saklamak için diski silme. |

## Bakım ve doğrulama

Python 3.12, discord.py 2.7.1, DAVE, Opus, FFmpeg, Deno ve yt-dlp kullanır. Docker imajı derlenirken testler çalışır. Uygulama, volume dizini hazırlandıktan sonra kısıtlı bir kullanıcıyla çalışır. Docker ortamında kaynak kodu değiştirmeden testi tekrarlamak için aşağıdaki komutlar kullanılabilir.

```sh
docker build -t tini-muzik .
docker run --rm tini-muzik python -m unittest discover -v
```

Testler gerçek FFmpeg ve Opus işlemleri içerir. Discord, sunucu izinleri ve dış medya erişimi için dağıtım sonrası ayrıca canlı test gerekir. YouTube zaman içinde değişebilir. Sürüm güncellemesi gerekirse requirements.txt içindeki yt-dlp sürümünü desteklenen yeni bir sürümle değiştirip tekrar derle.

[Discord kurulumu](https://docs.discord.com/developers/quick-start/getting-started) · [Railway Volume](https://docs.railway.com/volumes) · [Sağlık denetimi](https://docs.railway.com/deployments/healthchecks) · [yt-dlp ve Deno](https://github.com/yt-dlp/yt-dlp/wiki/EJS)
