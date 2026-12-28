# TriQuetra Roleplay Scripts

**[Türkçe](#türkçe)** · **[English](#english)**

---

## Türkçe

[ZexM](https://getzexm.com) sunucuları için hazır roleplay paketi: mekanlar, mağazalar, araçlar, meslekler, animasyonlar ve admin menüsü. ZEX framework ile çalışır.

### Kaynaklar

| Kaynak | İçerik |
|---|---|
| `tq_core` | Mekan sistemi, menü, araç çıkarma, animasyonlar, `/me` `/do` `/ooc`. Diğerlerinin hepsi buna ihtiyaç duyar. |
| `tq_market` | Market, silahçı, banka, belediye (kimlik, ehliyet, ruhsat), giyim ve kuaför, meslek depoları, başlangıç eşyaları |
| `tq_araclar` | Araç galerisi, garaj, kiralık araç |
| `tq_meslekler` | Polis, ambulans, mekanik, taksi, kurye, kargo, para nakli, balıkçılık |
| `tq_admin` | Admin menüsü: meslek, para, eşya ve lisans verme, oyuncu işlemleri, noclip, araç, hava, saat, mekan ekleme |

### Gereksinimler

- `zexframework` (0.10.0 ile denendi)
- `zex_sql` ve bir MySQL/MariaDB veritabanı
- `zex_inventory`, `zex_character`, `zex_target`

### Kurulum

1. `tq_` ile başlayan klasörleri sunucunun `resources/[local]` klasörüne kopyala.
2. `server.cfg` dosyasına, zex kaynaklarından sonra gelecek şekilde ekle:
   ```
   ensure tq_core
   ensure tq_market
   ensure tq_araclar
   ensure tq_meslekler
   ensure tq_admin
   ```
3. Animasyonlar için `config.cfg` dosyasına ekle:
   ```
   set 6m_animations 1
   ```
4. Noclip için `zexframework/config.commands.lua` içinde `noclip` komutunu aç.
5. Sunucuyu yeniden başlat. Veritabanı tablosu kendiliğinden oluşur.

Polis merkezi, hastane, hapishane, balık noktası, taksi durağı ve meslek garajları hazır gelmez. Bunları oyunda, istediğin yerde durup `/yerekle <tür>` ile ekle. `/yerler` eksik olanları gösterir.

### Kullanım

Bir mekanla etkileşmek için araçtan in, **Alt** tuşunu basılı tut, noktaya bak ve seç.

| Komut veya tuş | Kim | Ne yapar |
|---|---|---|
| `F6` veya `/adminmenu` | Yetkili | Admin menüsü |
| `F9` | Yetkili | Noclip |
| `/yerekle` `/yersil` `/yercikis` `/yerler` `/yergit` | Yetkili | Mekanları yönetir |
| `/hareket` | Herkes | Animasyon menüsü, `X` bitirir |
| `/me` `/do` `/ooc` | Herkes | Roleplay sohbeti |
| `/112` `/cagri` | Herkes | Polis, ambulans, mekanik veya taksi çağırır |
| `/isbirak` | Herkes | Teslimat işini bırakır |
| `/mesai` `/fatura` | Meslek sahipleri | Mesaiye girip çıkar, fatura keser |
| `/kelepce` `/ustara` `/hapis` `/tahliye` | Polis | Polis işlemleri (`/tahliye` yetkililere de açık) |
| `/canlandir` `/tedavi` | Ambulans | Kaldırır, iyileştirir |
| `/tamir` | Mekanik | Yakındaki aracı tamir eder |

Fiyatlar, maaşlar, araçlar, mekanlar ve animasyonlar her kaynağın `config.lua` dosyasından değiştirilir. Oyun içi yazılar Türkçedir.

### Durum

Sunucu tarafındaki ana akışlar otomatik olarak test edildi. Animasyonların hepsi oyunda denenmedi. Hata bulursan Issues bölümüne yaz.

### Lisans

[MIT](LICENSE)

---

## English

A ready-to-use roleplay pack for [ZexM](https://getzexm.com) servers: places, shops, vehicles, jobs, animations and an admin menu. Built on the ZEX framework.

### Resources

| Resource | What it contains |
|---|---|
| `tq_core` | Place system, menu, vehicle spawning, animations, `/me` `/do` `/ooc`. All the others need it. |
| `tq_market` | Market, gun shop, bank, city hall (ID, driving licence, weapon permit), clothes and hair, job supply rooms, starter items |
| `tq_araclar` | Vehicle dealer, garage, rentals |
| `tq_meslekler` | Police, ambulance, mechanic, taxi, courier, cargo, cash transport, fishing |
| `tq_admin` | Admin menu: give jobs, money, items and licences, player actions, noclip, vehicles, weather, time, adding places |

### Requirements

- `zexframework` (tested with 0.10.0)
- `zex_sql` and a MySQL/MariaDB database
- `zex_inventory`, `zex_character`, `zex_target`

### Installation

1. Copy the folders starting with `tq_` into your server's `resources/[local]` folder.
2. Add these lines to `server.cfg`, after the zex resources:
   ```
   ensure tq_core
   ensure tq_market
   ensure tq_araclar
   ensure tq_meslekler
   ensure tq_admin
   ```
3. For animations, add this to `config.cfg`:
   ```
   set 6m_animations 1
   ```
4. For noclip, enable the `noclip` command in `zexframework/config.commands.lua`.
5. Restart the server. The database table is created automatically.

The police station, hospital, prison, fishing spot, taxi rank and job garages are not placed by default. Stand where you want one in game and use `/yerekle <type>`. `/yerler` lists the missing ones.

### Usage

To use a place, get out of your vehicle, hold **Alt**, look at the point and choose.

| Command or key | Who | What it does |
|---|---|---|
| `F6` or `/adminmenu` | Staff | Admin menu |
| `F9` | Staff | Noclip |
| `/yerekle` `/yersil` `/yercikis` `/yerler` `/yergit` | Staff | Add, delete, set vehicle exit, list, teleport to places |
| `/hareket` | Everyone | Animation menu, `X` stops |
| `/me` `/do` `/ooc` | Everyone | Roleplay chat |
| `/112` `/cagri` | Everyone | Calls police, ambulance, mechanic or taxi |
| `/isbirak` | Everyone | Quits the current delivery job |
| `/mesai` `/fatura` | Job holders | Go on or off duty, send a bill |
| `/kelepce` `/ustara` `/hapis` `/tahliye` | Police | Cuff, search, jail, release (`/tahliye` is also open to staff) |
| `/canlandir` `/tedavi` | Ambulance | Revive, heal |
| `/tamir` | Mechanic | Repairs the nearest vehicle |

Prices, salaries, vehicles, places and animations are set in each resource's `config.lua`. In-game text and command names are in Turkish.

### Status

The main server-side flows were tested automatically. Not every animation has been tried in game. If you find a bug, please open an issue.

### License

[MIT](LICENSE)
