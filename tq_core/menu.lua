-- Menü: ZEX.AskChoice ve ZEX.AskAmount bunu kullanır (zexframework README, "Your own menu").
local cevap

local function goster(soru, ver)
  cevap = ver
  SendNUIMessage({ ac = true, soru = soru })
  SetNuiFocus(true, true)
end
local function kapat()
  cevap = nil
  SendNUIMessage({ ac = false })
  SetNuiFocus(false, false)
end

ZEX.SetMenu({ amount = goster, choice = goster, close = kapat })

-- Başka kaynaklar için: exports.tq_core:Sor(soru) cevabı bekler (thread içinde). ZEX.AskChoice'tan farkı: oyuncu yerdeyken de
-- açılır ve yazı sorabilir ({ title, ok, text = 'Ne yazılacak' }). Vazgeçilirse nil.
exports('Sor', function(soru)
  local bitis = GetGameTimer() + 500   -- önceki soru yeni kapandı: fare bir an sonra döner
  while (cevap or IsNuiFocused()) and GetGameTimer() < bitis do Wait(50) end
  if cevap or IsNuiFocused() or IsPauseMenuActive() then return nil end
  local p = promise.new()
  goster(soru, function(deger, neden) p:resolve({ deger = deger, neden = neden }) end)
  local r = Citizen.Await(p)
  return r.deger, r.neden
end)

RegisterNUICallback('cevap', function(d, tamam)
  tamam({})
  local ver = cevap
  kapat()
  if ver then ver(d.deger, d.neden) end   -- değer yoksa: vazgeçti
end)

-- Oyunun menüsü açılınca ZexM fareyi geri alır: açık soru da kapanır.
AddEventHandler('sixm:focusLost', function(kaynak)
  if kaynak ~= GetCurrentResourceName() or not cevap then return end
  local ver = cevap
  kapat()
  ver()
end)
