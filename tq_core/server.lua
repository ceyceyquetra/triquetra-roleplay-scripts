-- Çekirdek: mekanlar, araç çıkarma, ödeme, sohbet komutları.
-- Oyuncu ister, sunucu karar verir: konum, fiyat ve hak her seferinde burada kontrol edilir.

-- Mekanlar -------------------------------------------------------------------------------------------

local yerler, sira = {}, 0   -- liste: { id, tur, x, y, z, h, cikis, db }

local function ekle(y, db)
  sira = sira + 1
  yerler[#yerler + 1] = { id = sira, tur = y.tur, x = y.x + 0.0, y = y.y + 0.0, z = y.z + 0.0, h = (y.h or 0) + 0.0, cikis = y.cikis, db = db }
  return yerler[#yerler]
end
local function gonder(kime) TriggerClientEvent('tq_core:yerler', kime or -1, yerler) end

for _, y in ipairs(Config.Yerler) do
  if Config.Turler[y.tur] then ekle(y) else print(('^3tq_core: config.lua, "%s" diye bir mekan türü yok^7'):format(tostring(y.tur))) end
end

MySQL.ready(function()
  MySQL.query.await([[CREATE TABLE IF NOT EXISTS tq_yerler (
    id INT AUTO_INCREMENT PRIMARY KEY, tur VARCHAR(32) NOT NULL,
    x DOUBLE NOT NULL, y DOUBLE NOT NULL, z DOUBLE NOT NULL, h DOUBLE NOT NULL DEFAULT 0, cikis TEXT NULL
  ) DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci]])
  for _, s in ipairs(MySQL.query.await('SELECT id, tur, x, y, z, h, cikis FROM tq_yerler ORDER BY id')) do
    if Config.Turler[s.tur] then
      local ok, cikis = pcall(json.decode, s.cikis or '')
      s.cikis = ok and type(cikis) == 'table' and cikis or nil
      ekle(s, s.id)
    end
  end
  gonder()
  print(('tq_core: %d mekan hazır'):format(#yerler))
end)

RegisterNetEvent('tq_core:iste', function() gonder(source) end, { debit = 1 })

local function uzaklik(konum, y) return #(vector3(konum.x, konum.y, konum.z) - vector3(y.x, y.y, y.z)) end

-- Bu türden en yakın mekan, `metre` içindeyse.
local function yakin(src, tur, metre)
  local konum, iyi, enAz = ZEX.GetPlayerCoords(src), nil, metre or 5.0
  if not konum then return nil end
  for _, y in ipairs(yerler) do
    if y.tur == tur then
      local d = uzaklik(konum, y)
      if d <= enAz then iyi, enAz = y, d end
    end
  end
  return iyi
end
exports('Yakin', yakin)
exports('Yerler', function(tur)
  local l = {}
  for _, y in ipairs(yerler) do if y.tur == tur then l[#l + 1] = y end end
  return l
end)

exports('Turler', function()
  local sayi, l = {}, {}
  for _, y in ipairs(yerler) do sayi[y.tur] = (sayi[y.tur] or 0) + 1 end
  for tur, t in pairs(Config.Turler) do l[#l + 1] = { tur = tur, ad = t.label, sayi = sayi[tur] or 0 } end
  table.sort(l, function(a, b) return a.tur < b.tur end)
  return l
end)

-- Yetkili komutları
local function turListesi()
  local l = {}
  for tur in pairs(Config.Turler) do l[#l + 1] = tur end
  table.sort(l)
  return table.concat(l, ', ')
end
local function durus(src)
  local k, yon = ZEX.GetPlayerCoords(src)
  if not k then return nil end
  return { x = k.x, y = k.y, z = k.z, h = tonumber(yon) or 0.0 }
end

ZEX.RegisterCommand('yerekle', Config.Yetkili, function(source, args)
  if source == 0 then return print('Bu komut oyunda yazılır.') end
  local tur = args.tur:lower()
  if not Config.Turler[tur] then return ZEX.Notify(source, 'Türler: /yerler yaz, liste sohbette görünür.', 'error', 8) end
  local k = durus(source)
  if not k then return end
  CreateThread(function()
    local ok, id = pcall(MySQL.insert.await, 'INSERT INTO tq_yerler (tur, x, y, z, h) VALUES (?, ?, ?, ?, ?)', { tur, k.x, k.y, k.z, k.h })
    if not ok or not id then return ZEX.Notify(source, 'Veritabanı cevap vermedi, mekan eklenmedi.', 'error') end
    k.tur = tur
    ekle(k, id)
    gonder()
    ZEX.Notify(source, Config.Turler[tur].label .. ' eklendi.', 'success')
  end)
end, 'Durduğun yere mekan ekler', { { name = 'tur', type = 'word' } })

-- Durulan yere en yakın mekan, türü ne olursa olsun.
local function enYakin(src, metre)
  local konum, sira2, enAz = ZEX.GetPlayerCoords(src), nil, metre
  if not konum then return nil end
  for i, y in ipairs(yerler) do
    local d = uzaklik(konum, y)
    if d <= enAz then sira2, enAz = i, d end
  end
  return sira2
end

ZEX.RegisterCommand('yersil', Config.Yetkili, function(source)
  if source == 0 then return end
  local i = enYakin(source, 10.0)
  if not i then return ZEX.Notify(source, '10 metre içinde mekan yok.', 'error') end
  local y = yerler[i]
  if not y.db then return ZEX.Notify(source, 'Bu mekan tq_core/config.lua içinde yazılı, oradan sil.', 'error', 8) end
  CreateThread(function()
    if not pcall(MySQL.update.await, 'DELETE FROM tq_yerler WHERE id = ?', { y.db }) then return ZEX.Notify(source, 'Veritabanı cevap vermedi.', 'error') end
    for n, o in ipairs(yerler) do if o == y then table.remove(yerler, n) break end end
    gonder()
    ZEX.Notify(source, Config.Turler[y.tur].label .. ' silindi.', 'success')
  end)
end, 'En yakın mekanı siler (/yerekle ile eklenmişse)')

ZEX.RegisterCommand('yercikis', Config.Yetkili, function(source, args)
  if source == 0 then return end
  local tur = args.tur:lower()
  local y = Config.Turler[tur] and yakin(source, tur, 100.0)
  if not y then return ZEX.Notify(source, '100 metre içinde bu türden mekan yok.', 'error') end
  if not y.db then return ZEX.Notify(source, 'Bu mekan config.lua içinde: çıkışını orada yaz (cikis = { ... }).', 'error', 8) end
  local k = durus(source)
  if not k then return end
  CreateThread(function()
    if not pcall(MySQL.update.await, 'UPDATE tq_yerler SET cikis = ? WHERE id = ?', { json.encode(k), y.db }) then return ZEX.Notify(source, 'Veritabanı cevap vermedi.', 'error') end
    y.cikis = k
    ZEX.Notify(source, 'Araçlar artık burada, baktığın yöne çıkacak.', 'success')
  end)
end, 'Garajın araç çıkış yerini ayarlar', { { name = 'tur', type = 'word' } })

ZEX.RegisterCommand('yerler', Config.Yetkili, function(source)
  local sayi = {}
  for _, y in ipairs(yerler) do sayi[y.tur] = (sayi[y.tur] or 0) + 1 end
  local eksik, var = {}, {}
  for tur in pairs(Config.Turler) do
    if sayi[tur] then var[#var + 1] = ('%s (%d)'):format(tur, sayi[tur]) else eksik[#eksik + 1] = tur end
  end
  table.sort(var) table.sort(eksik)
  local satirlar = { 'Kurulu: ' .. table.concat(var, ', '), 'Eksik: ' .. (#eksik > 0 and table.concat(eksik, ', ') or 'yok') }
  for _, s in ipairs(satirlar) do
    if source == 0 then print(s) else TriggerClientEvent('chat:addMessage', source, { args = { 'Mekanlar', s } }) end
  end
end, 'Kurulu ve eksik mekan türleri')

ZEX.RegisterCommand('yergit', Config.Yetkili, function(source, args)
  if source == 0 then return end
  for _, y in ipairs(yerler) do
    if y.tur == args.tur:lower() then return ZEX.Teleport(source, y.x, y.y, y.z, y.h) end
  end
  ZEX.Notify(source, 'Bu türden mekan yok.', 'error')
end, 'Bu türden ilk mekana ışınlar', { { name = 'tur', type = 'word' } })

-- Ödeme ----------------------------------------------------------------------------------------------

-- Önce nakit, yetmezse banka. Ödenen hesabın adını verir, para yoksa false.
exports('Ode', function(src, tutar, neden)
  local p = ZEX.GetPlayer(src)
  if not p then return false end
  if tutar <= 0 then return 'money' end
  if p.removeMoney(tutar, neden) then return 'money' end
  if p.removeAccountMoney('bank', tutar, neden) then return 'bank' end
  return false
end)
exports('Iade', function(src, hesap, tutar, neden)
  local p = ZEX.GetPlayer(src)
  return p ~= nil and tutar > 0 and p.addAccountMoney(hesap, tutar, neden) == true
end)

-- Araç çıkarma ---------------------------------------------------------------------------------------

local bekleyen, son = {}, 0   -- istek → { src, net, bitti }

local function aracSil(net)
  if not ZexM.GetNetworkVehicle(net) then return true end
  if ZexM.DeleteNetworkEntity(net) then return true end
  return false
end
exports('AracSil', aracSil)

-- Oyuncunun oyununda aracı oluşturur. net ve araç anahtarını verir; olmadıysa nil ve nedeni. Bir thread içinde çağrılır.
-- yer: yakınında durulan mekan. İstemciye güvenilmez: araç yeni, doğru model ve yakında olmalı.
exports('AracCikar', function(src, model, yer, plaka)
  local konum = ZEX.GetPlayerCoords(src)
  if not konum then return nil, 'Oyuncu yok.' end
  for _, b in pairs(bekleyen) do if b.src == src then return nil, 'Bir araç zaten yükleniyor.' end end
  local eski = {}
  for _, v in pairs(ZexM.GetNetworkVehicles()) do if v.key then eski[v.key] = true end end
  local gorunum = model:find('_preset%d*$') ~= nil
  if ZexM.AllowCreation then ZexM.AllowCreation(src, not gorunum and model or nil, 1, 40) end
  son = son + 1
  local istek, b = son, { src = src }
  bekleyen[istek] = b
  TriggerClientEvent('tq_core:arac', src, istek, model, yer and yer.cikis or nil, plaka)
  local bitis = GetGameTimer() + 40000
  while not b.bitti and GetGameTimer() < bitis and DoesPlayerExist(src) do Wait(100) end
  bekleyen[istek] = nil
  if not b.net then return nil, 'Araç oluşturulamadı, tekrar dene.' end
  local v
  bitis = GetGameTimer() + 5000
  repeat
    v = ZexM.GetNetworkVehicle(b.net)
    if not v or not v.key then Wait(100) end
  until v and v.key or GetGameTimer() > bitis
  if not v or not v.key or eski[v.key] then return nil, 'Araç sunucuda görünmedi, tekrar dene.' end
  local yanlis = not gorunum and v.model ~= nil and v.model ~= ZEX.ModelKey(model)
  local merkez = yer and yer.cikis or konum
  if yanlis or #(vector3(v.x, v.y, v.z) - vector3(merkez.x, merkez.y, merkez.z)) > 80.0 then
    aracSil(b.net)
    return nil, 'Araç reddedildi.'
  end
  return b.net, v.key
end)

RegisterNetEvent('tq_core:aracHazir', function(istek, net)
  local b = bekleyen[istek]
  if not b or b.src ~= source then return end
  b.net = math.type(net) == 'integer' and net > 0 and net or nil
  b.bitti = true
end, { debit = 2 })

-- Anahtar eşyası: yoksa verir. Araç silinince geri alır.
local function anahtarYuvasi(p, key)
  for _, o in ipairs(p.getInventory() or {}) do
    if o.name == 'car_key' and o.data and o.data.vehicle == key then return o.slot end
  end
end
exports('AnahtarVer', function(src, net, key)
  local p = ZEX.GetPlayer(src)
  if p and not anahtarYuvasi(p, key) and not exports.zex_inventory:GiveVehicleKey(src, net) then
    p.notify('Üstünde yer yok, anahtar verilemedi.', 'error')
  end
end)
exports('AnahtarAl', function(src, key)
  local p = ZEX.GetPlayer(src)
  local yuva = p and anahtarYuvasi(p, key)
  if yuva then p.removeItem('car_key', 1, yuva) end
end)

-- Sohbet ---------------------------------------------------------------------------------------------

local function ad(src)
  local p = ZEX.GetPlayer(src)
  local k = p and p.getIdentity()
  if k and k.firstname and k.firstname ~= '' then return k.firstname .. ' ' .. (k.lastname or '') end
  return GetPlayerName(src) or '?'
end
exports('Ad', ad)

local function yakinlara(src, renk, metin)
  local ben = ZEX.GetPlayerCoords(src)
  if not ben then return end
  for _, p in ipairs(ZEX.GetPlayers()) do
    local o = ZEX.GetPlayerCoords(p.source)
    if o and #(ben - o) <= Config.Sohbet and ZEX.SameInstance(src, p.source) then
      TriggerClientEvent('chat:addMessage', p.source, { color = renk, args = { metin } })
    end
  end
end
local metin = { { name = 'metin', type = 'text' } }
ZEX.RegisterCommand('me', 'everyone', function(source, args)
  if source ~= 0 then yakinlara(source, { 194, 162, 218 }, ('* %s %s'):format(ad(source), args.metin)) end
end, 'Yaptığın hareketi anlat', metin)
ZEX.RegisterCommand('do', 'everyone', function(source, args)
  if source ~= 0 then yakinlara(source, { 130, 200, 160 }, ('* %s (( %s ))'):format(args.metin, ad(source))) end
end, 'Ortamı veya durumu anlat', metin)
ZEX.RegisterCommand('ooc', 'everyone', function(source, args)
  if source ~= 0 then yakinlara(source, { 160, 160, 160 }, ('(( %s: %s ))'):format(ad(source), args.metin)) end
end, 'Rol dışı konuş', metin)
