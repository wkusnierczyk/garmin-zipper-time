# Graphics

The launcher icons, the store covers, and the images of the store gallery and the README. Nothing here
is drawn by hand.

`tools/launcher_icon.py` draws the icons and the covers: the face's own zipper, half open, with every
edge on a whole pixel at every size.

```sh
make icons         # the icons, their mapping in monkey.jungle, the table below and the store covers
make check-icons   # that they are all what the renderer draws
```

Both need [`garmin-graphics-generator`](https://github.com/wkusnierczyk/garmin-graphics-generator) 0.8.1
or newer in the Python environment `GRAPHICS_VENV` names, with Pillow 11.3.0: the check compares pixels.

## Launcher icons

The icon's size is each device's own, not its screen's, so it is mapped product by product.

Each supported product is mapped to the icon its device asks for

| Product                 |    Icon |
| :---------------------- | ------: |
| approachs7047mm         | 70 x 70 |
| d2airx10                | 70 x 70 |
| venu2                   | 70 x 70 |
| venu2plus               | 70 x 70 |
| venu3                   | 70 x 70 |
| venu3s                  | 70 x 70 |
| approachs7247mm         | 65 x 65 |
| d2mach2                 | 65 x 65 |
| d2mach2pro              | 65 x 65 |
| fenix847mm              | 65 x 65 |
| fenix8pro47mm           | 65 x 65 |
| fenix947mm              | 65 x 65 |
| fenix9pro47mm           | 65 x 65 |
| fenix9pro51mm           | 65 x 65 |
| fr57047mm               | 65 x 65 |
| fr965                   | 65 x 65 |
| fr970                   | 65 x 65 |
| marq3                   | 65 x 65 |
| venu445mm               | 65 x 65 |
| venu2s                  | 61 x 61 |
| approachs7042mm         | 60 x 60 |
| approachs7243mm         | 60 x 60 |
| d2mach1                 | 60 x 60 |
| descentg2               | 60 x 60 |
| descentmk343mm          | 60 x 60 |
| descentmk351mm          | 60 x 60 |
| epix2                   | 60 x 60 |
| epix2pro42mm            | 60 x 60 |
| epix2pro47mm            | 60 x 60 |
| epix2pro51mm            | 60 x 60 |
| fenix843mm              | 60 x 60 |
| fenix943mm              | 60 x 60 |
| fenix9pro43mm           | 60 x 60 |
| fenixe                  | 60 x 60 |
| fr265                   | 60 x 60 |
| fr265s                  | 60 x 60 |
| instinct3amoled45mm     | 60 x 60 |
| instinct3amoled50mm     | 60 x 60 |
| marq2                   | 60 x 60 |
| marq2aviator            | 60 x 60 |
| approachs50             | 56 x 56 |
| vivoactive5             | 56 x 56 |
| fr165                   | 54 x 54 |
| fr165m                  | 54 x 54 |
| fr170                   | 54 x 54 |
| fr170m                  | 54 x 54 |
| fr57042mm               | 54 x 54 |
| fr70                    | 54 x 54 |
| venu441mm               | 54 x 54 |
| vivoactive6             | 54 x 54 |
| enduro3                 | 40 x 40 |
| enduro4                 | 40 x 40 |
| fenix7                  | 40 x 40 |
| fenix7pro               | 40 x 40 |
| fenix7pronowifi         | 40 x 40 |
| fenix7s                 | 40 x 40 |
| fenix7spro              | 40 x 40 |
| fenix7x                 | 40 x 40 |
| fenix7xpro              | 40 x 40 |
| fenix7xpronowifi        | 40 x 40 |
| fenix8solar47mm         | 40 x 40 |
| fenix8solar51mm         | 40 x 40 |
| fenix9prosolar47mm      | 40 x 40 |
| fenix9prosolar51mm      | 40 x 40 |
| fr255                   | 40 x 40 |
| fr255m                  | 40 x 40 |
| fr955                   | 40 x 40 |
| instinctcrossoveramoled | 38 x 38 |

## Store covers

500 x 500, the same drawing: `store/lite/graphics/ZipperTimeCover.png`, and
`store/premium/graphics/ZipperTimePremiumCover.png` with the family's gold star.

## Gallery and README images

```sh
make graphics        # store/<edition>/graphics/<App>1.png and on, from the face itself
make check-capture   # that the capture build still compiles
```

Each image is the face's own code running in the Connect IQ simulator, in the container CI uses, so it
needs Docker and nothing else. `tools/make-graphics.py` lists the moments and, for Premium, the
settings. The capture build (`graphics.jungle`, `capture/`) fixes the clock, so the same face gives the
same images; run it again whenever what the face draws changes.

The store also takes a hero image, 1440 x 720, which is not made yet.
