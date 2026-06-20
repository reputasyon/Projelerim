# Projelerim

Ghostty için minik bir **menü bar uygulaması**: favori proje klasörlerini tek tıkla,
istediğin **çoklu-pane düzeniyle** (2x2 grid vb.) açar.

> A tiny macOS menu bar app that opens your favorite project folders in
> [Ghostty](https://ghostty.org) with one click, in a multi-pane split layout.

## Özellikler

- 🖱️ Menü bar sağında ikon — **üzerine gelince** açılan panel (tıklamaya gerek yok)
- 🔲 Tek tıkla projeyi Ghostty'de aç — 1–6 arası **pane düzeni** (4 → 2x2 grid)
- 🗂️ Launchpad tarzı **ikon-grid** (yan yana 4, taşan alt satıra)
- ✊ Projeyi tutup pane'e **sürükle** → `cd /yol` komutu düşer
- 🖱️ **Sağ tık** → Finder'da Aç · Pane sayısı · Kaldır
- 🚀 Girişte otomatik başlat

Tüm pane'ler proje klasöründe başlar (Ghostty split'leri cwd'yi miras alır).

## Kurulum

### Yöntem 1 — Kaynaktan derle (önerilen)

Gereksinim: Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/reputasyon/Projelerim.git ~/Documents/Projelerim
~/Documents/Projelerim/build.sh
open ~/Applications/Projelerim.app
```

### Yöntem 2 — Hazır .app (Releases)

[Releases](../../releases) bölümünden `Projelerim.app.zip` indir, aç,
`~/Applications` içine koy. İlk açılışta Gatekeeper uyarısı verirse:

```sh
xattr -dr com.apple.quarantine ~/Applications/Projelerim.app
```

## İlk kullanım — izinler

İlk projeyi açarken macOS iki izin ister (bir kerelik):

1. **Erişilebilirlik** — pane'leri kurmak için klavye kısayolu gönderir
2. **Otomasyon (System Events)** — "İzin Ver"

## Pane düzenleri

| Sayı | Düzen |
|---|---|
| 1 | tek |
| 2 | yan yana |
| 3 | 3 sütun |
| 4 | **2x2 grid** |
| 5 | sol 2 / sağ 3 |
| 6 | 2x3 |

## Notlar

- Favoriler her makinede ayrı tutulur (UserDefaults), repo'da kişisel veri yoktur.
- Ghostty'nin varsayılan kısayollarını kullanır (`cmd+d`, `cmd+shift+d`, `cmd+alt+ok`).
- Tek dosya Swift (AppKit + SwiftUI), bağımlılık yok.

## Lisans

MIT
