-- Kimin neyi yapabildiği burada değil, zexframework/config.commands.lua içinde: menü yalnızca o hakları gösterir.
Config = {}

Config.MenuTusu = 'F6'
Config.NoclipTusu = 'F9'

-- Menüdeki hazır araçlar: /car adı, görünen ad
Config.Araclar = {
  { 'sultan', 'Sultan' }, { 'thrax', 'Thrax' }, { 'tempesta', 'Tempesta' }, { 'baller2', 'Baller' }, { 'sanchez', 'Sanchez' },
  { 'riot', 'Polis zırhlısı' }, { 'ambulance', 'Ambulans' }, { 'towtruck', 'Çekici' }, { 'polmav', 'Helikopter' }, { 'dinghy', 'Bot' },
}

-- zexframework/config.lua, Config.Weathers içindeki kelimeler
Config.Havalar = {
  { 'clear', 'Açık' }, { 'sunny', 'Güneşli' }, { 'fair', 'Az bulutlu' }, { 'fog', 'Sisli' }, { 'thickfog', 'Yoğun sis' }, { 'shower', 'Sağanak' },
  { 'rain', 'Yağmurlu' }, { 'heavyrain', 'Şiddetli yağmur' }, { 'storm', 'Fırtına' }, { 'tropicalstorm', 'Tropik fırtına' },
}
Config.Saatler = { { '6:00', 'Sabah' }, { '12:00', 'Öğle' }, { '18:30', 'Akşam' }, { '0:00', 'Gece yarısı' } }
Config.BanSureleri = { { '1h', '1 saat' }, { '12h', '12 saat' }, { '1d', '1 gün' }, { '7d', '7 gün' }, { '30d', '30 gün' }, { 'perm', 'Süresiz' } }
Config.Lisanslar = { { 'driver', 'Sürücü ehliyeti' }, { 'weapon', 'Silah ruhsatı' }, { 'boat', 'Tekne' }, { 'pilot', 'Pilot' } }
