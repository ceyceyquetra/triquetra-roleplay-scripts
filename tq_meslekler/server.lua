-- Resmi meslekler: polis, ambulans, mekanik, taksi.
local core = exports.tq_core
-- Ad: tq_core/config.lua, Config.Hareketler. Adsız: hareketi durdurur.
local function hareket(src, ad, saniye) TriggerClientEvent('tq_core:hareket', src, ad, saniye) end

local hepsi, cagriAdi = {}, {}   -- komut hakkı listesi; 'polis' → 'police'
for ad, m in pairs(Config.Meslekler) do
  ZEX.RegisterJob(ad, { label = m.label, grades = m.grades })
  hepsi[#hepsi + 1] = { job = ad }
  cagriAdi[m.cagri] = ad
end

-- Mesaideki, ayakta oyuncu; yoksa nil. Her işlemde yeniden sorulur.
local function mesaide(src, job, grade)
  local p = ZEX.GetPlayer(src)
  if not p or p.isDead() or p.isCuffed() or not p.hasJob(job, grade) then return nil end
  if not p.job.duty then p.notify('Önce mesaiye gir: /mesai', 'error') return nil end
  return p
end
local function yanYana(a, b, metre)
  local x, y = ZEX.GetPlayerCoords(a), ZEX.GetPlayerCoords(b)
  return x and y and #(x - y) <= (metre or 4.0) and ZEX.SameInstance(a, b)
end
local function hedefeYakin(p, src, hedef)
  if math.type(hedef) ~= 'integer' or hedef == src or not ZEX.GetPlayer(hedef) then return false end
  if yanYana(src, hedef) then return true end
  p.notify('Çok uzaksın.', 'error')
  return false
end

ZEX.RegisterCommand('mesai', hepsi, function(source)
  local p = ZEX.GetPlayer(source)
  if not p then return end
  p.setDuty(not p.job.duty)
  p.notify(p.job.duty and 'Mesaiye başladın.' or 'Mesaiden çıktın.', 'success')
end, 'Mesaiye gir veya çık')

ZEX.RegisterCommand('fatura', hepsi, function(source, args)
  local p = ZEX.GetPlayer(source)
  if not p or not mesaide(source, p.job.name) or not hedefeYakin(p, source, args.player) then return end
  if args.tutar < 1 or args.tutar > Config.EnFazlaFatura then return p.notify('Tutar 1 ile ' .. Config.EnFazlaFatura .. ' arasında olmalı.', 'error') end
  CreateThread(function()
    local ok = ZEX.CreateBill(source, args.player, args.tutar, args.aciklama, p.job.name)
    if ok then hareket(source, 'elle', 2) end
    p.notify(ok and 'Fatura kesildi.' or 'Fatura kesilemedi.', ok and 'success' or 'error')
  end)
end, 'Fatura veya ceza kes (/paybill ile ödenir)', { { name = 'player', type = 'player' }, { name = 'tutar', type = 'integer' }, { name = 'aciklama', type = 'text' } })

-- Çağrı ----------------------------------------------------------------------------------------------

local sonCagri = {}
local function cagir(src, meslekler, metin)
  local k, simdi = ZEX.GetPlayerCoords(src), GetGameTimer()
  if not k then return end
  if sonCagri[src] and simdi - sonCagri[src] < 20000 then return ZEX.Notify(src, 'Biraz bekle, çağrın iletildi.', 'error') end
  sonCagri[src] = simdi
  hareket(src, 'telefon', 4)
  local giden = 0
  for _, job in ipairs(meslekler) do
    local _, kimler = ZEX.GetOnDuty(job)
    for _, id in ipairs(kimler) do
      giden = giden + 1
      TriggerClientEvent('tq_meslekler:cagri', id, { x = k.x, y = k.y, z = k.z }, core:Ad(src), metin, src)
    end
  end
  ZEX.Notify(src, giden > 0 and 'Çağrın iletildi.' or 'Şu an mesaide kimse yok.', giden > 0 and 'success' or 'error')
end
ZEX.RegisterCommand('112', 'everyone', function(source, args)
  if source ~= 0 then cagir(source, { 'police', 'ambulance' }, args.mesaj) end
end, 'Polis ve ambulans çağır', { { name = 'mesaj', type = 'text' } })
ZEX.RegisterCommand('cagri', 'everyone', function(source, args)
  local job = cagriAdi[args.kime:lower()]
  if source == 0 then return end
  if not job then return ZEX.Notify(source, 'Kime: polis, ambulans, mekanik, taksi', 'error') end
  cagir(source, { job }, args.mesaj)
end, 'polis, ambulans, mekanik veya taksi çağır', { { name = 'kime', type = 'word' }, { name = 'mesaj', type = 'text' } })

-- Polis ----------------------------------------------------------------------------------------------

local function kelepce(src, hedef)
  local p = mesaide(src, 'police')
  if not p or not hedefeYakin(p, src, hedef) then return end
  local yeni = not ZEX.IsCuffed(hedef)
  if ZEX.SetCuffed(hedef, yeni) then
    hareket(src, 'elle', 2)
    p.notify(yeni and 'Kelepçe takıldı.' or 'Kelepçe çözüldü.', 'success')
    ZEX.Notify(hedef, yeni and 'Kelepçelendin.' or 'Kelepçen çözüldü.', 'info')
  end
end
local function ara(src, hedef)
  local p = mesaide(src, 'police')
  if not p or not hedefeYakin(p, src, hedef) then return end
  if not ZEX.IsCuffed(hedef) and not ZEX.IsDead(hedef) then return p.notify('Önce kelepçele.', 'error') end
  hareket(src, ZEX.IsDead(hedef) and 'egil' or 'elle', 3)
  p.openPlayer(hedef)
end
local oyuncu = { { name = 'player', type = 'player' } }
ZEX.RegisterCommand('kelepce', { job = 'police' }, function(source, args) kelepce(source, args.player) end, 'Yakındaki oyuncuyu kelepçele veya çöz', oyuncu)
ZEX.RegisterCommand('ustara', { job = 'police' }, function(source, args) ara(source, args.player) end, 'Kelepçeli oyuncunun üstünü ara', oyuncu)

-- Alt menüsünden gelenler: t.player hedefin numarası.
local function hedefi(t) return type(t) == 'table' and math.tointeger(tonumber(t.player)) or 0 end
RegisterNetEvent('tq_meslekler:kelepce', function(t) kelepce(source, hedefi(t)) end, { debit = 2 })
RegisterNetEvent('tq_meslekler:ara', function(t) ara(source, hedefi(t)) end, { debit = 2 })

-- Hapis: kalan saniye karakterde durur, çıkıp girmek kurtarmaz.
local mahkum = {}   -- oyuncu → kalan saniye
local function hucre() return core:Yerler('hapishane')[1] end
local function hucreyeKoy(id, yer) ZEX.Teleport(id, yer.x, yer.y, yer.z, yer.h) end
local function birak(id)
  mahkum[id] = nil
  local p, c = ZEX.GetPlayer(id), ZEX.GetStartPoint()
  if not p then return end
  p.setMeta('tq_hapis', nil)
  ZEX.Teleport(id, c.x, c.y, c.z, c.h)
  p.notify('Cezan bitti, serbestsin.', 'success', 8)
end

ZEX.RegisterCommand('hapis', { job = 'police', grade = 1 }, function(source, args)
  local p, yer = mesaide(source, 'police', 1), hucre()
  if not p then return end
  if not yer then return p.notify('Hapishane yeri yok. Yetkili: /yerekle hapishane', 'error', 8) end
  if not hedefeYakin(p, source, args.player) then return end
  if not ZEX.IsCuffed(args.player) then return p.notify('Önce kelepçele.', 'error') end
  if args.dakika < 1 or args.dakika > Config.EnFazlaHapis then return p.notify('Süre 1 ile ' .. Config.EnFazlaHapis .. ' dakika arasında olmalı.', 'error') end
  local hedef = ZEX.GetPlayer(args.player)
  mahkum[args.player] = args.dakika * 60
  hedef.setMeta('tq_hapis', args.dakika * 60)
  ZEX.SetCuffed(args.player, false)
  hucreyeKoy(args.player, yer)
  hedef.notify(('%d dakika hapis cezası aldın: %s'):format(args.dakika, args.sebep), 'error', 12)
  p.notify('Hapse gönderildi.', 'success')
end, 'Kelepçeli oyuncuyu hapse gönder', { { name = 'player', type = 'player' }, { name = 'dakika', type = 'integer' }, { name = 'sebep', type = 'text' } })

ZEX.RegisterCommand('tahliye', { 'admin', 'superadmin', 'owner', { job = 'police', grade = 2 } }, function(source, args)
  if not mahkum[args.player] then return ZEX.Notify(source, 'Bu oyuncu hapiste değil.', 'error') end
  birak(args.player)
end, 'Oyuncuyu hapisten çıkar', oyuncu)

local function hapsiOku(id)
  local p = ZEX.GetPlayer(id)
  local kalan = p and tonumber(p.getMeta('tq_hapis'))
  if kalan and kalan > 0 then mahkum[id] = math.floor(kalan) end
end
AddEventHandler('zex:playerLoaded', hapsiOku)
for _, p in ipairs(ZEX.GetPlayers()) do hapsiOku(p.source) end   -- kaynak yeniden başladıysa

CreateThread(function()
  while true do
    Wait(10000)
    local yer, bitti = hucre(), {}
    for id, kalan in pairs(mahkum) do
      local p, k = ZEX.GetPlayer(id), ZEX.GetPlayerCoords(id)
      if p and k then
        kalan = kalan - 10
        if kalan <= 0 then bitti[#bitti + 1] = id
        else
          mahkum[id] = kalan
          p.setMeta('tq_hapis', kalan)
          if yer and not p.isDead() and #(k - vector3(yer.x, yer.y, yer.z)) > 60.0 then
            hucreyeKoy(id, yer)
            p.notify(('Hapistesin. Kalan: %d dakika'):format(math.ceil(kalan / 60)), 'error')
          end
        end
      end
    end
    for _, id in ipairs(bitti) do birak(id) end
  end
end)

-- Ambulans -------------------------------------------------------------------------------------------

local calisan = {}   -- iş yapan oyuncu
-- Süre boyunca `kosul` doğru kalırsa ve oyuncu kıpırdamazsa true. Hareket adı yoksa oyunun bandaj hareketi.
local function sureli(src, saniye, kosul, ad)
  if calisan[src] then return false end
  calisan[src] = true
  if ad then hareket(src, ad, saniye)
  elseif ZexM.AddPlayerHealth then pcall(ZexM.AddPlayerHealth, src, 0, { gesture = 'bandage', seconds = saniye, always = true }, function() end) end
  local bas = ZEX.GetPlayerCoords(src)
  local bitis, tamam = GetGameTimer() + saniye * 1000, bas ~= nil
  while tamam and GetGameTimer() < bitis do
    Wait(250)
    local k = ZEX.GetPlayerCoords(src)
    tamam = k ~= nil and #(k - bas) < 2.5 and not ZEX.IsDead(src) and kosul()
  end
  calisan[src] = nil
  if ad and not tamam then hareket(src) end
  return tamam
end

local function canlandir(src, hedef)
  local p = mesaide(src, 'ambulance')
  if not p or not hedefeYakin(p, src, hedef) then return end
  if not ZEX.IsDead(hedef) then return p.notify('Bu kişi yerde değil.', 'error') end
  ZEX.HoldDeath(hedef, Config.TedaviSaniye + 3)
  p.notify('Müdahale ediyorsun, kıpırdama.', 'info')
  local tamam = sureli(src, Config.TedaviSaniye, function() return ZEX.IsDead(hedef) and yanYana(src, hedef) end, 'egil')
  if tamam and ZEX.Revive(hedef, nil, 120) then return p.notify('Hasta ayağa kalktı.', 'success') end
  ZEX.HoldDeath(hedef, 0)
  p.notify('Müdahale yarıda kaldı.', 'error')
end
local function tedavi(src, hedef)
  local p = mesaide(src, 'ambulance')
  if not p or not hedefeYakin(p, src, hedef) or ZEX.IsDead(hedef) then return end
  p.notify('Tedavi ediyorsun, kıpırdama.', 'info')
  if not sureli(src, Config.TedaviSaniye, function() return yanYana(src, hedef) end) then return p.notify('Tedavi yarıda kaldı.', 'error') end
  if ZexM.AllowHealing then ZexM.AllowHealing(hedef, 10) end
  ZexM.AddPlayerHealth(hedef, 100)
  p.notify('Hasta tedavi edildi.', 'success')
  ZEX.Notify(hedef, 'Tedavi edildin.', 'success')
end
ZEX.RegisterCommand('canlandir', { job = 'ambulance' }, function(source, args) CreateThread(function() canlandir(source, args.player) end) end, 'Yerdeki oyuncuyu kaldır', oyuncu)
ZEX.RegisterCommand('tedavi', { job = 'ambulance' }, function(source, args) CreateThread(function() tedavi(source, args.player) end) end, 'Yaralı oyuncuyu iyileştir', oyuncu)
RegisterNetEvent('tq_meslekler:canlandir', function(t) local src = source CreateThread(function() canlandir(src, hedefi(t)) end) end, { debit = 1 })
RegisterNetEvent('tq_meslekler:tedavi', function(t) local src = source CreateThread(function() tedavi(src, hedefi(t)) end) end, { debit = 1 })

-- Mekanik --------------------------------------------------------------------------------------------

local function enYakinArac(src, metre)
  local k, iyi, enAz = ZEX.GetPlayerCoords(src), nil, metre
  if not k then return nil end
  for _, v in pairs(ZexM.GetNetworkVehicles()) do
    local d = #(k - vector3(v.x, v.y, v.z))
    if d <= enAz and ZEX.SameInstanceAsVehicle(src, v.id) then iyi, enAz = v, d end
  end
  return iyi
end
local function tamir(src)
  local p = mesaide(src, 'mechanic')
  local v = p and enYakinArac(src, 6.0)
  if not p or calisan[src] then return end
  if not v then return p.notify('Yakında araç yok.', 'error') end
  for _, kim in pairs(ZexM.GetVehicleOccupants(v.id) or {}) do if kim == src then return p.notify('Önce araçtan in.', 'error') end end
  hareket(src, 'egil', Config.TamirSaniye)
  p.notify('Tamir ediliyor, kıpırdama.', 'info')
  calisan[src] = true
  local bas, bitis, tamam = ZEX.GetPlayerCoords(src), GetGameTimer() + Config.TamirSaniye * 1000, true
  while tamam and GetGameTimer() < bitis do
    Wait(250)
    local k, a = ZEX.GetPlayerCoords(src), ZexM.GetNetworkVehicle(v.id)
    tamam = k ~= nil and a ~= nil and a.key == v.key and (a.speed or 0) < 1 and #(k - bas) < 2.5 and not ZEX.IsDead(src)
  end
  calisan[src] = nil
  if not tamam then hareket(src) end
  if tamam and ZEX.RepairVehicle(v.id) then p.notify('Araç tamir edildi.', 'success') else p.notify('Tamir yarıda kaldı.', 'error') end
end
ZEX.RegisterCommand('tamir', { job = 'mechanic' }, function(source) CreateThread(function() tamir(source) end) end, 'Yakındaki aracı tamir et')
RegisterNetEvent('tq_meslekler:tamir', function() local src = source CreateThread(function() tamir(src) end) end, { debit = 1 })

-- Meslek garajı --------------------------------------------------------------------------------------

local meslekAraci, cikiyor = {}, {}   -- oyuncu → { net, key }
local function geriAl(src)
  local a = meslekAraci[src]
  if not a then return true end
  local v = ZexM.GetNetworkVehicle(a.net)
  if v and v.key == a.key then
    if next(ZexM.GetVehicleOccupants(a.net) or {}) ~= nil or not core:AracSil(a.net) then return false end
  end
  core:AnahtarAl(src, a.key)
  meslekAraci[src] = nil
  return true
end

ZEX.RegisterServerCallback('tq_meslekler:garaj', function(src)
  local p = ZEX.GetPlayer(src)
  local m, l = p and Config.Meslekler[p.job.name], {}
  for i, a in ipairs(m and m.araclar or {}) do if p.job.grade >= (a.grade or 0) then l[#l + 1] = { i = i, ad = a[2] } end end
  return l
end)
RegisterNetEvent('tq_meslekler:garajdan', function(i)
  local src = source
  local p = ZEX.GetPlayer(src)
  local m = p and Config.Meslekler[p.job.name]
  if not m or cikiyor[src] or not mesaide(src, p.job.name) then return end
  local yer = core:Yakin(src, m.garaj, 6.0)
  if not yer then return end
  if i == 0 then return p.notify(geriAl(src) and 'Araç teslim edildi.' or 'Araçta biri var.', 'info') end
  local a = math.type(i) == 'integer' and m.araclar[i]
  if not a or p.job.grade < (a.grade or 0) then return end
  if not geriAl(src) then return p.notify('Önceki aracında biri var.', 'error') end
  cikiyor[src] = true
  CreateThread(function()
    local ok, net, key = pcall(function() return core:AracCikar(src, a[1], yer) end)
    cikiyor[src] = nil
    if not ok or not net then return ZEX.Notify(src, ok and key or 'Araç çıkarılamadı.', 'error') end
    meslekAraci[src] = { net = net, key = key }
    core:AnahtarVer(src, net, key)
  end)
end, { debit = 1 })

-- İş merkezinden başvuru
RegisterNetEvent('tq_meslekler:basvur', function(job)
  local src = source
  local p, m = ZEX.GetPlayer(src), type(job) == 'string' and Config.Meslekler[job]
  if not p or not m or not m.basvuru or not core:Yakin(src, 'is_merkezi', 6.0) then return end
  if p.job.name ~= 'unemployed' then return p.notify('Önce işinden ayrıl: /resign', 'error') end
  if p.setJob(job, 0) then p.notify(m.label .. ' olarak işe alındın. /mesai ile gir çık.', 'success', 8) end
end, { debit = 1 })

AddEventHandler('playerDropped', function()
  local src = tonumber(source)
  local a = meslekAraci[src]
  if a then
    local v = ZexM.GetNetworkVehicle(a.net)
    if v and v.key == a.key and next(ZexM.GetVehicleOccupants(a.net) or {}) == nil then core:AracSil(a.net) end
  end
  meslekAraci[src], cikiyor[src], calisan[src], sonCagri[src], mahkum[src] = nil, nil, nil, nil, nil
end)
