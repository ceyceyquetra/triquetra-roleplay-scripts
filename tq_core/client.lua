-- Mekanları gösterir. Birine basılınca "tq_core:kullan" (tür, id) olayı gelir; işi ilgili kaynak yapar.
local noktalar, isaretler = {}, {}

local function mesaide(job)
  local ben = ZEX.GetPlayerData()
  return ben ~= nil and ben.job ~= nil and ben.job.name == job and ben.job.duty == true
end

RegisterNetEvent('tq_core:yerler', function(yerler)
  for _, id in ipairs(noktalar) do ZEX.RemovePoint(id) end
  for _, b in ipairs(isaretler) do ZEX.RemoveBlip(b) end
  noktalar, isaretler = {}, {}
  for _, y in ipairs(yerler) do
    local t = Config.Turler[y.tur]
    if t and t.text then
      noktalar[#noktalar + 1] = ZEX.AddPoint({
        coords = vector3(y.x, y.y, y.z), text = t.text, icon = t.icon, distance = 3.0,
        condition = t.job and function() return mesaide(t.job) end or nil,
        action = function() TriggerEvent('tq_core:kullan', y.tur, y.id) end,
      })
    end
    if t and t.blip then
      isaretler[#isaretler + 1] = ZEX.CreateBlip({ name = t.label, coords = vector3(y.x, y.y, y.z),
        icon = t.blip.icon, color = t.blip.color, category = t.blip.category, shortRange = true })
    end
  end
end)

CreateThread(function()
  while not ZEX.IsPlayerLoaded() do Wait(500) end
  TriggerServerEvent('tq_core:iste')
end)

-- Araç çıkarma: sunucu ister, sonucu yine sunucu kontrol eder.
local function olustur(model, cikis, plaka)
  local gorunum = model:find('_preset%d*$') ~= nil
  local kod = gorunum and model or GetHashKey(model)
  if not gorunum and IsModelInCdimage(kod) == false then return 0 end
  RequestModel(kod)
  if not gorunum then
    local bitis = GetGameTimer() + 25000
    while not HasModelLoaded(kod) do
      if GetGameTimer() > bitis then SetModelAsNoLongerNeeded(kod) return 0 end
      Wait(50)
    end
  end
  local ped = PlayerPedId()
  local p, h = GetEntityCoords(ped), GetEntityHeading(ped)
  local x, y, z
  if cikis then
    x, y, z, h = cikis.x, cikis.y, cikis.z, cikis.h or h
  else
    x, y, z = p.x - math.sin(math.rad(h)) * 5.0, p.y + math.cos(math.rad(h)) * 5.0, p.z
  end
  local bulundu, zemin = GetGroundZFor_3dCoord(x, y, z + 3.0, false)
  z = bulundu and math.abs(zemin - z) < 10.0 and zemin or z - 1.0
  local arac = CreateVehicle(kod, x, y, z, h, true, false)
  SetModelAsNoLongerNeeded(kod)
  if not arac or arac == 0 then return 0 end
  SetVehicleOnGroundProperly(arac)
  local plakaYaz = plaka and ZexM.SetVehiclePlateText
  if plakaYaz then pcall(plakaYaz, arac, plaka) end
  SetPedIntoVehicle(ped, arac, -1)
  local net = ZexM.GetVehicleNetworkId(arac)
  if net == 0 and ZexM.NetworkRegisterVehicle then ZexM.NetworkRegisterVehicle(arac) end
  local bitis = GetGameTimer() + 6000
  while net == 0 and GetGameTimer() < bitis do
    Wait(100)
    net = ZexM.GetVehicleNetworkId(arac)
  end
  if net == 0 then DeleteVehicle(arac) end
  return net
end

RegisterNetEvent('tq_core:arac', function(istek, model, cikis, plaka)
  CreateThread(function()
    ZEX.Notify('Araç hazırlanıyor...', 'info', 4)
    local ok, net = pcall(olustur, model, cikis, plaka)
    if not ok then print('tq_core: ' .. tostring(net)) end
    TriggerServerEvent('tq_core:aracHazir', istek, ok and net or 0)
  end)
end)
