-- Menüye yalnızca bilgi verir. İşlemlerin hepsi ZEX komutlarıdır: hak, rütbe sırası ve geçmiş (zex_admin_log) orada.
local KOMUTLAR = { 'setjob', 'setgroup', 'givemoney', 'removemoney', 'giveitem', 'clearinventory', 'givelicense', 'removelicense',
  'heal', 'revive', 'god', 'noclip', 'watch', 'freeze', 'kill', 'goto', 'bring', 'return', 'tpm', 'car', 'dv', 'fix', 'kick', 'ban',
  'announce', 'time', 'weather' }
local MEKAN = { 'admin', 'superadmin', 'owner' }   -- tq_core Config.Yetkili ile aynı

local function haklar(src)
  local h, var = {}, false
  for _, k in ipairs(KOMUTLAR) do
    if ZEX.CanUseCommand(src, k) then h[k], var = true, true end
  end
  if ZEX.HasAccess(src, MEKAN) then h.mekan, var = true, true end
  return var and h or nil
end
ZEX.RegisterServerCallback('tq_admin:haklar', haklar)

ZEX.RegisterServerCallback('tq_admin:oyuncular', function(src)
  if not haklar(src) then return nil end
  local l = {}
  for _, p in ipairs(ZEX.GetPlayers()) do
    l[#l + 1] = { id = p.source, ad = exports.tq_core:Ad(p.source), hesap = p.name, rutbe = p.group,
      meslek = ('%s (%s)'):format(p.job.label, p.job.gradeLabel), nakit = p.getMoney(), banka = p.getAccountMoney('bank') }
  end
  table.sort(l, function(a, b) return a.id < b.id end)
  return l
end)

ZEX.RegisterServerCallback('tq_admin:meslekler', function(src)
  if not ZEX.CanUseCommand(src, 'setjob') then return nil end
  local l = {}
  for ad, m in pairs(ZEX.GetJobs()) do
    local j = { ad = ad, etiket = m.label, rutbeler = {} }
    for n, g in pairs(m.grades) do j.rutbeler[#j.rutbeler + 1] = { no = math.tointeger(tonumber(n)), etiket = g.label, maas = g.salary } end
    table.sort(j.rutbeler, function(a, b) return a.no < b.no end)
    l[#l + 1] = j
  end
  table.sort(l, function(a, b) return a.etiket < b.etiket end)
  return l
end)

-- Adında aranan geçen eşyalar, en çok 40.
ZEX.RegisterServerCallback('tq_admin:esyalar', function(src, aranan)
  if not ZEX.CanUseCommand(src, 'giveitem') or type(aranan) ~= 'string' then return nil end
  aranan = aranan:lower():sub(1, 40)
  local l = {}
  for ad, e in pairs(ZEX.GetItems()) do
    local etiket = tostring(e.label or ad)
    if ad:find(aranan, 1, true) or etiket:lower():find(aranan, 1, true) then l[#l + 1] = { ad = ad, etiket = etiket } end
  end
  table.sort(l, function(a, b) return a.etiket < b.etiket end)
  return { table.unpack(l, 1, 40) }
end)

ZEX.RegisterServerCallback('tq_admin:mekanlar', function(src)
  return ZEX.HasAccess(src, MEKAN) and exports.tq_core:Turler() or nil
end)
