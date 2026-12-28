-- Yalnızca sunucu okur. Model adları /car ile yazdıklarının aynısı.
Config = {}

Config.SatisOrani = 0.5   -- galeriye geri satınca ödenen kısım
Config.EnFazlaArac = 10   -- bir karakterin sahip olabileceği araç

Config.Galeri = {
  { ad = 'Ekonomik', araclar = {
    { 'blista2', "Dinka '85 Blista", 3500 }, { 'futo', "Karin '85 Futo", 5500 }, { 'emperor', "Albany '85 Emperor", 3000 },
    { 'stanier', "Vapid '98 Stanier", 4500 }, { 'primo', 'Albany Primo', 6000 }, { 'willard', 'Willard', 4000 },
  } },
  { ad = 'Motosiklet', araclar = {
    { 'sanchez', 'Maibatsu Sanchez', 4000 }, { 'manchez', 'Maibatsu Manchez', 5500 }, { 'enduro', "Dinka '72 Enduro", 4500 },
    { 'double', 'Dinka Double-T', 16000 }, { 'zombieb', 'Western Zombie Bobber', 12000 }, { 'carbonrs', 'Nagasaki Carbon RS', 22000 },
  } },
  { ad = 'Sedan ve coupe', araclar = {
    { 'intruder', 'Karin Intruder', 9000 }, { 'sultan', 'Emperor Sultan', 21000 }, { 'schafter3', 'Benefactor Schafter V12', 42000 },
    { 'tailgater2', 'Obey Tailgater S', 48000 }, { 'penumbra', 'Maibatsu Penumbra', 14000 }, { 'vstr', 'Albany V-STR', 55000 },
  } },
  { ad = 'SUV ve pickup', araclar = {
    { 'mesa', 'Canis Mesa', 15000 }, { 'granger', 'Declasse Granger', 24000 }, { 'baller2', 'Gallivanter Baller', 36000 },
    { 'bison', 'Bravado Bison', 18000 }, { 'sandkingxt', 'Vapid Sandking XT', 32000 }, { 'dubsta', 'Benefactor Dubsta', 45000 },
  } },
  { ad = 'Muscle', araclar = {
    { 'dominator', 'Vapid Dominator', 28000 }, { 'phoenix', "Imponte '77 Phoenix", 17000 }, { 'buffalo', "Bravado '07 Buffalo", 26000 },
    { 'gauntlet4', 'Bravado Gauntlet Hellfire', 62000 }, { 'ruiner', "Imponte '82 Ruiner", 15000 },
  } },
  { ad = 'Spor ve süper', araclar = {
    { 'banshee', 'Bravado Banshee', 85000 }, { 'coquette4', 'Invetero Coquette D10', 120000 }, { 'comet7', 'Pfister Comet S2', 140000 },
    { 'carbonizzare', 'Grotti Carbonizzare', 165000 }, { 'cheetah2', "Grotti '95 Cheetah", 280000 }, { 'tempesta', 'Pegassi Tempesta', 340000 },
    { 'furia', 'Piccia Furia', 520000 }, { 'emerus', 'Progen Emerus', 750000 }, { 'thrax', 'Truffade Thrax', 1100000 },
  } },
}

-- Garajda, arabası olmayanlar için. Sunucu kapanınca gider.
Config.Kiralik = {
  { 'bmx', 'BMX', 20 },
  { 'emperor', "Albany '85 Emperor", 100 },
  { 'sanchez', 'Maibatsu Sanchez', 120 },
}
