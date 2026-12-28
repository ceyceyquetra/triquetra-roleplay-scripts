-- Yalnızca sunucu okur.
-- Maaşlar ilk açılışta veritabanına yazılır (zex_job_grades); sonra oradan değişir, ardından /zexreload.
Config = {}

-- garaj: araçların alındığı mekan türü. basvuru: iş merkezinden herkes girebilir. cagri: /cagri kelimesi.
Config.Meslekler = {
  police = { label = 'Polis', cagri = 'polis', garaj = 'polis_garaj',
    grades = {
      [0] = { label = 'Stajyer', salary = 120 },
      [1] = { label = 'Memur', salary = 180 },
      [2] = { label = 'Komiser', salary = 250 },
      [3] = { label = 'Emniyet Müdürü', salary = 350, boss = true },
    },
    araclar = {
      { 'stanier', 'Sivil Stanier' }, { 'coquette4_excon_police_capri_preset1', 'Devriye Coquette', grade = 1 },
      { 'tempesta_excon_police_oceanbeach_preset1', 'Devriye Tempesta', grade = 2 }, { 'riot', 'Zırhlı araç', grade = 2 }, { 'polmav', 'Polis helikopteri', grade = 2 },
    } },
  ambulance = { label = 'Ambulans', cagri = 'ambulans', garaj = 'hastane_garaj',
    grades = {
      [0] = { label = 'Stajyer', salary = 120 },
      [1] = { label = 'Paramedik', salary = 200 },
      [2] = { label = 'Doktor', salary = 280 },
      [3] = { label = 'Başhekim', salary = 350, boss = true },
    },
    araclar = { { 'ambulance', 'Ambulans' }, { 'ambulance2', 'Büyük ambulans', grade = 1 } } },
  mechanic = { label = 'Mekanik', cagri = 'mekanik', garaj = 'mekanik_garaj', basvuru = true,
    grades = {
      [0] = { label = 'Çırak', salary = 80 },
      [1] = { label = 'Usta', salary = 140 },
      [2] = { label = 'Patron', salary = 200, boss = true },
    },
    araclar = { { 'towtruck', 'Çekici' }, { 'flatdeck', 'Flatdeck', grade = 1 } } },
  taxi = { label = 'Taksi', cagri = 'taksi', garaj = 'taksi_garaj', basvuru = true,
    grades = {
      [0] = { label = 'Şoför', salary = 80 },
      [1] = { label = 'Kıdemli şoför', salary = 120 },
      [2] = { label = 'Patron', salary = 180, boss = true },
    },
    araclar = { { 'stanier', 'Stanier' }, { 'minivan', 'Minivan', grade = 1 } } },
}

Config.EnFazlaFatura = 10000
Config.EnFazlaHapis = 60        -- dakika
Config.TamirSaniye = 8
Config.TedaviSaniye = 6

-- Mesleği olmayan herkesin yapabildiği işler. Ücret: taban + kilometre başına.
Config.Isler = {
  kurye     = { ad = 'Kurye',       yer = 'is_merkezi', arac = 'speedo',   durak = 4, taban = 60,  km = 70,  depozito = 100, yazi = 'Paketi teslim et', hareket = 'egil' },
  kargo     = { ad = 'Kargo',       yer = 'kargo',      arac = 'boxville', durak = 5, taban = 90,  km = 85,  depozito = 250, yazi = 'Kargoyu teslim et', hareket = 'egil' },
  paranakli = { ad = 'Para nakli',  yer = 'paranakli',  arac = 'stockade', durak = 4, taban = 150, km = 110, depozito = 500, yazi = 'Para çantasını teslim et', hareket = 'elle' },
}
Config.EnHizli = 70.0   -- m/s: bundan çabuk gelen teslimat ışınlanmadır, ödenmez

-- Teslimat adresleri: zex_ipl'nin oyunda görülmüş iç mekanları. Fazlası için oyunda: /yerekle teslimat
Config.Adresler = {
  { 'Key Lento Market', -1998.0, -5354.0, 6.2 }, { 'Key Lento Silahçı', -2138.3, -5532.2, 5.0 },
  { 'Banka', -724.6, -172.4, 3.0 }, { 'Banka ofisi', -591.6, -303.8, 3.4 },
  { 'Giyim mağazası', -546.1, -37.5, 3.1 }, { 'Dövmeci (kuzey)', -385.1, 1833.3, 3.2 }, { 'Dövmeci (doğu)', 1797.4, 969.8, 4.0 },
  { 'Spor salonu', -818.0, -563.0, 3.0 }, { 'Araç galerisi', -1630.3, -1798.7, 5.3 }, { 'Country bar', -1099.5, 6481.5, 30.6 },
  { 'Gece kulübü', -787.3, 485.5, 3.0 }, { 'Kırmızı kulüp', -673.2, 474.7, 3.6 }, { 'Büyük tamirhane', -1610.8, 392.1, 3.3 },
  { 'Boyahane', -441.2, 1750.8, 3.1 }, { 'Boyahane (doğu)', 1831.9, 916.0, 3.9 }, { 'Fotoğraf stüdyosu', -414.2, 1921.2, 3.4 },
  { 'Depo', -1835.0, -2884.6, 4.9 },
}

-- Balık: /yerekle balik ile suyun kenarına nokta koy. sans: 100 üzerinden.
Config.Balik = { saniye = 10, olta = 'fishing_rod', sonuc = { { 'istavrit', 45 }, { 'levrek', 25 }, { 'orkinos', 5 } } }
