# NGINX Güvenli Ters Proxy Sunucusu

Kali Linux üzerinde NGINX kullanılarak geliştirilen, iki bağımsız yerel web servisine güvenli ve merkezi erişim sağlayan ters proxy sunucusu projesi.

## Projenin Amacı

Bu projenin amacı, iki farklı yerel web servisine tek bir giriş noktası üzerinden erişim sağlamak, erişimi merkezi olarak yönetmek ve çeşitli güvenlik mekanizmalarıyla korumaktır.

Proje kapsamında ağ güvenliği, Linux sistem yönetimi, sunucu yapılandırması, şifreleme, kimlik doğrulama ve otomasyon konuları uygulamalı olarak ele alınmıştır.

## Sistem Mimarisi

```text
                   İstemci
                      |
                 HTTP :80
                      |
              HTTPS Yönlendirmesi
                      |
                 HTTPS :443
                      |
              NGINX Ters Proxy
                      |
         +------------+------------+
         |                         |
     /servis1/                 /servis2/
         |                         |
   127.0.0.1:8081           127.0.0.1:8082
    Web Servisi 1            Web Servisi 2
```

İstemci ile NGINX arasındaki iletişim TLS ile şifrelenmektedir. NGINX ile arka uç servisleri arasındaki iletişim yerel ağ arayüzü üzerinden HTTP protokolüyle gerçekleştirilmektedir.

## Projenin Özellikleri

- Merkezi ters proxy yapılandırması
- İki bağımsız yerel web servisi
- Arka uç servislerinin ağdan izolasyonu
- HTTP isteklerinin HTTPS protokolüne yönlendirilmesi
- TLS 1.2 ve TLS 1.3 desteği
- RSA 2048 bit kendinden imzalı SSL sertifikası
- Kullanıcı adı ve parola ile kimlik doğrulama
- Bcrypt parola özetleme algoritması
- IP adresi tabanlı erişim kontrolü
- İstek sınırlandırma (Rate Limiting)
- HTTP güvenlik başlıkları (Security Headers)
- Kimlik bilgilerinin arka uç servislerine aktarılmasının engellenmesi
- Özel HTTP hata sayfaları
- Erişim ve hata kayıtlarının tutulması
- Bash ile kurulum ve test otomasyonu

## Kullanılan Teknolojiler

| Teknoloji | Kullanım amacı |
|---|---|
| Kali Linux | İşletim sistemi |
| NGINX | Ters proxy sunucusu |
| Python 3 | Yerel web servisleri |
| OpenSSL | SSL/TLS sertifikası oluşturma |
| Apache2-utils | Kimlik doğrulama |
| Bash | Kurulum ve test otomasyonu |
| cURL | HTTP ve HTTPS doğrulama |
| Nmap | Port ve TLS güvenlik analizi |
| Wireshark | Ağ trafiği analiz aracı |
| Git | Sürüm kontrolü |

## Güvenlik Mekanizmaları

### Arka Uç Servislerinin İzolasyonu

Web servisleri yalnızca 127.0.0.1 adresinde, 8081 ve 8082 numaralı portlarda çalışmaktadır. Ağ IP adresi üzerinden bu servislere doğrudan erişilememektedir.

### SSL/TLS Şifreleme

İstemci ile ters proxy sunucusu arasındaki bağlantı HTTPS üzerinden gerçekleştirilmektedir. TLS 1.2 ve TLS 1.3 protokolleri desteklenmektedir.

### Kimlik Doğrulama

NGINX üzerinde HTTP Basic Authentication kullanılmaktadır. Geçerli kullanıcı adı ve parola olmadan web servislerine erişilememektedir.

### IP Tabanlı Erişim Kontrolü

Web servislerine yalnızca izin verilen IP adreslerinden erişilebilmesi için IP Whitelisting yapılandırması uygulanmıştır.

### İstek Sınırlandırma

Bir IP adresinden gelen istekler saniyede ortalama 5 istek ile sınırlandırılmıştır. Kısa süreli 10 ek isteğe izin verilmekte, sınır aşıldığında HTTP 429 durum kodu döndürülmektedir.

### HTTP Güvenlik Başlıkları

- X-Frame-Options
- X-Content-Type-Options
- Referrer-Policy
- Permissions-Policy
- Content-Security-Policy

### Özel Hata Sayfaları

| Durum kodu | Açıklama |
|---|---|
| 401 | Kimlik doğrulama gerekli |
| 403 | Erişim yasak |
| 404 | Sayfa bulunamadı |
| 429 | Çok fazla istek |
| 502 | Arka uç sunucusuna erişilemiyor |

## Kurulum

Proje, Kali Linux ve Debian tabanlı Linux laboratuvar ortamları için hazırlanmıştır.

Depoyu klonladıktan sonra proje dizininde aşağıdaki komutlar çalıştırılır:

```bash
chmod +x scripts/*.sh
sudo ./scripts/install.sh
./scripts/start-services.sh
```

Kurulum sırasında gerekli paketler yüklenir, SSL sertifikası oluşturulur, kimlik doğrulama yapılandırılır ve NGINX ayarları uygulanır.

Kurulum scripti mevcut NGINX yapılandırmasını değiştirdiği için ayrı bir sanal makine veya laboratuvar ortamında kullanılması önerilir.

## Web Servislerine Erişim

- Web Servisi 1: https://127.0.0.1/servis1/
- Web Servisi 2: https://127.0.0.1/servis2/

Varsayılan kullanıcı adı: `proxyadmin`

Parola kurulum sırasında kullanıcı tarafından belirlenmektedir.

## Otomatik Testler

Test scriptini çalıştırmak için:

```bash
./scripts/test.sh
```

### Test Sonuçları

| Test | HTTP kodu | Sonuç |
|---|---|---|
| HTTP üzerinden HTTPS yönlendirmesi | 301 | Başarılı |
| Servis 1 şifresiz erişim | 401 | Başarılı |
| Servis 2 şifresiz erişim | 401 | Başarılı |
| Yanlış parola ile erişim | 401 | Başarılı |
| Tanımsız sayfaya erişim | 404 | Başarılı |
| Servis 1 doğru parola ile erişim | 200 | Başarılı |
| Servis 2 doğru parola ile erişim | 200 | Başarılı |

- Toplam test sayısı: 7
- Başarılı test: 7
- Başarısız test: 0
- Başarı oranı: %100

## Nmap Güvenlik Analizi

Yerel IP adresi ve ağ IP adresi üzerinden gerçekleştirilen port taramalarının sonuçları:

| Port | Yerel IP | Ağ IP adresi |
|---|---|---|
| 80 | Açık | Açık |
| 443 | Açık | Açık |
| 8081 | Açık | Kapalı |
| 8082 | Açık | Kapalı |

Test sonucunda arka uç servislerinin ağ IP adresi üzerinden doğrudan erişilebilir olmadığı doğrulanmıştır.

TLS analizinde TLS 1.2 ve TLS 1.3 desteği doğrulanmış, Nmap şifreleme algoritması değerlendirmesinde A derecesi elde edilmiştir.

İstek sınırlandırma testinde HTTP 429 yanıtı alınarak mekanizmanın çalıştığı doğrulanmıştır.

## Otomasyon Scriptleri

| Script | Görevi |
|---|---|
| install.sh | Otomatik kurulum ve yapılandırma |
| generate-ssl.sh | SSL sertifikası oluşturma |
| generate-errors.sh | Özel hata sayfalarını oluşturma |
| start-services.sh | Web servislerini başlatma |
| stop-services.sh | Web servislerini durdurma |
| test.sh | Otomatik HTTP doğrulama testleri |

## Proje Dizin Yapısı

```text
secure-nginx-reverse-proxy/
├── nginx/
│   ├── reverse-proxy.conf
│   └── rate-limit.conf
├── servis1/
│   └── index.html
├── servis2/
│   └── index.html
├── errors/
├── scripts/
├── screenshots/
├── docs/
├── .gitignore
└── README.md
```

## Güvenlik ve Kullanım Sınırlamaları

SSL özel anahtarları, parola dosyaları, sistem kayıtları ve ham ağ trafiği kayıtları güvenlik nedeniyle GitHub deposuna dahil edilmemektedir.

Proje eğitim ve laboratuvar amacıyla geliştirilmiştir. Kendinden imzalı sertifika ve Python HTTP sunucuları kullanıldığından doğrudan üretim ortamında kullanılması önerilmemektedir.

Otomatik testler HTTP durum kodlarını doğrulamaktadır. IP erişim kontrolü, güvenlik başlıkları, özel hata sayfalarının içeriği ve paket seviyesindeki ağ analizi için ek manuel doğrulamalar gerekmektedir. Temiz bir sistemde otomatik kurulum ayrıca test edilmelidir.

## Kazanılan Yetkinlikler

- Linux sistem yönetimi
- NGINX sunucu yapılandırması
- Ters proxy mimarisi
- Ağ ve sunucu güvenliği
- SSL/TLS sertifika yönetimi
- Kimlik doğrulama ve erişim kontrolü
- Port ve protokol analizi
- Bash script geliştirme
- Otomatik sistem doğrulama
- Git ve GitHub kullanımı

## Geliştirici

**Omer İlteriş Kaan Ergün**


---

## Proje Ekran Görüntüleri ve Test Sonuçları

### 1. Port Dinleme ve Servis İzolasyonu

NGINX ve Python web servislerinin dinlediği portlar
ss komutu kullanılarak incelenmiştir.

- 80: HTTP
- 443: HTTPS
- 8081: Backend Servis 1
- 8082: Backend Servis 2

Backend servisleri yalnızca localhost üzerinden
erişilebilir şekilde yapılandırılmıştır.

![Port Dinleme](screenshots/01-port-dinleme.png)

### 2. Ters Proxy Üzerinden Servislere Erişim

İki bağımsız Python web servisine NGINX üzerinden
tek giriş noktası kullanılarak erişim sağlanmıştır.

#### Web Servisi 1

![Servis 1](screenshots/02-ters-proxy-servis1.png)

#### Web Servisi 2

![Servis 2](screenshots/03-ters-proxy-servis2.png)

### 3. HTTP - HTTPS Yönlendirmesi

HTTP isteklerinin 301 Moved Permanently durum
koduyla HTTPS protokolüne yönlendirildiği
doğrulanmıştır.

![HTTPS Yönlendirme](screenshots/04-https-yonlendirme.png)

### 4. Kullanıcı Kimlik Doğrulaması

HTTP Basic Authentication kullanılarak web
servislerine yetkisiz erişim engellenmiştir.

#### Kimlik Doğrulama Ekranı

![Kimlik Doğrulama](screenshots/07-kimlik-dogrulama-ekrani.png)

#### Yetkili Servis 1 Erişimi

![Servis 1 Doğrulama](screenshots/05-kimlik-dogrulama-servis1.png)

#### Yetkili Servis 2 Erişimi

![Servis 2 Doğrulama](screenshots/06-kimlik-dogrulama-servis2.png)

### 5. IP Tabanlı Erişim Kontrolü

İzin verilmeyen IP adresinden gerçekleştirilen
erişim isteği HTTP 403 Forbidden durum koduyla
engellenmiştir.

![IP Erişim Kontrolü](screenshots/08-ip-erisim-kontrolu.png)

### 6. HTTP Güvenlik Başlıkları

HTTP yanıtlarında güvenlik başlıklarının
uygulanması incelenmiştir.

- X-Frame-Options
- X-Content-Type-Options
- Referrer-Policy
- Permissions-Policy
- Content-Security-Policy

![Güvenlik Başlıkları](screenshots/09-guvenlik-basliklari.png)

### 7. Nmap Port Tarama ve Ağ İzolasyonu

#### Localhost Port Taraması

Yerel sistem üzerinde gerçekleştirilen Nmap
taramasında NGINX ve backend servislerinin
dinlediği portlar tespit edilmiştir.

![Localhost Taraması](screenshots/10-nmap-localhost.png)

#### Ağ IP Adresi Üzerinden Port Taraması

Sistemin ağ IP adresi üzerinden gerçekleştirilen
taramada 80 ve 443 numaralı portların açık,
8081 ve 8082 numaralı backend portlarının ise
erişime kapalı olduğu doğrulanmıştır.

![Ağ İzolasyonu](screenshots/11-nmap-ag-izolasyonu.png)

### 8. TLS Güvenlik Analizi

Nmap ssl-enum-ciphers betiği kullanılarak
desteklenen TLS protokolleri ve şifreleme
algoritmaları incelenmiştir.

- TLS 1.2
- TLS 1.3
- Nmap şifreleme derecesi: A

![TLS Analizi](screenshots/11-tls-guvenlik-analizi.png)

### 9. SSL Sertifika Analizi

Laboratuvar ortamı için kendinden imzalı
(Self-Signed) SSL sertifikası oluşturulmuştur.

- RSA 2048 bit
- SHA-256 imza algoritması
- Subject Alternative Name (SAN)

![SSL Sertifikası](screenshots/12-ssl-sertifika-analizi.png)

### 10. Wireshark HTTPS Trafik Analizi

İstemci ile NGINX arasındaki ağ trafiği
Wireshark kullanılarak incelenmiştir.

TLS 1.3 bağlantısı ve şifrelenmiş uygulama
verileri gözlemlenmiştir.

![HTTPS Trafiği](screenshots/13-wireshark-https-trafigi.png)

### 11. TCP Stream ve TLS Sonlandırma Analizi

NGINX üzerinde gerçekleştirilen TLS sonlandırma
işleminin ardından yerel backend servisine
iletilen HTTP trafiği Wireshark Follow TCP Stream
özelliğiyle incelenmiştir.

Aşağıdaki ters proxy başlıkları doğrulanmıştır:

- X-Real-IP
- X-Forwarded-For
- X-Forwarded-Proto

![TCP Stream](screenshots/14-wireshark-tcp-stream.png)

### 12. Otomatik Güvenlik Testleri

Bash ile geliştirilen otomatik test betiği
kullanılarak aşağıdaki kontroller gerçekleştirilmiştir.

| Test | HTTP Durum Kodu | Sonuç |
|---|---|---|
| HTTP - HTTPS yönlendirmesi | 301 | PASS |
| Yetkisiz Servis 1 erişimi | 401 | PASS |
| Yetkisiz Servis 2 erişimi | 401 | PASS |
| Hatalı parola kontrolü | 401 | PASS |
| Olmayan sayfaya erişim | 404 | PASS |
| Yetkili Servis 1 erişimi | 200 | PASS |
| Yetkili Servis 2 erişimi | 200 | PASS |

- **Toplam test:** 7
- **Başarılı test:** 7
- **Başarısız test:** 0
- **Başarı oranı:** %100

![Otomatik Test Sonuçları](screenshots/15-otomatik-test-sonuclari.png)

---

## Güvenlik Notu

Bu proje eğitim ve siber güvenlik laboratuvarı
amacıyla geliştirilmiştir.

TLS sonlandırma NGINX üzerinde gerçekleştirilmektedir.
NGINX ile backend servisleri arasındaki iletişim
yerel ağ arayüzü üzerinden HTTP ile sağlanmaktadır.

Üretim ortamında güvenilir bir sertifika otoritesi,
güncel TLS şifreleme politikaları, güvenlik duvarı
kuralları ve ek güvenlik önlemleri kullanılmalıdır.

---




