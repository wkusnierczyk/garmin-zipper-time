# Devices

Every round watch with a screen of at least 240 px, on Connect IQ 5 or newer: 68 products, 51 AMOLED
and 17 MIP.

| Screen | Display | Square | Zipper | Products | Watches |
|:--|:--|--:|--:|--:|:--|
| 240 x 240 | MIP | 4 px | 240 px | 2 | fēnix 7S; fēnix 7S Pro |
| 260 x 260 | MIP | 4 px | 240 px | 8 | fēnix 7 / quatix 7; fēnix 7 Pro; fēnix 7 Pro - Solar Edition (no Wi-Fi); fēnix 8 Solar 47mm; fēnix 9 Pro Solar 47mm; Forerunner 255; Forerunner 255 Music; Forerunner 955 / Solar |
| 280 x 280 | MIP | 4 px | 240 px | 7 | Enduro 3; Enduro 4; fēnix 7X / tactix 7 / quatix 7X Solar / Enduro 2; fēnix 7X Pro; fēnix 7X Pro - Solar Edition (no Wi-Fi); fēnix 8 Solar 51mm / tactix 8 Solar 51mm; fēnix 9 Pro Solar 51mm |
| 360 x 360 | AMOLED | 6 px | 360 px | 2 | Forerunner 265s; Venu 2S |
| 390 x 390 | AMOLED | 6 px | 360 px | 19 | Approach S50; Approach S70 42mm; Descent G2; Descent Mk3 43mm / Mk3i 43mm; epix Pro (Gen 2) 42mm; Forerunner 165; Forerunner 165 Music; Forerunner 170; Forerunner 170 Music; Forerunner 570 42mm; Forerunner 70; Instinct 3 AMOLED 45mm; Instinct Crossover AMOLED; MARQ (Gen 2) Athlete / Adventurer / Captain / Golfer / Carbon Edition / Commander - Carbon Edition; MARQ (Gen 2) Aviator; Venu 3S; Venu 4 41mm; vívoactive 5; vívoactive 6 |
| 416 x 416 | AMOLED | 6 px | 360 px | 13 | Approach S72 43mm; D2 Air X10; D2 Mach 1; epix (Gen 2) / quatix 7 Sapphire; epix Pro (Gen 2) 47mm / quatix 7 Pro; fēnix 8 43mm; fēnix 9 43mm; fēnix 9 Pro 43mm; fēnix E; Forerunner 265; Instinct 3 AMOLED 50mm; Venu 2; Venu 2 Plus |
| 454 x 454 | AMOLED | 6 px | 360 px | 16 | Approach S70 47mm; Approach S72 47mm; D2 Mach 2; D2 Mach 2 Pro; Descent Mk3i 51mm; epix Pro (Gen 2) 51mm / D2 Mach 1 Pro / tactix 7 – AMOLED Edition; fēnix 8 47mm / 51mm / tactix 8 47mm / 51mm / quatix 8 47mm / 51mm; fēnix 8 Pro 47mm / 51mm / MicroLED / quatix 8 Pro 47mm / 51mm; fēnix 9 47mm / 51mm; fēnix 9 Pro 47mm; Forerunner 570 47mm; Forerunner 965; Forerunner 970; MARQ (Gen 3) Athlete / Adventurer / Aviator / Commander / Golfer / Diver; Venu 3; Venu 4 45mm / D2 Air X15 |
| 466 x 466 | AMOLED | 6 px | 360 px | 1 | fēnix 9 Pro 51mm |

*Square* is the side of one of the zipper's 60 squares, `2 * floor(D / 120)`
([`design/DESIGN.md`](../design/DESIGN.md), section 8), and *Zipper* its whole length, 60 squares,
centred on the screen.

## Why these

- **Round only.** The design is a zipper along a round screen's diameter. The rectangular Venu Sq 2
  and Venu X1 and the Instincts' semi-octagons would need a layout of their own.
- **AMOLED and MIP both.** The face is a few solid shapes in four colours, with no gradient and no
  transparency, so 64 colours are enough. A MIP screen draws each colour as the nearest of its 64:
  the default orange `#FF9200` as `#FFAA00`, red `#FF1A00` as `#FF0000`, grey `#7F7F7F` as
  `#555555`, so that there the zipper is darker, and *Grey* and *Dark grey* are one colour.
- **At least 240 px.** The squares are an even number of pixels, so that the half-open row sits on
  whole pixels. Below 240 px that leaves 2 px squares, and a 120 px zipper on a 218 px screen
  (Forerunner 255S).
- **Connect IQ 5 or newer**, the lowest version among the products above, is the manifests'
  `minApiLevel`.

## Changing the list

Edit `manifest.xml`, copy the change to `manifest-premium.xml` (`make check-manifests`), download the
new products' definitions in the SDK manager, and run `make icons` and `make check-fonts`.
