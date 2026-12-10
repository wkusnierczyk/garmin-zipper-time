# Zipper Time

A Garmin Connect IQ watch face for round screens. A zipper runs along one diameter, with the hour on
one side and the minute on the other, each placed along it in proportion to the time elapsed. The
zipper's 60 squares show the seconds, by colour, by unzipping, or both.

Status: in development; not in the Connect IQ store yet.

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
