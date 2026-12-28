local core = exports.tq_core

-- Marketin aldığı balıklar (tq_meslekler tutturur, burada satılır).
ZEX.RegisterItem('istavrit', { label = 'İstavrit', weight = 200, max = 40 })
ZEX.RegisterItem('levrek', { label = 'Levrek', weight = 600, max = 20 })
ZEX.RegisterItem('orkinos', { label = 'Orkinos', weight = 2500, max = 6 })

local function etiket(ad)
  local e = ZEX.GetItems()[ad]
  return e and e.label or nil
end

-- Bu oyuncu bu dükkanı şu an kullanabilir mi? Oyuncuyu ve dükkanı verir.
local function dukkanda(src, tur)
  local d, p = type(tur) == 'string' and Config.Dukkanlar[tur], ZEX.GetPlayer(src)
  if not d or not p or p.isDead() or p.isCuffed() or not core:Yakin(src, tur, 6.0) then return nil end
  if d.job and not (p.hasJob(d.job) and p.job.duty) then
    p.notify('Bunun için mesaide olmalısın.', 'error')
    return nil
  end
  return p, d
end

ZEX.RegisterServerCallback('tq_market:liste', function(src, tur)
  local p, d = dukkanda(src, tur)
  if not p then return nil end
  if d.ruhsat and not ZEX.HasLicense(src, d.ruhsat) then
    p.notify('Silah ruhsatın yok. Belediyeden alabilirsin.', 'error', 8)
    return nil
  end
  local l, alis = {}, {}
  for i, u in ipairs(d.urunler) do
    local ad = etiket(u[1])
    if ad and p.job.grade >= (u.grade or 0) or ad and not u.grade then l[#l + 1] = { i = i, ad = ad, fiyat = u[2] } end
  end
  for i, u in ipairs(d.alis or {}) do
    local adet = p.getItemCount(u[1])
    if adet > 0 then alis[#alis + 1] = { i = i, ad = etiket(u[1]) or u[1], fiyat = u[2], adet = adet } end
  end
  return { baslik = d.baslik, urunler = l, alis = alis }
end)

RegisterNetEvent('tq_market:al', function(tur, i, adet)
  local src = source
  local p, d = dukkanda(src, tur)
  if not p or math.type(i) ~= 'integer' or math.type(adet) ~= 'integer' or adet < 1 or adet > Config.EnFazla then return end
  local u = d.urunler[i]
  if not u or u.grade and p.job.grade < u.grade then return end
  if d.ruhsat and not ZEX.HasLicense(src, d.ruhsat) then return end
  if not p.canCarryItem(u[1], adet) then return p.notify('Bu kadarını taşıyamazsın.', 'error') end
  local tutar = u[2] * adet
  local hesap = core:Ode(src, tutar, 'market ' .. u[1])
  if not hesap then return p.notify('Paran yetmiyor.', 'error') end
  if not p.addItem(u[1], adet) then
    core:Iade(src, hesap, tutar, 'iade ' .. u[1])
    return p.notify('Üstünde yer yok.', 'error')
  end
  p.notify(('%d x %s alındı.'):format(adet, etiket(u[1]) or u[1]), 'success')
end, { debit = 3 })

RegisterNetEvent('tq_market:sat', function(tur, i)
  local src = source
  local p, d = dukkanda(src, tur)
  local u = p and d.alis and math.type(i) == 'integer' and d.alis[i]
  if not u then return end
  local adet = p.getItemCount(u[1])
  if adet < 1 or not p.removeItem(u[1], adet) then return end
  p.addMoney(u[2] * adet, 'satis ' .. u[1])
  p.notify(('%d x %s satıldı: %s'):format(adet, etiket(u[1]) or u[1], ZEX.FormatMoney(u[2] * adet)), 'success')
end, { debit = 2 })

-- Banka ----------------------------------------------------------------------------------------------

local function bankada(src)
  local p = ZEX.GetPlayer(src)
  return p and not p.isDead() and core:Yakin(src, 'banka', 6.0) and p or nil
end
ZEX.RegisterServerCallback('tq_market:bakiye', function(src)
  local p = bankada(src)
  return p and { nakit = p.getMoney(), banka = p.getAccountMoney('bank') } or nil
end)

RegisterNetEvent('tq_market:banka', function(islem, tutar, kime)
  local src = source
  local p = bankada(src)
  if not p or math.type(tutar) ~= 'integer' or tutar < 1 then return end
  if islem == 'havale' then
    if math.type(kime) ~= 'integer' or kime == src or not ZEX.GetPlayer(kime) then return p.notify('Bu numarada oyuncu yok.', 'error') end
    if not p.payPlayer(kime, 'bank', tutar, 'havale') then return p.notify('Havale yapılamadı, bakiyeni kontrol et.', 'error') end
    ZEX.Notify(kime, 'Hesabına havale geldi: ' .. ZEX.FormatMoney(tutar), 'money', 8)
    return p.notify('Havale gönderildi.', 'success')
  end
  local yol = ({ yatir = { 'money', 'bank' }, cek = { 'bank', 'money' } })[islem]
  if not yol then return end
  if not p.removeAccountMoney(yol[1], tutar, 'banka ' .. islem) then return p.notify('Paran yetmiyor.', 'error') end
  if not p.addAccountMoney(yol[2], tutar, 'banka ' .. islem) then
    p.addAccountMoney(yol[1], tutar, 'iade')
    return p.notify('İşlem yapılamadı.', 'error')
  end
  p.notify('Banka bakiyen: ' .. ZEX.FormatMoney(p.getAccountMoney('bank')), 'money')
end, { debit = 2 })

-- Belediye -------------------------------------------------------------------------------------------

ZEX.RegisterServerCallback('tq_market:belediye', function()
  local l = {}
  for i, b in ipairs(Config.Belediye) do l[i] = { ad = b.ad, fiyat = b.fiyat } end
  return l
end)

RegisterNetEvent('tq_market:belge', function(i)
  local src = source
  local p, b = ZEX.GetPlayer(src), math.type(i) == 'integer' and Config.Belediye[i]
  if not p or not b or p.isDead() or not core:Yakin(src, 'belediye', 6.0) then return end
  if p.getItemCount(b.item) > 0 then return p.notify('Bu belge zaten üstünde.', 'error') end
  if not p.canCarryItem(b.item, 1) then return p.notify('Üstünde yer yok.', 'error') end
  local hesap = core:Ode(src, b.fiyat, 'belediye ' .. b.item)
  if not hesap then return p.notify('Paran yetmiyor.', 'error') end
  if not p.addItem(b.item, 1) then
    core:Iade(src, hesap, b.fiyat, 'iade ' .. b.item)
    return p.notify('Üstünde yer yok.', 'error')
  end
  if b.lisans and not ZEX.HasLicense(src, b.lisans) then ZEX.AddLicense(src, b.lisans) end
  p.notify(b.ad .. ' verildi.', 'success')
end, { debit = 2 })

-- Giyim ----------------------------------------------------------------------------------------------

local giyinen = {}   -- oyuncu → tür: ekranı bu dükkan açtı
RegisterNetEvent('tq_market:giyim', function(tur)
  local src = source
  local p, fiyat = ZEX.GetPlayer(src), type(tur) == 'string' and Config.Giyim[tur]
  if not p or not fiyat or p.isDead() or not core:Yakin(src, 'giyim', 6.0) then return end
  if p.getMoney() < fiyat and p.getAccountMoney('bank') < fiyat then return p.notify('Paran yetmiyor.', 'error') end
  if not exports.zex_character:OpenShop(src, tur) then return p.notify('Şu an açılamıyor.', 'error') end
  giyinen[src] = tur
end, { debit = 1 })
AddEventHandler('zex_character:shop', function(src, tur)
  if giyinen[src] ~= tur then return end
  giyinen[src] = nil
  core:Ode(src, Config.Giyim[tur], 'giyim')
end)
AddEventHandler('playerDropped', function() giyinen[tonumber(source)] = nil end)

-- Yeni karakterin ilk eşyaları -----------------------------------------------------------------------

AddEventHandler('zex:playerLoaded', function(src)
  local p = ZEX.GetPlayer(src)
  if not p or p.getMeta('tq_ilk') then return end
  p.setMeta('tq_ilk', true)
  for _, e in ipairs(Config.IlkGiris) do p.addItem(e[1], e[2]) end
end)
