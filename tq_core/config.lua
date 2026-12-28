-- Mekanlar. Değişiklikten sonra sunucuyu yeniden başlat.
Config = {}

Config.Yetkili = { 'admin', 'superadmin', 'owner' }   -- /yerekle, /yersil, /yercikis, /yerler, /yergit

-- Her mekan türü. label: haritadaki ad, text: Alt ile görünen yazı.
--   job    yalnızca bu meslek ve mesaideyken görünür
--   blip   { icon, color, category }: haritadaki nokta. Yoksa haritada görünmez
-- icon (Alt menüsü): hand bag box key lock door car person money search talk wrench heart lift garage cuffs
Config.Turler = {
  market          = { label = 'Market',              text = 'Market',             icon = 'bag',    blip = { icon = 'blip_store_convenience', color = 3, category = 9 } },
  silahci         = { label = 'Silahçı',             text = 'Silahçı',            icon = 'lock',   blip = { icon = 'blip_store_gun', color = 2, category = 7 } },
  giyim           = { label = 'Giyim ve Kuaför',     text = 'Kıyafet / saç',      icon = 'person', blip = { icon = 'blip_store_clothes_sports', color = 8, category = 8 } },
  banka           = { label = 'Banka',               text = 'Banka',              icon = 'money',  blip = { icon = 'blip_location_bank', color = 17, category = 5 } },
  belediye        = { label = 'Belediye',            text = 'Belediye',           icon = 'talk',   blip = { icon = 268, color = 4, category = 5 } },
  is_merkezi      = { label = 'İş Merkezi',          text = 'İş merkezi',         icon = 'talk',   blip = { icon = 260, color = 5, category = 4 } },

  galeri          = { label = 'Araç Galerisi',       text = 'Araç galerisi',      icon = 'car',    blip = { icon = 808, color = 7, category = 6 } },
  garaj           = { label = 'Garaj',               text = 'Garaj',              icon = 'garage', blip = { icon = 817, color = 4, category = 6 } },

  kargo           = { label = 'Kargo Deposu',        text = 'Kargo işi',          icon = 'box',    blip = { icon = 808, color = 12, category = 4 } },
  paranakli       = { label = 'Para Nakil Merkezi',  text = 'Para nakli işi',     icon = 'money',  blip = { icon = 808, color = 17, category = 4 } },
  balik           = { label = 'Balık Avı',           text = 'Balık tut',          icon = 'hand',   blip = { icon = 268, color = 9, category = 4 } },
  teslimat        = { label = 'Teslimat noktası' },   -- kargo, kurye ve para nakli için ek teslimat adresi, görünmez

  polis           = { label = 'Polis Merkezi',       text = 'Polis merkezi',      icon = 'cuffs',  job = 'police',    blip = { icon = 'blip_location_police_station', color = 15, category = 5 } },
  polis_garaj     = { label = 'Polis Garajı',        text = 'Polis garajı',       icon = 'garage', job = 'police' },
  hapishane       = { label = 'Hapishane' },          -- /hapis ile oyuncunun konduğu yer, görünmez
  hastane         = { label = 'Hastane',             text = 'Hastane',            icon = 'heart',  job = 'ambulance', blip = { icon = 296, color = 2, category = 5 } },
  hastane_garaj   = { label = 'Ambulans Garajı',     text = 'Ambulans garajı',    icon = 'garage', job = 'ambulance' },
  mekanik         = { label = 'Tamirhane',           text = 'Tamirhane dolabı',   icon = 'wrench', job = 'mechanic',  blip = { icon = 808, color = 6, category = 6 } },
  mekanik_garaj   = { label = 'Tamirhane Garajı',    text = 'Çekici garajı',      icon = 'garage', job = 'mechanic' },
  taksi_garaj     = { label = 'Taksi Durağı',        text = 'Taksi durağı',       icon = 'garage', job = 'taxi',      blip = { icon = 817, color = 5, category = 6 } },
}

-- Hazır mekanlar. Koordinatların çoğu zex_ipl'nin "oyunda görüldü" listesinden (gerçek iç mekanlar).
-- Oyunda /yerekle ile eklediklerin veritabanında durur, buraya yazılmaz.
-- cikis: aracın çıktığı yer { x, y, z, h }. Yoksa oyuncunun 5 m önü.
Config.Yerler = {
  { tur = 'market',     x = -1998.0, y = -5354.0, z = 6.2 },
  { tur = 'silahci',    x = -2138.3, y = -5532.2, z = 5.0 },
  { tur = 'giyim',      x = -546.1,  y = -37.5,   z = 3.1 },
  { tur = 'banka',      x = -724.6,  y = -172.4,  z = 3.0 },
  { tur = 'belediye',   x = -591.6,  y = -303.8,  z = 3.4 },
  { tur = 'galeri',     x = -1630.3, y = -1798.7, z = 5.3 },
  { tur = 'kargo',      x = -1835.0, y = -2884.6, z = 4.9 },
  { tur = 'paranakli',  x = -1825.8, y = 442.1,   z = 3.5 },
  { tur = 'mekanik',    x = -1610.8, y = 392.1,   z = 3.3 },
  -- Başlangıç noktasının çevresi (Config.Start)
  { tur = 'garaj',      x = -2152.2, y = -5613.6, z = 4.84 },
  { tur = 'is_merkezi', x = -2148.2, y = -5613.6, z = 4.84 },
}

Config.Sohbet = 20.0   -- /me ve /do kaç metreden duyulur

-- Hareketler: senaryo adları ve sözlük/klip adları getzexm.com/docs/emotes sayfasından.
Config.Hareketler = {
  egil     = { ad = 'Çömel ve incele', senaryo = 'KNEEL_INSPECT' },
  telefon  = { ad = 'Telefona bak', senaryo = 'STAND_CELLPHONE' },
  kollar   = { ad = 'Kollarını kavuştur', senaryo = 'STAND_ARMSCROSSED' },
  nobet    = { ad = 'Nöbet tut', senaryo = 'STAND_GUARD_UNARMED' },
  bekle    = { ad = 'Bekle', senaryo = 'STAND_WAIT' },
  sigara   = { ad = 'Sigara iç', senaryo = 'STAND_SMOKE' },
  icecek   = { ad = 'İçecek iç', senaryo = 'STAND_DRINK' },
  otur     = { ad = 'Yere otur', senaryo = 'SIT_GROUND' },
  yorgun   = { ad = 'Yorgun otur', senaryo = 'SIT_GROUND_EXHAUSTED' },
  elle     = { ad = 'İki elle uğraş', sozluk = 'gameplay@interaction_prop@inventory@med_kit@open@2h@pocket@rh', klip = 'action' },
}
Config.HareketMenusu = { 'telefon', 'kollar', 'nobet', 'bekle', 'sigara', 'icecek', 'otur', 'yorgun', 'egil' }   -- /hareket
Config.HareketBitir = 'X'
