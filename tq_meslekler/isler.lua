-- Herkesin yapabildiği işler: kurye, kargo, para nakli, balıkçılık.
-- Hedefi, mesafeyi, süreyi ve ücreti sunucu bilir; istemci yalnızca "vardım" der.
local core = exports.tq_core
local aktif, basliyor = {}, {}   -- oyuncu → iş

local function adresler()
  local l = {}
  for _, a in ipairs(Config.Adresler) do l[#l + 1] = { ad = a[1], yer = vector3(a[2], a[3], a[4]) } end
  for i, y in ipairs(core:Yerler('teslimat')) do l[#l + 1] = { ad = 'Adres ' .. i, yer = vector3(y.x, y.y, y.z) } end
  return l
end

-- Bulunulan yere en yakın 6 adresten biri; dibindeki ve son ikisi hariç.
local function yeniHedef(is, konum)
  local l = {}
  for _, a in ipairs(adresler()) do
    local d = #(a.yer - konum)
    if d > 150.0 and a.ad ~= is.son and a.ad ~= is.oncekiSon then l[#l + 1] = { ad = a.ad, yer = a.yer, d = d } end
  end
  table.sort(l, function(x, y) return x.d < y.d end)
  if #l == 0 then return false end
  local s = l[math.random(math.min(6, #l))]
  is.oncekiSon, is.son = is.son, s.ad
  is.hedef, is.mesafe, is.zaman = s.yer, s.d, GetGameTimer()
  return s.ad
end

local function hedefGonder(src, is, ad)
  TriggerClientEvent('tq_meslekler:hedef', src, { ad = ad, x = is.hedef.x, y = is.hedef.y, z = is.hedef.z, yazi = is.c.yazi, sira = is.sira, toplam = is.c.durak })
end

-- İşi kapatır. Araç depoya yakınsa depozito döner.
local function bitir(src, donen)
  local is = aktif[src]
  if not is then return end
  aktif[src] = nil
  local v = ZexM.GetNetworkVehicle(is.net)
  local saglam = v ~= nil and v.key == is.key
  local yakinda = donen and saglam and #(vector3(v.x, v.y, v.z) - is.depo) < 40.0
  if saglam then core:AracSil(is.net) end
  local p = ZEX.GetPlayer(src)
  if not p then return end
  core:AnahtarAl(src, is.key)
  TriggerClientEvent('tq_meslekler:hedef', src, nil)
  if yakinda then core:Iade(src, is.hesap, is.c.depozito, 'depozito') end
  p.notify(('%s bitti. Kazanç: %s%s'):format(is.c.ad, ZEX.FormatMoney(is.kazanc), yakinda and ', depozito geri verildi.' or ', depozito yandı.'), 'money', 10)
end

ZEX.RegisterServerCallback('tq_meslekler:is', function(src, tur)
  local c = type(tur) == 'string' and Config.Isler[tur]
  if not c then return nil end
  return { ad = c.ad, depozito = c.depozito, durak = c.durak, aktif = aktif[src] ~= nil }
end)

RegisterNetEvent('tq_meslekler:isBasla', function(tur)
  local src = source
  local c, p = type(tur) == 'string' and Config.Isler[tur], ZEX.GetPlayer(src)
  if not c or not p or p.isDead() or p.isCuffed() or aktif[src] or basliyor[src] then return end
  local yer = core:Yakin(src, c.yer, 6.0)
  if not yer then return end
  local hesap = core:Ode(src, c.depozito, 'depozito ' .. tur)
  if not hesap then return p.notify('Depozito için paran yetmiyor: ' .. ZEX.FormatMoney(c.depozito), 'error') end
  basliyor[src] = true
  CreateThread(function()
    local ok, net, key = pcall(function() return core:AracCikar(src, c.arac, yer) end)
    basliyor[src] = nil
    if not ok or not net then
      core:Iade(src, hesap, c.depozito, 'depozito')
      return ZEX.Notify(src, ok and key or 'İş başlatılamadı.', 'error')
    end
    if not ZEX.GetPlayer(src) then return core:AracSil(net) end
    local depo = vector3(yer.x, yer.y, yer.z)
    local is = { tur = tur, c = c, net = net, key = key, hesap = hesap, depo = depo, sira = 1, kazanc = 0 }
    aktif[src] = is
    core:AnahtarVer(src, net, key)
    local ad = yeniHedef(is, depo)
    if ad then hedefGonder(src, is, ad) else bitir(src, true) end
  end)
end, { debit = 1 })

RegisterNetEvent('tq_meslekler:teslim', function()
  local src = source
  local is, p, k = aktif[src], ZEX.GetPlayer(src), ZEX.GetPlayerCoords(src)
  if not is or not p or not k or not is.hedef or p.isDead() then return end
  if #(k - is.hedef) > 8.0 then return p.notify('Teslimat noktasında değilsin.', 'error') end
  if GetGameTimer() - is.zaman < is.mesafe / Config.EnHizli * 1000 then return p.notify('Bu kadar çabuk gelmiş olamazsın.', 'error') end
  local ucret = math.floor(is.c.taban + is.mesafe / 1000 * is.c.km)
  is.hedef = nil
  is.kazanc = is.kazanc + ucret
  p.addMoney(ucret, 'is ' .. is.tur)
  TriggerClientEvent('tq_core:hareket', src, is.c.hareket, 2)
  p.notify('Teslim edildi: ' .. ZEX.FormatMoney(ucret), 'money')
  is.sira = is.sira + 1
  local ad = is.sira <= is.c.durak and yeniHedef(is, k)
  if ad then return hedefGonder(src, is, ad) end
  TriggerClientEvent('tq_meslekler:hedef', src, { ad = 'Depo', x = is.depo.x, y = is.depo.y, z = is.depo.z, donus = true })
  p.notify('Teslimatlar bitti. Aracı depoya getir, depoziton geri verilsin.', 'info', 10)
end, { debit = 2 })

RegisterNetEvent('tq_meslekler:isBitir', function()
  local src = source
  local is = aktif[src]
  if is and core:Yakin(src, is.c.yer, 6.0) then bitir(src, true) end
end, { debit = 1 })
ZEX.RegisterCommand('isbirak', 'everyone', function(source)
  if aktif[source] then bitir(source, false) else ZEX.Notify(source, 'Aktif bir işin yok.', 'error') end
end, 'Teslimat işini bırak (depozito yanar)')

-- Balıkçılık -----------------------------------------------------------------------------------------

local tutan = {}
RegisterNetEvent('tq_meslekler:balik', function()
  local src, B = source, Config.Balik
  local p, yer = ZEX.GetPlayer(src), core:Yakin(src, 'balik', 6.0)
  if not p or not yer or tutan[src] or p.isDead() or p.isCuffed() then return end
  if p.getItemCount(B.olta) < 1 then return p.notify('Olta lazım. Markette satılıyor.', 'error') end
  tutan[src] = true
  p.notify('Oltayı attın, bekle...', 'info', B.saniye)
  TriggerClientEvent('tq_core:hareket', src, 'bekle', B.saniye)
  SetTimeout(B.saniye * 1000, function()
    tutan[src] = nil
    if not ZEX.GetPlayer(src) or p.isDead() or not core:Yakin(src, 'balik', 8.0) or p.getItemCount(B.olta) < 1 then return end
    local zar = math.random(100)
    for _, s in ipairs(B.sonuc) do
      zar = zar - s[2]
      if zar <= 0 then
        if p.addItem(s[1], 1) then return p.notify((ZEX.GetItems()[s[1]] or { label = s[1] }).label .. ' tuttun!', 'success') end
        return p.notify('Daha fazla balık taşıyamazsın.', 'error')
      end
    end
    p.notify('Kaçırdın.', 'info')
  end)
end, { debit = 1 })

AddEventHandler('playerDropped', function()
  local src = tonumber(source)
  local is = aktif[src]
  if is then
    local v = ZexM.GetNetworkVehicle(is.net)
    if v and v.key == is.key then core:AracSil(is.net) end
  end
  aktif[src], basliyor[src], tutan[src] = nil, nil, nil
end)
