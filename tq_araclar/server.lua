local core = exports.tq_core

local mesgul = {}   -- oyuncu → true: bir işlemi sürüyor (çift alım ve çift çıkarma olmaz)
local kiralik = {}  -- oyuncu → { net, key }

-- Oyuncu bu mekanın yanında ve boşta ise işi yapar.
local function yap(src, tur, is)
  local p = ZEX.GetPlayer(src)
  if not p or mesgul[src] or p.isDead() or p.isCuffed() then return end
  local yer = core:Yakin(src, tur, 6.0)
  if not yer then return end
  mesgul[src] = true
  CreateThread(function()
    local ok, hata = pcall(is, p, yer)
    mesgul[src] = nil
    if not ok then
      print('^1tq_araclar: ' .. tostring(hata) .. '^7')
      ZEX.Notify(src, 'Bir hata oldu.', 'error')
    end
  end)
end
AddEventHandler('playerDropped', function()
  local src = tonumber(source)
  mesgul[src] = nil
  kiralik[src] = nil
end)

local fiyatlar, adlar = {}, {}
for _, k in ipairs(Config.Galeri) do for _, a in ipairs(k.araclar) do fiyatlar[a[1]], adlar[a[1]] = a[3], a[2] end end

local function disarida(key) return key ~= nil and (ZexM.GetVehicleFromKey(key) or 0) ~= 0 end
local function bul(src, plaka)
  for _, a in ipairs(ZEX.GetOwnedVehicles(src)) do if a.plate == plaka then return a end end
end

-- Galeri ---------------------------------------------------------------------------------------------

ZEX.RegisterServerCallback('tq_araclar:galeri', function(src)
  local l = {}
  for i, k in ipairs(Config.Galeri) do
    l[i] = { ad = k.ad, araclar = {} }
    for n, a in ipairs(k.araclar) do l[i].araclar[n] = { ad = a[2], fiyat = a[3] } end
  end
  local benim = {}
  for _, a in ipairs(ZEX.GetOwnedVehicles(src)) do
    if fiyatlar[a.model] then
      benim[#benim + 1] = { plaka = a.plate, ad = adlar[a.model], fiyat = math.floor(fiyatlar[a.model] * Config.SatisOrani) }
    end
  end
  return { kategoriler = l, benim = benim }
end)

RegisterNetEvent('tq_araclar:satinAl', function(k, n)
  local src = source
  local a = math.type(k) == 'integer' and math.type(n) == 'integer' and Config.Galeri[k] and Config.Galeri[k].araclar[n]
  if not a then return end
  yap(src, 'galeri', function(p)
    if #ZEX.GetOwnedVehicles(src) >= Config.EnFazlaArac then return p.notify('Garajında yer kalmadı.', 'error') end
    local hesap = core:Ode(src, a[3], 'galeri ' .. a[1])
    if not hesap then return p.notify('Paran yetmiyor.', 'error') end
    local ok, plaka = ZEX.AddOwnedVehicle(src, a[1], nil, {})
    if not ok then
      core:Iade(src, hesap, a[3], 'iade ' .. a[1])
      return p.notify('Araç kaydedilemedi, paran iade edildi.', 'error')
    end
    p.notify(('%s senin. Plaka %s, garajdan alabilirsin.'):format(a[2], plaka), 'success', 10)
  end)
end, { debit = 1 })

RegisterNetEvent('tq_araclar:sat', function(plaka)
  local src = source
  if type(plaka) ~= 'string' then return end
  yap(src, 'galeri', function(p)
    local a = bul(src, plaka)
    local fiyat = a and fiyatlar[a.model]
    if not fiyat then return end
    if disarida(a.key) then return p.notify('Önce aracı garaja koy.', 'error') end
    if not ZEX.RemoveOwnedVehicle(plaka) then return p.notify('Satılamadı.', 'error') end
    p.addAccountMoney('bank', math.floor(fiyat * Config.SatisOrani), 'arac satisi ' .. plaka)
    if a.key then core:AnahtarAl(src, a.key) end
    p.notify(adlar[a.model] .. ' satıldı.', 'success')
  end)
end, { debit = 1 })

-- Garaj ----------------------------------------------------------------------------------------------

ZEX.RegisterServerCallback('tq_araclar:garaj', function(src)
  local l, kira = {}, {}
  for _, a in ipairs(ZEX.GetOwnedVehicles(src)) do
    l[#l + 1] = { plaka = a.plate, ad = adlar[a.model] or a.model, disarida = disarida(a.key) }
  end
  for i, a in ipairs(Config.Kiralik) do kira[i] = { ad = a[2], fiyat = a[3] } end
  return { araclar = l, kiralik = kira }
end)

RegisterNetEvent('tq_araclar:cikar', function(plaka)
  local src = source
  if type(plaka) ~= 'string' then return end
  yap(src, 'garaj', function(p, yer)
    local a = bul(src, plaka)
    if not a then return end
    if disarida(a.key) then return p.notify('Bu araç zaten dışarıda.', 'error') end
    local net, key = core:AracCikar(src, a.model, yer, plaka)
    if not net then return p.notify(key, 'error') end
    local ok, neden = ZEX.LinkVehicle(plaka, net)
    if not ok then
      core:AracSil(net)
      return p.notify('Araç çıkarılamadı (' .. tostring(neden) .. ').', 'error')
    end
    ZEX.SetVehicleStored(plaka, false)
    core:AnahtarVer(src, net, a.key or key)   -- LinkVehicle araca eski anahtarını geri verdi
  end)
end, { debit = 1 })

RegisterNetEvent('tq_araclar:park', function()
  local src = source
  yap(src, 'garaj', function(p, yer)
    local benim = {}
    for _, a in ipairs(ZEX.GetOwnedVehicles(src)) do if a.key then benim[a.key] = a.plate end end
    local kira = kiralik[src]
    local merkez, iyi, enAz = yer.cikis or yer, nil, 30.0
    for _, v in pairs(ZexM.GetNetworkVehicles()) do
      if v.key and (benim[v.key] or kira and kira.key == v.key) then
        local d = #(vector3(v.x, v.y, v.z) - vector3(merkez.x, merkez.y, merkez.z))
        if d < enAz then iyi, enAz = v, d end
      end
    end
    if not iyi then return p.notify('30 metre içinde aracın yok.', 'error') end
    if next(ZexM.GetVehicleOccupants(iyi.id) or {}) ~= nil then return p.notify('Araçta biri var.', 'error') end
    if not core:AracSil(iyi.id) then return p.notify('Araç alınamadı, tekrar dene.', 'error') end
    if benim[iyi.key] then ZEX.SetVehicleStored(benim[iyi.key], true)
    else
      core:AnahtarAl(src, iyi.key)
      kiralik[src] = nil
    end
    p.notify('Araç garaja kondu.', 'success')
  end)
end, { debit = 1 })

RegisterNetEvent('tq_araclar:kirala', function(i)
  local src = source
  local a = math.type(i) == 'integer' and Config.Kiralik[i]
  if not a then return end
  yap(src, 'garaj', function(p, yer)
    local eski = kiralik[src]
    if eski and disarida(eski.key) then return p.notify('Zaten kiralık aracın var, önce onu getir.', 'error') end
    if eski then core:AnahtarAl(src, eski.key) kiralik[src] = nil end
    local hesap = core:Ode(src, a[3], 'kiralik ' .. a[1])
    if not hesap then return p.notify('Paran yetmiyor.', 'error') end
    local net, key = core:AracCikar(src, a[1], yer)
    if not net then
      core:Iade(src, hesap, a[3], 'iade kiralik')
      return p.notify(key, 'error')
    end
    kiralik[src] = { net = net, key = key }
    core:AnahtarVer(src, net, key)
  end)
end, { debit = 1 })
