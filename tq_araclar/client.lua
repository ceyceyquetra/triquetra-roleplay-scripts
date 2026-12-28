local function galeri()
  local g = ZEX.AwaitServerCallback('tq_araclar:galeri')
  if type(g) ~= 'table' then return end
  local satirlar = {}
  for i, k in ipairs(g.kategoriler) do satirlar[i] = { label = k.ad, count = #k.araclar } end
  if #g.benim > 0 then satirlar[#satirlar + 1] = { label = 'Aracımı sat' } end
  local _, k = ZEX.AskChoice({ title = 'Araç galerisi', list = satirlar })
  if type(k) ~= 'number' then return end
  local satis = k > #g.kategoriler
  local liste = satis and g.benim or g.kategoriler[k].araclar
  local alt = {}
  for i, a in ipairs(liste) do alt[i] = { label = a.plaka and ('%s (%s)'):format(a.ad, a.plaka) or a.ad, note = ZEX.FormatMoney(a.fiyat) } end
  local _, n = ZEX.AskChoice({ title = satis and 'Aracımı sat' or g.kategoriler[k].ad, list = alt })
  if type(n) ~= 'number' then return end
  local _, onay = ZEX.AskChoice({ title = liste[n].ad, note = ZEX.FormatMoney(liste[n].fiyat), list = { satis and 'Sat' or 'Satın al', 'Vazgeç' } })
  if onay ~= 1 then return end
  if satis then TriggerServerEvent('tq_araclar:sat', liste[n].plaka) else TriggerServerEvent('tq_araclar:satinAl', k, n) end
end

local function garaj()
  local g = ZEX.AwaitServerCallback('tq_araclar:garaj')
  if type(g) ~= 'table' then return end
  local satirlar, isler = { { label = 'Yakındaki aracımı koy' } }, { function() TriggerServerEvent('tq_araclar:park') end }
  for _, a in ipairs(g.araclar) do
    satirlar[#satirlar + 1] = { label = a.ad, note = a.disarida and 'Dışarıda' or a.plaka }
    isler[#isler + 1] = function() TriggerServerEvent('tq_araclar:cikar', a.plaka) end
  end
  for i, a in ipairs(g.kiralik) do
    satirlar[#satirlar + 1] = { label = 'Kirala: ' .. a.ad, note = ZEX.FormatMoney(a.fiyat) }
    isler[#isler + 1] = function() TriggerServerEvent('tq_araclar:kirala', i) end
  end
  local _, n = ZEX.AskChoice({ title = 'Garaj', list = satirlar })
  if type(n) == 'number' then isler[n]() end
end

AddEventHandler('tq_core:kullan', function(tur)
  if tur == 'galeri' then CreateThread(galeri) elseif tur == 'garaj' then CreateThread(garaj) end
end)
