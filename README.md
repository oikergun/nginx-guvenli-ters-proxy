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
