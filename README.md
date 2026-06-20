<div align="center">

<img src="icon.png" width="128" alt="ProjectDock" />

# ProjectDock

**Favori projelerini tek tıkla, çoklu-pane düzeniyle [Ghostty](https://ghostty.org)'de aç.**

*A tiny macOS menu bar app that opens your favorite project folders in Ghostty — one click, split-pane, done.*

![platform](https://img.shields.io/badge/macOS-13%2B-black?logo=apple)
![swift](https://img.shields.io/badge/Swift-AppKit%20%2B%20SwiftUI-orange?logo=swift)
![ghostty](https://img.shields.io/badge/for-Ghostty-7c5cff)
![license](https://img.shields.io/badge/license-MIT-green)

</div>

---

Menü bar'ın sağında minik bir ikon. Üzerine gelirsin, panel açılır, projeye tıklarsın —
Ghostty tam istediğin pane düzeniyle, doğru klasörde açılır. Hepsi bu. ✨

```
        ▦  ← menü bar ikonu (hover ile açılır)
   ╭────────────────────────────╮
   │  🗂️ ProjectDock             │
   ├────────────────────────────┤
   │  📁     📁     📁     📁    │
   │ go-appo merlin radarai novv │
   │  📁     📁                  │
   │ kapi   homelab              │
   ├────────────────────────────┤
   │  ➕ Proje Ekle    ☑ Girişte │
   ╰────────────────────────────╯
```

Tıkla → açılır:

```
   ┌─────────────┬─────────────┐
   │             │             │
   │   pane 1    │   pane 2    │     4 = 2x2 grid
   │             │             │     (hepsi proje klasöründe başlar)
   ├─────────────┼─────────────┤
   │             │             │
   │   pane 3    │   pane 4    │
   │             │             │
   └─────────────┴─────────────┘
```

## ✨ Özellikler

- 🖱️ Menü bar ikonu — **üzerine gelince** açılır (tıklamaya bile gerek yok)
- 🔲 Tek tıkla **çoklu-pane** aç — 1–6 arası düzen (4 → tertemiz 2x2 grid)
- 🗂️ Launchpad tarzı **ikon-grid** (yan yana 4, taşan alt satıra)
- ✊ Projeyi tutup pane'e **sürükle** → `cd /yol` komutu düşer
- 🖱️ **Sağ tık** → Finder'da Aç · Pane sayısı · Kaldır
- 🚀 Girişte otomatik başlat
- 🪶 Tek dosya Swift, sıfır bağımlılık

> Tüm pane'ler proje klasöründe başlar — Ghostty split'leri cwd'yi miras alır.

## 📦 Kurulum

### Yöntem 1 — Hazır .app (en kolay)

[**Releases**](../../releases) → `ProjectDock.dmg` indir → aç → **ProjectDock**'u `Applications`'a sürükle.

İlk açılışta Gatekeeper uyarısı verirse (uygulama notarize değil, kişisel kullanım):

```sh
xattr -dr com.apple.quarantine /Applications/ProjectDock.app
```

### Yöntem 2 — Kaynaktan derle

Gereksinim: Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/reputasyon/ProjectDock.git ~/Documents/ProjectDock
~/Documents/ProjectDock/build.sh
open ~/Applications/ProjectDock.app
```

`.dmg` üretmek istersen: `./make-dmg.sh`

## 🔐 İlk kullanım — izinler

İlk projeyi açarken macOS iki izin ister (bir kerelik):

1. **Erişilebilirlik** — pane'leri kurmak için klavye kısayolu gönderir
2. **Otomasyon (System Events)** — "İzin Ver"

## 🧩 Pane düzenleri

| Sayı | Düzen | | Sayı | Düzen |
|:---:|---|---|:---:|---|
| 1 | tek | | 4 | **2x2 grid** |
| 2 | yan yana | | 5 | sol 2 / sağ 3 |
| 3 | 3 sütun | | 6 | 2x3 |

> Düzeni değiştirmek için: projeye **sağ tık → Pane sayısı**.

## 🤔 Nasıl çalışıyor?

Ghostty'nin macOS'ta yeni pencereyi belirli klasörde açan bir CLI'ı yok. Bu yüzden uygulama
senin yapacağın şeyi otomatik yapar: yeni pencere açar, `cd /proje` yazar, sonra
Ghostty'nin **varsayılan kısayollarıyla** (`cmd+d`, `cmd+shift+d`, `cmd+alt+ok`) pane'leri kurar.
Yani sihir değil — sadece çok hızlı parmaklar. 🪄

## 🗒️ Notlar

- Favoriler her makinede ayrı tutulur (UserDefaults) — **repo'da hiç kişisel veri yoktur**.
- Projeler ve yollar her iki Mac'te de aynı yerde olmalı (örn. `~/Documents/GitHub/...`).

## 📄 Lisans

[MIT](LICENSE) — özgürce kullan, değiştir, dağıt. 💛
