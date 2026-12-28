-- Admin menüsü. Seçilen her şey bir ZEX komutu olarak sunucuya gider; hakkı yoksa sunucu reddeder.
local core = exports.tq_core
local acik, H = false, {}   -- H: bu yetkilinin hakları, menü her açıldığında yeniden sorulur

local function komut(...)
  local l = { ... }
  for i, v in ipairs(l) do l[i] = tostring(v) end
  ExecuteCommand(table.concat(l, ' '))
end
local function sor(soru) return core:Sor(soru) end
local function yaz(baslik, ne) return sor({ title = baslik, ok = 'Tamam', text = ne }) end
local function sayi(baslik, adet)
  local n = math.tointeger(tonumber((sor({ title = baslik, ok = 'Tamam', count = adet }))))
  return n and n > 0 and n or nil
end

-- satirlar(): { { yazı, iş, not, hak } } listesi. İş 'kapat' döndürürse bütün menü kapanır; Esc bir geri gider.
local function menu(baslik, satirlar, aciklama)
  while true do
    local gorunen, isler = {}, {}
    for _, s in ipairs(satirlar()) do
      if not s.hak or H[s.hak] then
        gorunen[#gorunen + 1] = { label = s[1], note = s[3] }
        isler[#isler + 1] = s[2]
      end
    end
    if #gorunen == 0 then return ZEX.Notify('Burada yetkin olan bir işlem yok.', 'error') end
    local n = sor({ title = baslik, note = aciklama, list = gorunen })
    if type(n) ~= 'number' or not isler[n] then return end
    if isler[n]() == 'kapat' then return 'kapat' end
  end
end
-- Bir liste gösterir, seçilen satırı verir.
local function sec(baslik, liste, etiket, notu)
  local l = {}
  for i, v in ipairs(liste) do l[i] = { label = etiket(v), note = notu and notu(v) or nil } end
  if #l == 0 then ZEX.Notify('Liste boş.', 'error') return nil end
  local n = sor({ title = baslik, list = l })
  return type(n) == 'number' and liste[n] or nil
end
local function ikinci(v) return v[2] end

-- Oyuncu ---------------------------------------------------------------------------------------------

local function meslekVer(o)
  local l = ZEX.AwaitServerCallback('tq_admin:meslekler')
  local m = type(l) == 'table' and sec('Meslek: ' .. o.ad, l, function(j) return j.etiket end)
  if not m then return end
  local r = #m.rutbeler == 1 and m.rutbeler[1]
    or sec(m.etiket, m.rutbeler, function(g) return g.etiket end, function(g) return 'Maaş ' .. ZEX.FormatMoney(g.maas) end)
  if r then komut('setjob', o.id, m.ad, r.no) end
end

local function para(o, ne)
  local hesap = sec('Hangi hesap', { { 'money', 'Nakit' }, { 'bank', 'Banka' } }, ikinci)
  local n = hesap and sayi(ne == 'givemoney' and 'Ne kadar verilsin' or 'Ne kadar alınsın')
  if n then komut(ne, o.id, hesap[1], n) end
end

local function esyaVer(o)
  local aranan = yaz('Eşya ara', 'Örnek: su, pistol, telefon')
  if not aranan or aranan == '' then return end
  local e = sec('Sonuçlar', ZEX.AwaitServerCallback('tq_admin:esyalar', aranan) or {}, function(i) return i.etiket end, function(i) return i.ad end)
  local n = e and sayi(e.etiket, true)
  if n then komut('giveitem', o.id, e.ad, n) end
end

local function onay(ne, is)
  local v = sec(ne, { { true, 'Evet' }, { false, 'Vazgeç' } }, ikinci)
  if v and v[1] then is() end
end

local function oyuncu(o, ben)
  return menu(ben and 'Kendim' or ('%s [%d]'):format(o.ad, o.id), function()
    local s = {
      { 'Meslek ver', function() meslekVer(o) end, o.meslek, hak = 'setjob' },
      { 'İyileştir', function() komut('heal', o.id) end, hak = 'heal' },
      { 'Ayağa kaldır', function() komut('revive', o.id) end, hak = 'revive' },
      { 'Para ver', function() para(o, 'givemoney') end, hak = 'givemoney' },
      { 'Para al', function() para(o, 'removemoney') end, hak = 'removemoney' },
      { 'Eşya veya silah ver', function() esyaVer(o) end, hak = 'giveitem' },
      { 'Lisans ver', function()
        local l = sec('Lisans', Config.Lisanslar, ikinci)
        if l then komut('givelicense', o.id, l[1]) end
      end, hak = 'givelicense' },
      { 'Lisans al', function()
        local l = sec('Lisans', Config.Lisanslar, ikinci)
        if l then komut('removelicense', o.id, l[1]) end
      end, hak = 'removelicense' },
      { 'Envanteri boşalt', function() onay('Bütün eşyaları silinsin mi?', function() komut('clearinventory', o.id) end) end, hak = 'clearinventory' },
    }
    if ben then return s end
    for _, x in ipairs({
      { 'Yanına git', function() komut('goto', o.id) return 'kapat' end, hak = 'goto' },
      { 'Yanıma çek', function() komut('bring', o.id) end, hak = 'bring' },
      { 'İzle', function() komut('watch', o.id) return 'kapat' end, hak = 'watch' },
      { 'Dondur / çöz', function() komut('freeze', o.id) end, hak = 'freeze' },
      { 'Öldür', function() onay('Öldürülsün mü?', function() komut('kill', o.id) end) end, hak = 'kill' },
      { 'Rütbe ver', function()
        local r = yaz('Rütbe', 'user, admin, superadmin, owner')
        if r and r ~= '' then onay(('%s: %s olsun mu?'):format(o.ad, r), function() komut('setgroup', o.id, r) end) end
      end, o.rutbe, hak = 'setgroup' },
      { 'Sunucudan at', function()
        local neden = yaz('Atma sebebi', 'Sebep')
        if neden and neden ~= '' then komut('kick', o.id, neden) return 'kapat' end
      end, hak = 'kick' },
      { 'Yasakla', function()
        local sure = sec('Ne kadar', Config.BanSureleri, ikinci)
        local neden = sure and yaz('Yasak sebebi', 'Sebep')
        if neden and neden ~= '' then komut('ban', o.id, sure[1], neden) return 'kapat' end
      end, hak = 'ban' },
    }) do s[#s + 1] = x end
    return s
  end, ('%s · Nakit %s · Banka %s'):format(o.hesap, ZEX.FormatMoney(o.nakit), ZEX.FormatMoney(o.banka)))
end

local function oyuncular()
  local l = ZEX.AwaitServerCallback('tq_admin:oyuncular')
  return type(l) == 'table' and l or {}
end
local function kendim()
  local ben = GetPlayerServerId(PlayerId())
  for _, o in ipairs(oyuncular()) do if o.id == ben then return oyuncu(o, true) end end
end
local function oyuncuSec()
  while true do
    local o = sec('Oyuncular', oyuncular(), function(p) return ('[%d] %s'):format(p.id, p.ad) end, function(p) return p.meslek end)
    if not o then return end
    if oyuncu(o, o.id == GetPlayerServerId(PlayerId())) == 'kapat' then return 'kapat' end
  end
end

-- Araç, dünya, mekan ---------------------------------------------------------------------------------

local function araclar()
  return menu('Araç', function() return {
    { 'Araç çıkar', function()
      local a = sec('Araç çıkar', Config.Araclar, ikinci)
      if a then komut('car', a[1]) return 'kapat' end
    end, hak = 'car' },
    { 'Adıyla araç çıkar', function()
      local ad = yaz('Araç adı', 'Örnek: cheetah2')
      if ad and ad ~= '' then komut('car', ad) return 'kapat' end
    end, hak = 'car' },
    { 'Aracımı tamir et', function() komut('fix') end, hak = 'fix' },
    { 'En yakın aracı sil', function() komut('dv') end, hak = 'dv' },
  } end)
end

local function dunya()
  return menu('Dünya', function() return {
    { 'Duyuru yap', function()
      local m = yaz('Duyuru', 'Mesaj')
      if m and m ~= '' then komut('announce', m) end
    end, hak = 'announce' },
    { 'Hava durumu', function()
      local h = sec('Hava durumu', Config.Havalar, ikinci)
      if h then komut('weather', h[1]) end
    end, hak = 'weather' },
    { 'Saat', function()
      local s = sec('Saat', Config.Saatler, ikinci, function(v) return v[1] end)
      if s then komut('time', s[1]) end
    end, hak = 'time' },
  } end)
end

local function mekanSec(baslik)
  return sec(baslik, ZEX.AwaitServerCallback('tq_admin:mekanlar') or {}, function(t) return t.ad end,
    function(t) return t.sayi > 0 and t.sayi .. ' adet' or 'Eksik' end)
end
local function mekanlar()
  return menu('Mekanlar', function() return {
    { 'Buraya mekan ekle', function()
      local t = mekanSec('Buraya ne eklensin')
      if t then komut('yerekle', t.tur) end
    end },
    { 'Mekana ışınlan', function()
      local t = mekanSec('Nereye')
      if t then komut('yergit', t.tur) return 'kapat' end
    end },
    { 'Araç çıkışını buraya ayarla', function()
      local t = mekanSec('Hangi garaj')
      if t then komut('yercikis', t.tur) end
    end },
    { 'En yakın mekanı sil', function() onay('En yakın mekan silinsin mi?', function() komut('yersil') end) end },
  } end)
end

-- Ana menü -------------------------------------------------------------------------------------------

local function ana()
  menu('Admin menüsü', function() return {
    { 'Noclip aç / kapat', function() komut('noclip') return 'kapat' end, Config.NoclipTusu, hak = 'noclip' },
    { 'Ölümsüzlük aç / kapat', function() komut('god') end, hak = 'god' },
    { 'Kendim', kendim, 'Meslek, para, eşya' },
    { 'Oyuncular', oyuncuSec },
    { 'Araç', araclar },
    { 'İşarete ışınlan', function() komut('tpm') return 'kapat' end, hak = 'tpm' },
    { 'Önceki yere dön', function() komut('return') return 'kapat' end, hak = 'return' },
    { 'İzlemeyi bitir', function() komut('watch') return 'kapat' end, hak = 'watch' },
    { 'Dünya', dunya },
    { 'Mekanlar', mekanlar, hak = 'mekan' },
  } end)
end

local function haklariOku()
  local h = ZEX.AwaitServerCallback('tq_admin:haklar')
  H = type(h) == 'table' and h or {}
  return next(H) ~= nil
end

RegisterCommand('adminmenu', function()
  if acik or IsNuiFocused() or not ZEX.IsPlayerLoaded() then return end
  acik = true
  CreateThread(function()
    local ok, hata = pcall(function()
      if haklariOku() then ana() else ZEX.Notify('Bu menü yetkililer için.', 'error') end
    end)
    acik = false
    if not ok then print('tq_admin: ' .. tostring(hata)) end
  end)
end, false)
RegisterCommand('tq_noclip', function()
  if acik or IsNuiFocused() or not ZEX.IsPlayerLoaded() then return end
  CreateThread(function() if haklariOku() and H.noclip then komut('noclip') end end)   -- yetkisi olmayan bir şey görmez
end, false)
RegisterKeyMapping('adminmenu', 'Admin menüsü', 'keyboard', Config.MenuTusu)
RegisterKeyMapping('tq_noclip', 'Noclip (yetkili)', 'keyboard', Config.NoclipTusu)
