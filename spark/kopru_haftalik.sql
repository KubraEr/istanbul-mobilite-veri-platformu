-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma
-- Bu dosyayı siz dolduruyorsunuz. Çalıştırma, terminalde depo kökünden:
--   bash oturumlar/06/spark.sh -f spark/kopru_haftalik.sql
-- Dosya kendi başına çalışır: ikinci kez çalıştığında aynı tabloyu verir.

-- Adım 1. lake.gold.kopru_haftalik tablosu
-- Kaynak: lake.gold.kopru_saatlik. Her köprü, gün ve saat için bir satır. Kolonlar:
--   kopru, tarih, saat, ort_arac  kaynak tablodaki gibi
--   gecen_hafta                   aynı köprüde, 7 gün önce, aynı saatteki ort_arac
--   fark                          ort_arac - gecen_hafta, bir ondalıkla
-- 7 gün önceki satırı olmayan satırlar tabloya girmez.

CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT
    b.kopru,
    b.tarih,
    b.saat,
    b.ort_arac,
    g.ort_arac AS gecen_hafta,
    ROUND(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
    ON b.kopru = g.kopru
    AND b.saat = g.saat
    AND g.tarih = date_sub(b.tarih, 7);


-- Adım 2. Bakım ekibinin sorusu: gece 03.00'te trafiği haftadan haftaya en çok oynayan köprü
-- Her köprü için saat 3 satırlarında fark'ın mutlak değerinin ortalaması (abs), büyükten küçüğe.

SELECT
    kopru,
    ROUND(AVG(ABS(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;


-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.
-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?
-- Cevap: BroadcastHashJoin. Fiziksel planda BroadcastHashJoin satırında görülür. Kaynak tablo 207.4 KB olduğu için broadcast stratejisi uygundur.
-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?
-- Cevap: 1 dosya, ortalama 259.8 KB. Partition eklemezdim; tablo küçük olduğu için partition gereksiz ek yük oluşturur.
-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?
-- Cevap:Spark BroadcastHashJoin stratejisini seçti. Fiziksel planda BroadcastHashJoin satırında görülüyor. Sağ taraftaki veri broadcast edilerek diğer taraftaki işlemlerde hash eşleştirmesi yapılıyor.
-- Cevap: Spark BroadcastHashJoin stratejisini seçti. Fiziksel planda BroadcastHashJoin satırında görülüyor. Kaynak tablonun küçük boyutu (207.4 KB) broadcast işlemini uygun hale getiriyor.
-- Cevap: Tablo 1 dosyadan oluşuyor ve ortalama dosya boyutu 259.8 KB. Partition eklemezdim; tablo çok küçük olduğu için partition ek yükü oluşturur ve performansa anlamlı katkı sağlamaz.
-- Cevap: Yavuz Sultan Selim Köprüsü. Ortalama oynama değeri 13.1 ile en yüksek köprüdür.
