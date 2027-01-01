bulgu(async () => {
  const hat = (await yukle("hat_detay")).M2;
  const haftaIci = toplam(hat.s[0]);
  const pazar = toplam(hat.s[2]);
  const dusus = Math.round(((haftaIci - pazar) / haftaIci) * 100);
  const enYogunSaat = hat.s[0].indexOf(Math.max(...hat.s[0]));

  return {
    baslik: "M2'de pazar günü yolculuk yarıya iniyor",
    metin: [
      `M2 Yenikapı – Hacıosman hattında olağan bir hafta içi gününde ${okunur(haftaIci)} yolculuk yapılıyor. Pazar günleri bu sayı ${okunur(pazar)} seviyesine geriliyor.`,
      `Hafta içi en yoğun saat ${saat(enYogunSaat)} oluyor. Pazar günü yolculuk sayısı hafta içine göre yaklaşık yüzde ${dusus} daha az gerçekleşiyor.`,
    ],
    cizgi: {
      etiketler: SAATLER.map(saat),
      birim: "yolculuk",
      seriler: [
        { ad: "Hafta içi", veri: hat.s[0], renk: RENK.rayli },
        { ad: "Pazar", veri: hat.s[2], renk: RENK.gri },
      ],
    },
    not: "Ocak-Mart 2024, olağan bir günün saat saat ortalaması.",
  };
});// yer-tutucu
// Ana sayfanın ilk bölümü: sizin bulgunuz. Bu dosyanın tamamı, AI asistanınızın yazdığı kodla değişir (panel/istek.md).
// Dosya bu haliyle dururken ana sayfada bölüm görünmez.
