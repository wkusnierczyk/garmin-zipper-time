# Zipper Time

[![build](https://github.com/wkusnierczyk/garmin-zipper-time/actions/workflows/build.yml/badge.svg)](https://github.com/wkusnierczyk/garmin-zipper-time/actions/workflows/build.yml)

A Garmin Connect IQ watch face for round screens. A zipper runs along one diameter, with the hour on
one side and the minute on the other, each placed along it in proportion to the time elapsed. The
zipper's 60 squares show the seconds, by colour, by unzipping, or both.

Status: in development; not in the Connect IQ store yet.

## The face

<p>
<img src="store/lite/graphics/ZipperTime1.png" width="200" alt="10:08:36, the zipper opening from the top">
<img src="store/lite/graphics/ZipperTime2.png" width="200" alt="18:45:22, the zipper closing from the bottom">
<img src="store/lite/graphics/ZipperTime4.png" width="200" alt="10:08 in always-on, the zipper closed and grey">
</p>

- **The hour**, red, left of the zipper, and **the minute**, white, right of it. The day runs down the
  screen: midnight at the top, 23 at the bottom, and minutes 0 to 59 likewise. The time is always in
  24 hours, since the hour's place is its share of the day.
- **The zipper's 60 squares are the seconds.** In even minutes the zipper opens from the top, a square
  a second, turning orange behind the slider; in odd minutes the slider travels back up and closes it.
- **The numbers keep their distance** from the zipper, measured from where it stands when open.
- **With the wrist down** there are no seconds: the zipper is closed and grey, and the numbers keep their
  colours. On AMOLED watches with always-on, the lit pixels swap every minute, so that none is lit
  for long (the burn-in protector turns the screen off otherwise).

## Editions

**Lite** is free, and draws the face as above. **Premium** adds the settings, in the Connect IQ phone app
and on the watch (*Customize*, with the face selected); until one is changed, it looks exactly like Lite.

<p>
<img src="store/premium/graphics/ZipperTimePremium1.png" width="200" alt="The horizontal zipper, the hour above and the minute below">
<img src="store/premium/graphics/ZipperTimePremium2.png" width="200" alt="A light blue hour and blue seconds">
<img src="store/premium/graphics/ZipperTimePremium3.png" width="200" alt="Horizontal, the seconds by colour alone, without unzipping">
<img src="store/premium/graphics/ZipperTimePremium4.png" width="200" alt="Midnight at the bottom, the seconds by unzipping alone">
</p>

| Setting | Values | Default |
|:--|:--|:--|
| Orientation | Vertical; Horizontal: the hour above the zipper, the minute below, 0 at the left | Vertical |
| Cumulative colour | Off; On: the squares the second has passed are coloured | On |
| Unzipping | Off; On: the zipper opens as the seconds pass | On |
| Alternate | Off: it snaps shut on the minute; On: odd minutes close it | On |
| Zipping direction | Natural: back the way it came; Same as unzipping: from the start again | Natural |
| Axis direction | Normal: 0 at the top or left; Inverted: at the bottom or right | Normal |
| Hour, minute, zipper and seconds colour | Thirteen colours each | Red, white, grey, orange |
| Zipper opening | One square; Two squares | Two squares |
| Number distance | Closest, Close, Medium, Far, Farthest | Medium |

With *Unzipping* and *Cumulative colour* both off, one square marks the second. *Alternate* needs
*Unzipping*, and *Zipping direction* needs *Alternate*.

Lite's menu on the watch shows the same settings, marked as Premium's, and they do nothing there. Both
menus end with *About*: the version, the build and the typeface's credit and licence.

## Build

```sh
make build      # ZipperTime.prg, Lite, for the epix Pro (Gen 2) 47 mm
make sideload   # build for the watch connected by USB and copy it over
make help       # every target and variable
```

What these need is in [Development](docs/development.md).

## More

- [Devices](docs/devices.md): every supported watch, by screen, and why the others are left out.
- [Fonts](docs/fonts.md): the typeface, its licence and its size on every screen.
- [Graphics](docs/graphics.md): the launcher icon and the store's images.
- [Development](docs/development.md): build, sideload, test, the two editions and the layout.
- [Design](design/DESIGN.md), the spec; [how it was arrived at](design/DISCUSSION.md); and the
  [browser mockup](design/zipper-time-mockup.html), its reference implementation (open it in a
  browser).
- [Changelog](CHANGELOG.md).
