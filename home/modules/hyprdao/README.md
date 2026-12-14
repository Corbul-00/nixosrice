# Hyprdao 魔道

A Reverend Insanity rice built by mirroring the `hyprmoni` profile file by
file, with the **Demonic Seal** direction as the base: minimalist oriental
dark UI, black / white / gray / dark deep blue, heavy square borders,
double-frame effects where CSS allows them, and deep-blue seal-stamp
characters used as signatures.

## Activate

In `home.nix`, select exactly one visual profile. To use this one:

```nix
imports = [
  # ./home/themes/default.nix
  # ./home/themes/pink.nix
  # ./home/themes/hyprmoni.nix
  # ./home/themes/hyprlain.nix
  ./home/themes/hyprdao.nix
  # ...
];
```

Then rebuild as usual.

## Palette

| Name   | Hex       | Role                     |
| ------ | --------- | ------------------------ |
| void   | `#030507` | background               |
| panel  | `#090D12` | panels / surfaces        |
| seal   | `#12365E` | seal blocks, selection   |
| border | `#315B86` | borders                  |
| accent | `#4A7FB5` | primary accent           |
| bright | `#9FC3E8` | bright accent / focus    |
| mist   | `#A9C8E4` | secondary accent         |
| ink    | `#F2F4F6` | main text                |
| muted  | `#9AA6B2` | muted text               |
| gray   | `#596674` | inactive borders         |
| deep   | `#0D2B47` | deep blue surfaces       |

Defined in `palette.nix`; most modules import it.

## Fonts

- **Ma Shan Zheng** — brush calligraphy, display moments only
  (lockscreen, Waybar seal, Wlogout, dashboard headers).
- **LXGW WenKai** (`pkgs.lxgw-wenkai`) — UI text.
- **AdwaitaMono Nerd Font** — terminal/code, unchanged from hyprmoni.
- Noto CJK serif/sans as glyph fallback.

## Thematic terminology

- Workspaces: 一 二 三 四 五 六 七 八 九 十
- Waybar seal: 魔道 · battery tooltip: Primeval Essence context,
  network: Heaven's Will, CPU: Aperture, RAM: Primeval Sea
- Rofi: prompt `「蛊」>`, placeholder "Seek a Gu...",
  modes Gu House / Refine / Apertures
- Hyprlock: 命 seal, "空窍 · Open your aperture...",
  "Heaven's will resists. Again.",
  "魔道 · The demonic path remembers you"
- Wlogout: Seal Aperture / Leave the Clan / Enter Seclusion /
  Deep Seclusion / Spring Autumn Cicada / Return to Nature
- Fastfetch: Realm OS, Dao Marks, Cultivation, Aperture WM,
  Gu House Shell, Gu Worms, Primeval Sea, Grotto-Heaven
- Editors: DaoVim and DoomDao dashboards, 魔道 banners

## Assets and placeholders

Placeholder art is generated in the Demonic Seal style so the profile works
immediately:

- `assets/wallpapers/default.png` — replace/add your own wallpapers here;
  `hyprdao-wallpapers` (Super+Shift+W) and Waypaper behave exactly like
  the hyprmoni versions.
- `assets/lockscreen.png`
- `assets/fastfetch.png`
- `assets/doombg.png`

Cursor is intentionally not included. Once chosen, add a `daocursor.nix`
beside this folder's modules and import it from `home/themes/hyprdao.nix`,
mirroring how hyprmoni imports `monicursor.nix`.

## Structure

Mirrors `home/modules/hyprmoni` exactly, minus the Monika cursor module:

`assets.nix`, `fonts.nix`, `hyprland.nix`, `niri.nix`, `waybar.nix`,
`kitty.nix`, `gtk.nix`, `rofi.nix`, `dunst.nix`, `hyprlock.nix`,
`wlogout.nix`, `fastfetch.nix`, `wallpaper.nix`, `yazi.nix`,
`lazyvim.nix`, `doom/`, `vesktop.nix`, `mpv.nix`, `palette.nix`.

Keybindings, layouts, gaps, opacity/blur behavior, and module wiring are
preserved from hyprmoni unless a change is purely thematic.
