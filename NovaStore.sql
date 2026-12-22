-- ============================================================================
-- PROJE: NovaStore E-Ticaret Veri Yönetim Sistemi
-- HAZIRLAYAN: Esra Gögebakan
-- VERİ TABANI: NovaStoreDB (Microsoft SQL Server / T-SQL)
-- AÇIKLAMA: Veri tabanı tasarımı (DDL), örnek veri girişi (DML),
--           yönetim rapor sorguları (DQL), View oluşturma ve Backup komutları
--
-- ÇALIŞTIRMA NOTLARI:
--   - Bu betik temiz ilk kurulum içindir; mevcut tablo ve veriler üzerinde
--     tekrar çalıştırılmamalıdır.
--   - Temiz kurulumda VARCHAR alanlardaki Türkçe karakterleri korumak için
--     NovaStoreDB, Turkish_CI_AS collation ile oluşturulur.
--   - Backup adımı için C:\Yedek\ klasörü SQL Server sunucusunda bulunmalı ve
--     SQL Server hizmet hesabının bu klasöre yazma yetkisi olmalıdır.
-- ============================================================================

-- ============================================================================
-- BÖLÜM 1: VERİ TABANI TASARIMI (LOGICAL DESIGN VE DDL)
-- ============================================================================

-- 1. Veri Tabanı Oluşturma
IF DB_ID(N'NovaStoreDB') IS NULL
BEGIN
    CREATE DATABASE NovaStoreDB COLLATE Turkish_CI_AS;
END
GO

USE NovaStoreDB;
GO

-- 2. Tablo Gereksinimleri
-- Not: Foreign Key bağımlılıkları nedeniyle önce ana tablolar (Categories, Customers),
--      ardından bağımlı tablolar (Products, Orders, OrderDetails) oluşturulmuştur.

-- A. Tablo: Categories (Kategoriler) - Ana Tablo
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

-- C. Tablo: Customers (Müşteriler) - Ana Tablo
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(50),
    City VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);

-- B. Tablo: Products (Ürünler) - Categories tablosuna bağlı
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2),
    Stock INT DEFAULT 0,
    CategoryID INT,
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
);

-- D. Tablo: Orders (Siparişler) - Customers tablosuna bağlı
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID)
);

-- E. Tablo: OrderDetails (Sipariş Detayları - Ara Tablo) - Orders ve Products tablolarına bağlı
CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
);


-- ============================================================================
-- BÖLÜM 2: VERİ GİRİŞİ (DML - INSERT)
-- ============================================================================

-- Görev 1: 5 adet Kategori ekleme
INSERT INTO Categories (CategoryName) VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaşam');

-- Görev 2: Her kategoriye ait toplam 15 adet Ürün ekleme
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
-- Elektronik (CategoryID = 1)
('Laptop Pro 15', 32500.00, 8, 1),
('Kablosuz Kulaklık', 1850.00, 25, 1),
('Akıllı Saat', 4200.00, 14, 1),
('Mekanik Klavye', 2100.00, 18, 1),
-- Giyim (CategoryID = 2)
('Kot Ceket', 1450.00, 12, 2),
('Pamuklu Tişört', 350.00, 45, 2),
('Spor Ayakkabı', 2800.00, 9, 2),
-- Kitap (CategoryID = 3)
('SQL ile Veri Tabanı Yönetimi', 280.00, 30, 3),
('Suç ve Ceza', 190.00, 15, 3),
('Algoritma Tasarımı', 340.00, 6, 3),
-- Kozmetik (CategoryID = 4)
('Nemlendirici Yüz Kremi', 420.00, 22, 4),
('Güneş Koruyucu SPF50', 560.00, 11, 4),
-- Ev ve Yaşam (CategoryID = 5)
('Kahve Makinesi', 3600.00, 5, 5),
('Masa Lambası', 750.00, 28, 5),
('Termos Mug 500ml', 480.00, 19, 5);

-- Görev 3: 6 adet Müşteri kaydı oluşturma
INSERT INTO Customers (FullName, City, Email) VALUES
('Ahmet Yılmaz', 'İstanbul', 'ahmet.yilmaz@novastore.com'),
('Ayşe Demir', 'Ankara', 'ayse.demir@novastore.com'),
('Mehmet Kaya', 'İzmir', 'mehmet.kaya@novastore.com'),
('Zeynep Çelik', 'Bursa', 'zeynep.celik@novastore.com'),
('Can Özkan', 'Antalya', 'can.ozkan@novastore.com'),
('Elif Şahin', 'İstanbul', 'elif.sahin@novastore.com');

-- Görev 4: Farklı tarihlerde yapılmış 10 adet Sipariş ekleme
-- Not: Oturum dil/tarih ayarlarından bağımsız çalışması için ISO 8601 (YYYY-MM-DDTHH:mm:ss) biçimi kullanılmıştır.
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-01-12T10:30:00', 34350.00),
(2, '2026-01-18T14:15:00', 2150.00),
(3, '2026-01-25T09:45:00', 900.00),
(1, '2026-02-02T16:20:00', 3880.00),
(4, '2026-02-09T11:05:00', 1400.00),
(5, '2026-02-14T18:40:00', 7000.00),
(2, '2026-02-21T13:10:00', 1980.00),
(6, '2026-03-01T15:55:00', 2480.00),
(3, '2026-03-10T12:00:00', 5160.00),
(4, '2026-03-18T17:30:00', 3220.00);

-- Görev 4 (Devam): Siparişlere ait Sipariş Detayları (OrderDetails) ekleme
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
-- Sipariş 1 (Ahmet Yılmaz: 32500 + 1850 = 34350.00)
(1, 1, 1),
(1, 2, 1),
-- Sipariş 2 (Ayşe Demir: 1450 + 2*350 = 2150.00)
(2, 5, 1),
(2, 6, 2),
-- Sipariş 3 (Mehmet Kaya: 2*280 + 340 = 900.00)
(3, 8, 2),
(3, 10, 1),
-- Sipariş 4 (Ahmet Yılmaz: 280 + 3600 = 3880.00)
(4, 8, 1),
(4, 13, 1),
-- Sipariş 5 (Zeynep Çelik: 2*420 + 560 = 1400.00)
(5, 11, 2),
(5, 12, 1),
-- Sipariş 6 (Can Özkan: 4200 + 2800 = 7000.00)
(6, 3, 1),
(6, 7, 1),
-- Sipariş 7 (Ayşe Demir: 2*750 + 480 = 1980.00)
(7, 14, 2),
(7, 15, 1),
-- Sipariş 8 (Elif Şahin: 2100 + 2*190 = 2480.00)
(8, 4, 1),
(8, 9, 2),
-- Sipariş 9 (Mehmet Kaya: 4200 + 2*480 = 5160.00)
(9, 3, 1),
(9, 15, 2),
-- Sipariş 10 (Zeynep Çelik: 2800 + 420 = 3220.00)
(10, 7, 1),
(10, 11, 1);


-- ============================================================================
-- BÖLÜM 3: SORGULAMA VE ANALİZ (DQL - SELECT VE JOINS)
-- ============================================================================

-- 1. Temel Listeleme:
-- Stok miktarı 20'den az olan ürünlerin adını ve stok miktarını,
-- stok miktarına göre AZALAN sırada listeleme
SELECT
    ProductName AS UrunAdi,
    Stock AS StokMiktari
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;

-- 2. Veri Birleştirme (JOIN):
-- Hangi müşteri, hangi tarihte sipariş vermiş?
-- Sonuçta Müşteri Adı, Şehir, Sipariş Tarihi ve Toplam Tutar gözükecek
SELECT
    c.FullName AS MusteriAdi,
    c.City AS Sehir,
    o.OrderDate AS SiparisTarihi,
    o.TotalAmount AS ToplamTutar
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
ORDER BY o.OrderDate;

-- 3. Çoklu Birleştirme ve Detay Raporu:
-- "Ahmet Yılmaz" isimli müşterinin aldığı ürünlerin isimlerini, fiyatlarını ve kategorilerini listeleme
SELECT
    c.FullName AS MusteriAdi,
    p.ProductName AS UrunAdi,
    p.Price AS Fiyat,
    cat.CategoryName AS Kategori
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID
INNER JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';

-- 4. Gruplama ve Aggregate Fonksiyonlar:
-- Hangi kategoride toplam kaç adet ürünümüz var?
SELECT
    cat.CategoryName AS KategoriAdi,
    COUNT(p.ProductID) AS UrunSayisi
FROM Categories cat
LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryID, cat.CategoryName
ORDER BY UrunSayisi DESC, cat.CategoryName, cat.CategoryID;

-- 5. Ciro Analizi (Zor):
-- Her müşterinin şirkete kazandırdığı toplam ciro nedir?
-- Sipariş vermemiş müşteriler de 0.00 ciroyla dahil edilir; en çoktan en aza sıralanır.
SELECT
    c.FullName AS MusteriAdi,
    COALESCE(SUM(o.TotalAmount), 0) AS ToplamCiro
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY ToplamCiro DESC, c.CustomerID;

-- 6. Zaman Analizi:
-- Bugünün tarihine göre, siparişlerin üzerinden kaç gün geçtiğini hesaplama
SELECT
    o.OrderID AS SiparisNo,
    c.FullName AS MusteriAdi,
    o.OrderDate AS SiparisTarihi,
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS GecenGunSayisi
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY GecenGunSayisi DESC;
GO


-- ============================================================================
-- BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ
-- ============================================================================

-- 1. View (Görünüm) Oluşturma:
-- Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet bilgilerini tek bir görünüm üzerinden getiren VIEW
CREATE VIEW vw_SiparisOzet AS
SELECT
    c.FullName AS MusteriAdi,
    o.OrderDate AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity AS Adet
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID;
GO

-- Oluşturulan View'ı test etme
SELECT * FROM vw_SiparisOzet
ORDER BY SiparisTarihi;

-- 2. Yedekleme (Backup):
-- NovaStoreDB veri tabanının C:\Yedek\ klasörüne tam yedeğini alan T-SQL komutu
-- Not: C:\Yedek\ klasörü SQL Server sunucusunda bulunmalı ve SQL Server hizmet
--      hesabının bu klasöre yazma yetkisi olmalıdır. WITH FORMAT, INIT mevcut
--      yedek dosyasının üzerine yeni bir yedek seti yazar.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT, INIT,
     NAME = 'NovaStoreDB Tam Yedek';
