-- Karakter hareketleri. Config.Hareketler içindeki adlarla çalışır; config.cfg'de "set 6m_animations 1" ister.
-- Sunucudan: TriggerClientEvent('tq_core:hareket', oyuncu, 'egil', saniye). Adsız gönderilirse hareketi durdurur.
local sira, oynuyor = 0, false

-- Yerde yatan, kelepçeli ya da araçtaki oyuncunun duruşuna dokunulmaz.
local function musait(ped) return not (ZEX.IsDead() or ZEX.IsCuffed() or IsEntityDead(ped) or IsPedInAnyVehicle(ped, false)) end

local function temizle()
  oynuyor = false
  local ped = PlayerPedId()
  if not musait(ped) then return end
  pcall(ClearPedSecondaryTask, ped)
  pcall(ClearPedTasks, ped)
end
local function durdur()
  sira = sira + 1
  if oynuyor then temizle() end
end

local function baslat(ped, h, saniye)
  if h.senaryo then
    TaskStartScenarioInPlace(ped, h.senaryo, 0, true)
    return true
  end
  local bitis = GetGameTimer() + 3000
  RequestAnimDict(h.sozluk)
  while not HasAnimDictLoaded(h.sozluk) do
    if GetGameTimer() > bitis then return false end
    Wait(50)
  end
  -- 49: döngü + üst gövde + yürüyebilir
  TaskPlayAnim(ped, h.sozluk, h.klip, 8.0, -8.0, saniye and math.floor(saniye * 1000) or -1, 49, 0.0)
  RemoveAnimDict(h.sozluk)
  return true
end

local function oynat(ad, saniye)
  local h = Config.Hareketler[ad]
  local ped = PlayerPedId()
  if not h or not musait(ped) then return end
  durdur()
  local benim = sira
  oynuyor = true
  CreateThread(function()
    local ok, oldu = pcall(baslat, ped, h, saniye)
    if not ok or not oldu then
      print(('tq_core: "%s" hareketi oynatılamadı: %s'):format(ad, ok and 'yüklenmedi' or tostring(oldu)))
      if benim == sira then oynuyor = false end
      return
    end
    -- Süre dolunca, oyuncu yer değiştirince, ölünce ya da araca binince biter.
    local bas, bitis = GetEntityCoords(ped), saniye and GetGameTimer() + saniye * 1000
    while benim == sira do
      Wait(200)
      if bitis and GetGameTimer() >= bitis or not musait(ped)
        or h.senaryo and #(GetEntityCoords(ped) - bas) > 1.0 then break end
    end
    if benim == sira then temizle() end
  end)
end

RegisterNetEvent('tq_core:hareket', function(ad, saniye)
  if ad then oynat(ad, saniye) else durdur() end
end)

-- /hareket: menüden seç. X bitirir.
RegisterCommand('hareket', function()
  if IsNuiFocused() or not ZEX.IsPlayerLoaded() then return end
  CreateThread(function()
    local adlar, satirlar = {}, { { label = 'Hareketi bitir', note = Config.HareketBitir } }
    for _, ad in ipairs(Config.HareketMenusu) do
      adlar[#adlar + 1] = ad
      satirlar[#satirlar + 1] = { label = Config.Hareketler[ad].ad }
    end
    local _, n = ZEX.AskChoice({ title = 'Hareketler', list = satirlar })
    if n == 1 then durdur() elseif type(n) == 'number' then oynat(adlar[n - 1]) end
  end)
end, false)
RegisterCommand('tq_hareketbitir', function() if oynuyor and not IsNuiFocused() then durdur() end end, false)
RegisterKeyMapping('tq_hareketbitir', 'Hareketi bitir', 'keyboard', Config.HareketBitir)