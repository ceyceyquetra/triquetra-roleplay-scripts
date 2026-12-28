local function mesaide(job)
  local ben = ZEX.GetPlayerData()
  return ben ~= nil and ben.job ~= nil and ben.job.name == job and ben.job.duty == true
end

-- Alt menüsü. Hak ve mesafe sunucuda yeniden kontrol edilir; aynı işlerin komutu da var.
ZEX.AddTarget({ type = 'player' }, {
  { text = 'Kelepçele / çöz', icon = 'cuffs', condition = function() return mesaide('police') end, serverEvent = 'tq_meslekler:kelepce' },
  { text = 'Üstünü ara', icon = 'search', condition = function() return mesaide('police') end, serverEvent = 'tq_meslekler:ara' },
  { text = 'Kaldır (ilk yardım)', icon = 'heart', condition = function() return mesaide('ambulance') end, serverEvent = 'tq_meslekler:canlandir' },
  { text = 'Tedavi et', icon = 'heart', condition = function() return mesaide('ambulance') end, serverEvent = 'tq_meslekler:tedavi' },
})
ZEX.AddTarget({ type = 'vehicle' }, { text = 'Tamir et (mekanik)', icon = 'wrench', distance = 3.5,
  condition = function() return mesaide('mechanic') end, serverEvent = 'tq_meslekler:tamir' })

-- Çağrı: bildirim ve iki dakikalık harita işareti
RegisterNetEvent('tq_meslekler:cagri', function(yer, kim, metin, numara)
  ZEX.Notify(metin, 'announce', 12, ('Çağrı: %s [%d]'):format(kim, numara))
  local b = ZEX.CreateBlip({ name = 'Çağrı: ' .. kim, coords = vector3(yer.x, yer.y, yer.z), color = 2, category = 1 })
  if b then SetTimeout(120000, function() ZEX.RemoveBlip(b) end) end
end)

-- Teslimat işleri ------------------------------------------------------------------------------------

local nokta, isaret
RegisterNetEvent('tq_meslekler:hedef', function(h)
  if nokta then ZEX.RemovePoint(nokta) nokta = nil end
  if isaret then ZEX.RemoveBlip(isaret) isaret = nil end
  if not h then return end
  local yer = vector3(h.x, h.y, h.z)
  isaret = ZEX.CreateBlip({ name = h.ad, coords = yer, color = 5, category = 1 })
  if h.donus then return end   -- depoda işin kendi menüsü var
  nokta = ZEX.AddPoint({ coords = yer, text = h.yazi, icon = 'box', distance = 4.0, action = function() TriggerServerEvent('tq_meslekler:teslim') end })
  ZEX.Notify(('Hedef %d/%d: %s. Haritada işaretli.'):format(h.sira, h.toplam, h.ad), 'info', 10)
end)

local function is(tur)
  local c = ZEX.AwaitServerCallback('tq_meslekler:is', tur)
  if type(c) ~= 'table' then return end
  if c.aktif then
    local _, n = ZEX.AskChoice({ title = c.ad, list = { 'Aracı teslim et ve işi bitir', 'Devam et' } })
    if n == 1 then TriggerServerEvent('tq_meslekler:isBitir') end
    return
  end
  local _, n = ZEX.AskChoice({ title = c.ad, note = ('%d teslimat · depozito %s'):format(c.durak, ZEX.FormatMoney(c.depozito)), list = { 'İşe başla', 'Vazgeç' } })
  if n == 1 then TriggerServerEvent('tq_meslekler:isBasla', tur) end
end

local function isMerkezi()
  local _, n = ZEX.AskChoice({ title = 'İş merkezi', list = {
    { label = 'Kurye işi', note = 'Serbest' }, { label = 'Mekanik ol', note = 'Meslek' }, { label = 'Taksi şoförü ol', note = 'Meslek' },
  } })
  if n == 1 then is('kurye')
  elseif n == 2 then TriggerServerEvent('tq_meslekler:basvur', 'mechanic')
  elseif n == 3 then TriggerServerEvent('tq_meslekler:basvur', 'taxi') end
end

local function garaj()
  local l = ZEX.AwaitServerCallback('tq_meslekler:garaj')
  if type(l) ~= 'table' then return end
  local satirlar = { { label = 'Aracı teslim et' } }
  for _, a in ipairs(l) do satirlar[#satirlar + 1] = { label = a.ad } end
  local _, n = ZEX.AskChoice({ title = 'Meslek garajı', list = satirlar })
  if type(n) == 'number' then TriggerServerEvent('tq_meslekler:garajdan', n == 1 and 0 or l[n - 1].i) end
end

local isler = {
  is_merkezi = isMerkezi, kargo = function() is('kargo') end, paranakli = function() is('paranakli') end,
  balik = function() TriggerServerEvent('tq_meslekler:balik') end,
  polis_garaj = garaj, hastane_garaj = garaj, mekanik_garaj = garaj, taksi_garaj = garaj,
}
AddEventHandler('tq_core:kullan', function(tur)
  if isler[tur] then CreateThread(isler[tur]) end
end)
