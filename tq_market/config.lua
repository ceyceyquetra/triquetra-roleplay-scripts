-- Fiyatlar. Yalnızca sunucu okur. Eşya adları: zex_inventory/items.lua ve weapons.lua
Config = {}

-- Anahtar: tq_core/config.lua içindeki mekan türü. ruhsat: gereken lisans. job: gereken meslek.
Config.Dukkanlar = {
  market = {
    baslik = 'Market',
    urunler = {
      { 'water', 5 }, { 'soda', 7 }, { 'coffee', 8 }, { 'energy_drink', 12 },
      { 'sandwich', 12 }, { 'burger', 15 }, { 'hotdog', 10 }, { 'pizza_slice', 9 }, { 'chips', 5 }, { 'apple', 4 },
      { 'bandage', 40 }, { 'painkillers', 60 },
      { 'phone', 450 }, { 'radio', 250 }, { 'flashlight', 60 }, { 'backpack', 200 },
      { 'repair_kit', 350 }, { 'wash_kit', 50 }, { 'fishing_rod', 150 },
    },
    alis = { { 'istavrit', 18 }, { 'levrek', 35 }, { 'orkinos', 90 } },   -- marketin oyuncudan aldıkları
  },
  silahci = {
    baslik = 'Silahçı',
    ruhsat = 'weapon',
    urunler = {
      { 'weapon_knife', 150 }, { 'weapon_bat', 100 },
      { 'weapon_pistol_civilian', 1800 }, { 'weapon_pistol_polymer', 2800 }, { 'weapon_revolver_civilian', 2400 },
      { 'weapon_shotgun_pumpaction', 6500 },
      { 'ammo_pistol', 3 }, { 'ammo_revolver', 4 }, { 'ammo_shotgun', 6 },
      { 'light_armor', 900 },
    },
  },
  -- Meslek dolapları: yalnızca mesaide. Bedava değil, yoksa malzeme satılır.
  polis = {
    baslik = 'Polis deposu',
    job = 'police',
    urunler = {
      { 'police_badge', 5 }, { 'radio', 20 }, { 'flashlight', 10 }, { 'handcuffs', 10 }, { 'handcuff_key', 5 },
      { 'weapon_stungun', 50 }, { 'ammo_stun', 1 }, { 'weapon_baton', 20 },
      { 'weapon_pistol_polymer', 150 }, { 'ammo_pistol', 1 },
      { 'weapon_rifle_carbine', 600, grade = 2 }, { 'ammo_rifle', 1, grade = 2 },
      { 'light_armor', 100 }, { 'road_cone', 5 }, { 'road_barrier', 10 },
    },
  },
  hastane = {
    baslik = 'Hastane deposu',
    job = 'ambulance',
    urunler = {
      { 'bandage', 5 }, { 'painkillers', 10 }, { 'first_aid_kit', 40 }, { 'trauma_kit', 120, grade = 1 },
      { 'defibrillator', 200, grade = 1 }, { 'radio', 20 },
    },
  },
  mekanik = {
    baslik = 'Tamirhane deposu',
    job = 'mechanic',
    urunler = { { 'repair_kit', 80 }, { 'toolbox', 250, grade = 1 }, { 'wash_kit', 10 }, { 'road_cone', 5 }, { 'radio', 20 } },
  },
}
Config.EnFazla = 50   -- bir seferde alınabilecek adet

-- Belediye. item: verilen kart, lisans: karaktere işlenen lisans.
Config.Belediye = {
  { ad = 'Kimlik kartı',        fiyat = 50,   item = 'id_card' },
  { ad = 'Sürücü ehliyeti',     fiyat = 500,  item = 'driver_license', lisans = 'driver' },
  { ad = 'Silah ruhsatı',       fiyat = 2500, item = 'weapon_license', lisans = 'weapon' },
}

Config.Giyim = { clothes = 120, hair = 60 }   -- kaydedince alınır
Config.IlkGiris = { { 'phone', 1 }, { 'id_card', 1 }, { 'water', 2 }, { 'sandwich', 2 } }   -- yeni karaktere bir kez
