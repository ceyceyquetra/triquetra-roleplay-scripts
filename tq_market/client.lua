local DUKKAN = { market = true, silahci = true, polis = true, hastane = true, mekanik = true }

local function dukkan(tur)
  local d = ZEX.AwaitServerCallback('tq_market:liste', tur)
  if type(d) ~= 'table' then return end
  local satirlar, isler = {}, {}
  for _, a in ipairs(d.alis) do
    satirlar[#satirlar + 1] = { label = 'Sat: ' .. a.ad, count = a.adet, note = '+' .. ZEX.FormatMoney(a.fiyat * a.adet) }
    isler[#isler + 1] = function() TriggerServerEvent('tq_market:sat', tur, a.i) end
  end
  for _, u in ipairs(d.urunler) do
    satirlar[#satirlar + 1] = { label = u.ad, note = ZEX.FormatMoney(u.fiyat) }
    isler[#isler + 1] = function()
      local adet = ZEX.AskAmount({ title = u.ad, note = 'Tanesi ' .. ZEX.FormatMoney(u.fiyat), ok = 'Satın al', count = true, have = 50 })
      if adet then TriggerServerEvent('tq_market:al', tur, u.i, adet) end
    end
  end
  local _, n = ZEX.AskChoice({ title = d.baslik, list = satirlar })
  if type(n) == 'number' then isler[n]() end
end

local function banka()
  local b = ZEX.AwaitServerCallback('tq_market:bakiye')
  if type(b) ~= 'table' then return end
  local _, n = ZEX.AskChoice({ title = 'Banka', note = ('Nakit %s · Hesap %s'):format(ZEX.FormatMoney(b.nakit), ZEX.FormatMoney(b.banka)),
    list = { 'Para yatır', 'Para çek', 'Havale yap' } })
  if n == 1 and b.nakit > 0 then
    local t = ZEX.AskAmount({ title = 'Para yatır', ok = 'Yatır', have = b.nakit })
    if t then TriggerServerEvent('tq_market:banka', 'yatir', t) end
  elseif n == 2 and b.banka > 0 then
    local t = ZEX.AskAmount({ title = 'Para çek', ok = 'Çek', have = b.banka })
    if t then TriggerServerEvent('tq_market:banka', 'cek', t) end
  elseif n == 3 and b.banka > 0 then
    local t, kime = ZEX.AskAmount({ title = 'Havale', ok = 'Gönder', have = b.banka, reason = 'Oyuncu numarası (/id)' })
    if t then TriggerServerEvent('tq_market:banka', 'havale', t, math.tointeger(tonumber(kime))) end
  elseif type(n) == 'number' then ZEX.Notify('Bunun için paran yok.', 'error') end
end

local function belediye()
  local l = ZEX.AwaitServerCallback('tq_market:belediye')
  if type(l) ~= 'table' then return end
  local satirlar = {}
  for i, b in ipairs(l) do satirlar[i] = { label = b.ad, note = ZEX.FormatMoney(b.fiyat) } end
  local _, n = ZEX.AskChoice({ title = 'Belediye', list = satirlar })
  if type(n) == 'number' then TriggerServerEvent('tq_market:belge', n) end
end

local function giyim()
  local _, n = ZEX.AskChoice({ title = 'Giyim ve Kuaför', list = { 'Kıyafet', 'Saç ve sakal' } })
  if type(n) == 'number' then TriggerServerEvent('tq_market:giyim', n == 1 and 'clothes' or 'hair') end
end

local isler = { banka = banka, belediye = belediye, giyim = giyim }
AddEventHandler('tq_core:kullan', function(tur)
  if DUKKAN[tur] then CreateThread(function() dukkan(tur) end)
  elseif isler[tur] then CreateThread(isler[tur]) end
end)
