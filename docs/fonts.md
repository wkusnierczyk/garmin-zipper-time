# Fonts

The hour and the minute are drawn in **Space Mono Bold**, the typeface of the design's mockup
([`design/zipper-time-mockup.html`](../design/zipper-time-mockup.html)), converted to bitmap fonts,
one size per screen. Only the ten digits are converted. They all share one advance, so a number
keeps its width whatever the time.

## Source and licence

`resources/fonts/SpaceMono-Bold.ttf` is [Google Fonts'](https://github.com/google/fonts/tree/main/ofl/spacemono),
at the commit the `Makefile` pins, unchanged. `make font-sources` downloads it again and holds it to
its SHA-256. It is licensed under the SIL Open Font License 1.1, whose text is beside it,
`resources/fonts/OFL-SpaceMono.txt`; it reserves no font name, so the bitmaps keep the typeface's. The licence asks that every copy of
the font carry its copyright notice and the licence, so both editions do: the *About* page on the watch
gives the notice and opens the licence in full. `make licence` writes the build's copy from the file,
and `make check-licence` holds it to it, word for word.

## Sizes

The size is a ninth of the screen, the spec's 40 px on a 360 px screen
([`design/DESIGN.md`](../design/DESIGN.md), section 2). The reference resolution is 416 x 416, the
epix Pro (Gen 2) 47 mm's, in `resources/fonts/resolutions.json`; the others are derived from it.

<!-- fonts.md: start -->
| Resolution | Shape | Element |      Font      | Size |
| ---------: | :---- | :------ | :------------- | ---: |
|  240 x 240 | round | Number  | SpaceMono bold |   27 |
|  260 x 260 | round | Number  | SpaceMono bold |   29 |
|  280 x 280 | round | Number  | SpaceMono bold |   31 |
|  360 x 360 | round | Number  | SpaceMono bold |   40 |
|  390 x 390 | round | Number  | SpaceMono bold |   43 |
|  416 x 416 | round | Number  | SpaceMono bold |   46 |
|  454 x 454 | round | Number  | SpaceMono bold |   50 |
|  466 x 466 | round | Number  | SpaceMono bold |   52 |
<!-- fonts.md: end -->

## Regenerating

```sh
make fonts         # the bitmaps, fonts.md, the hashes and the table above
make check-fonts   # that they all agree; no SDK and no font tools needed
```

`make fonts` needs two tools on `PATH`: [`ttf2bmp`](https://github.com/wkusnierczyk/ttf2bmp), whose
releases carry a binary, and [`garmin-font-scaler`](https://github.com/wkusnierczyk/garmin-font-scaler),
installed with `pip` from its tag.
