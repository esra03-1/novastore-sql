# NovaStore · E-ticaret veri tabanı

Bir e-ticaret sitesinin kategori, ürün, müşteri ve sipariş kayıtlarını tutan ilişkisel veri tabanı. Microsoft SQL Server üzerinde T-SQL ile hazırlandı.

Software Persona Yazılım Mesleki Gelişim Programı'nın Veri Tabanı ve SQL eğitimi için geliştirdiğim projedir. Müşteri ve sipariş kayıtları örnek veridir.

## Tablo yapısı

![Beş tablonun birincil ve yabancı anahtar ilişkileri](er-diyagrami.png)

| Tablo | İçerik | Örnek kayıt |
| --- | --- | ---: |
| `Categories` | Ürün kategorileri | 5 |
| `Products` | Ürün adı, fiyat, stok | 15 |
| `Customers` | Ad, şehir, e-posta (benzersiz) | 6 |
| `Orders` | Müşteri, tarih, toplam tutar | 10 |
| `OrderDetails` | Siparişteki ürünler ve adetleri | 20 |

## Raporlar

- Stoku 20'nin altında olan ürünler
- Müşterilere göre sipariş listesi
- Bir müşterinin aldığı ürünler ve kategorileri (beş tablolu `JOIN`)
- Kategori başına ürün sayısı
- Müşteri bazında toplam ciro
- Siparişlerin üzerinden geçen gün sayısı

Müşteri, tarih, ürün ve adet bilgilerini `vw_SiparisOzet` görünümü tek sorguda getirir. Betiğin sonunda tam yedek alan `BACKUP DATABASE` komutu da bulunur.

## Çalıştırma

1. [NovaStore.sql](NovaStore.sql) dosyasını SQL Server Management Studio'da açın.
2. Yedek adımı için SQL Server'ın çalıştığı bilgisayarda `C:\Yedek\` klasörünü oluşturun ve SQL Server hizmet hesabına yazma izni verin. Yedek almayacaksanız son komutu çıkarın.
3. Betiği çalıştırın. `NovaStoreDB`, tablolar ve örnek veriler oluşturulur, ardından sorgu sonuçları listelenir.

Betik ilk kurulum içindir. Aynı veri tabanında ikinci kez çalıştırmayın.
