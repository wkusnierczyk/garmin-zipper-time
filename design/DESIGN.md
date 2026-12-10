# Zipper Time. Design spec

Status: design settled in mockups; ready for implementation  
Target: round display, diameter `D` px  
Reference mockup: `D = 360` (see `zipper-time-mockup.html`)

## 1. Concept

A "zipper" runs along one diameter of a round black face. The hour number sits on one side of the zipper and the minute number on the other. Each number's position along the zipper is proportional to the time elapsed. The zipper's 60 squares show the seconds.

## 2. Geometry

| Symbol | Meaning | Value |
|---|---|---|
| `D` | display diameter | device |
| `C` | centre | `D / 2` |
| `N` | squares in the zipper | `60` |
| `S` | square size | `D / N`, rounded to an even integer (see 8) |
| `unzipGap` | total opening between lanes when unzipped, in squares | `2` (range 1–2) |
| `OPEN` | outward shift of each lane when fully unzipped | `unzipGap · S / 2` |
| `numberGap` | gap between a number and the fully open zipper edge | `12` px at D=360 (range 4–24) |
| `FONT` | digit height | `0.11 · D` (40 px at D=360) |

The zipper has two adjacent lanes, each one square wide, meeting at the centre line. Square `i` (0–59) sits at position `i · S` along the zipper. It goes in lane A when `i` is even and lane B when `i` is odd, so exactly one lane has a square at any position. The background is black, and the circular display clips the ends.

## 3. Orientation

| Setting | Zipper | Lane A (even `i`) | Lane B (odd `i`) | Hours | Minutes | Axis |
|---|---|---|---|---|---|---|
| `vertical` | vertical diameter | left of centre | right of centre | left side | right side | 0 at top, max at bottom |
| `horizontal` | horizontal diameter | above centre | below centre | above | below | 0 at left, max at right |

Seconds, minutes and hours all run in the same direction on the shared axis. Minute `m` sits near square `m`.

## 4. Numbers

### 4.1 Position along the axis

- Hours: `pos = min + (h / 23) · (max − min)`
- Minutes: `pos = min + (m / 59) · (max − min)`
- Vertical: `min = 0.067·D` (24 px), `max = D − 0.067·D − FONT`. `pos` is the top of the text box.
- Horizontal: text box width `W ≈ 0.156·D` (56 px), `min = 0.044·D` (16 px), `max = D − min − W`. `pos` is the left of the box, and the text is centred in it.

### 4.2 Distance from the zipper (constant)

The numbers never move across the axis. Their offset is always measured from the fully unzipped zipper, whatever the time or seconds mode:

```
offset = S + OPEN + numberGap        // from centre line
```

- Vertical: hours are right-aligned, with the right edge at `C − offset`. Minutes are left-aligned, with the left edge at `C + offset`.
- Horizontal: the hours' bottom edge is at `C − offset`, and the minutes' top edge is at `C + offset`.

### 4.3 Format

- Hours: `%2d`, space-padded (` 6`, `18`). Right-align on the device instead of relying on a padding character (see 8).
- Minutes: `%02d` (`05`).
- 24-hour time.

## 5. Seconds visualization

There are two independent flags, `cumulative` and `unzip`. With both off, the face shows a single square.

| cumulative | unzip | Result |
|---|---|---|
| off | off | **One square**: square `s` lit |
| on | off | **Cumulative**: squares `0…s` lit |
| off | on | **Unzipping, no colour**: all squares unlit, zipper opens |
| on | on | **Unzipping + cumulative colour**: squares `0…s` lit, zipper opens |

Default: both on (unzipping with cumulative colour), alternating with natural zipping (5.3.2).

### 5.1 Colour

A lit square uses `secondsColor`. Every other square uses `zipperColor`.

### 5.2 Unzipping

The zipper is closed at `:00`, and each second opens one more position, starting from the axis origin. At second `s`, each square moves outward (away from the centre line, perpendicular to the axis) by this amount:

| square | shift |
|---|---|
| `i < s − 1` | `OPEN` (fully open) |
| `i = s − 1` | `OPEN / 2` (slider row, which forms the V taper) |
| `i ≥ s` | `0` (closed) |

Lane A moves toward its side and lane B toward the other. At `:59`, only square 59 is still closed, and the zipper snaps shut at the next `:00`. With both flags on, the lit run (`0…s`) extends one row past the slider. This is intended: the lit, closed square `s` reads as the slider tab.

### 5.3 Alternating (optional, requires `unzip`)

With `alternate` on, even minutes unzip (5.2) and odd minutes zip, so the zipper never snaps shut. `zipDirection` sets how the zipping runs.

#### 5.3.1 Same direction (`zipDirection = same`)

Zipping starts at the origin, like unzipping. Shift in an odd minute, at second `s`:

| square | shift |
|---|---|
| `i < s − 1` | `0` (zipped again) |
| `i = s − 1` | `OPEN / 2` (slider row) |
| `i ≥ s` | `OPEN` (still open) |

At `:00` of an odd minute, every row is open. At `:59`, only rows 58 (half open) and 59 are still open, and the next even minute starts fully closed. An hour has an even number of minutes, so the parity carries across the hour boundary.

Lit squares with `cumulative` on:

| minute | lit squares | effect |
|---|---|---|
| even (unzipping) | `0…s` | colour grows behind the slider |
| odd (zipping) | `s − 1…59` | the zipped part dims; the still-open part stays coloured |

#### 5.3.2 Natural (`zipDirection = natural`, default)

The slider travels back toward the origin, like a jacket zipper. In an odd minute, the slider position is `k = 60 − s`, and the shift table of 5.2 applies with `k` in place of `s`. Over two minutes, `k` runs 0 … 59, 60, 59 … 1, 0. At `k = 60`, rows 0–58 are fully open and row 59 is half open. With `cumulative` on, lit squares are `0…k`: the colour covers the open part and shrinks as it closes.

#### 5.3.3 Continuity of the two directions

Both are equally smooth. Every tick in either direction moves the slider one position, which changes at most two rows: the row behind the slider goes half-open to fully open (or the reverse), and the slider row goes closed to half-open (or the reverse). At the minute boundaries too, no more than two rows change; with `same`, one of them, row 59, opens or closes fully in that one tick. The one-way mode of 5.2 is the only discontinuous one: at `:59 → :00` it changes 59 rows at once.

The directions differ only in where the opening sits during an odd minute. With `same`, the open region is the suffix `[s, 59]`, shrinking from the origin; with `natural`, it is the prefix `[0, k−1]`, shrinking from the far end. With `cumulative` on, the lit region equals the open region in both. The choice is therefore aesthetic, not mechanical.

`alternate` and `zipDirection` have no effect without `unzip`.

## 6. Power modes

| Mode | Seconds | Squares | Numbers |
|---|---|---|---|
| High power | redrawn every second, per section 5 | per section 5 | colours as set |
| Low power / always-on | not shown (a stale seconds display would mislead) | all `zipperColor`, zipper closed | colours as set |

Redraw once a minute in low-power and always-on modes. Draw nothing while the display is off.

### 6.1 Always-on on AMOLED: the lit pixels swap

An AMOLED watch shuts the screen off when more than 10 % of its pixels are lit, or when any pixel stays lit for 3 minutes. The closed zipper stands still, and so does the hour for an hour, so drawn as above they would trip it. On AMOLED only, therefore, always-on changes with every minute of absolute time:

- **The zipper's lanes swap sides.** On odd minutes the even squares stand in lane B and the odd ones in lane A. The closed zipper keeps its look, and each of its pixels is lit one minute and dark the next.
- **The numbers are drawn through a checkerboard**, every other pixel of them, the other half the next minute. They keep their colours and their places.

So no pixel is lit two minutes running, and at most about 3 % of the screen is lit. MIP screens have no burn-in: there the table above holds as it stands.

## 7. Settings

| Setting | Values | Default | Premium | Lite |
|---|---|---|---|---|
| `orientation` | vertical, horizontal | vertical | ✓ | vertical |
| `cumulative` | on/off | on | ✓ | on |
| `unzip` | on/off | on | ✓ | on |
| `alternate` | on/off (with `unzip`) | on | ✓ | on |
| `zipDirection` | same, natural (with `alternate`) | natural | ✓ | natural |
| `axisDirection` | normal (0 at top/left), inverted | normal | ✓ | normal |
| `hourColor` | colour | `#FF1A00` | ✓ | fixed |
| `minuteColor` | colour | `#FFFFFF` | ✓ | fixed |
| `zipperColor` | colour | `#7F7F7F` | ✓ | fixed |
| `secondsColor` | colour | `#FF9200` | ✓ | fixed |
| `unzipGap` | 1–2 squares | 2 | optional | 2 |
| `numberGap` | px (scaled to D) | 12 @ D=360 | optional | fixed |

The Lite column lists the fixed values in the lite version, which are also the premium defaults. `axisDirection` inverts the axis for all three indicators together, because minutes and seconds share it: square `i` sits at position `(59 − i) · S`, in its own lane, and a number at `min + max − pos`. Hours are the primary indicator.

### 7.1 In the phone app and on the watch

Every setting can be changed in the Connect IQ phone app and in the face's own menu on the watch, in the table's order, with the same names. Lite's menu shows the same rows, each marked `· Premium`, and select does nothing on them; Lite has no settings in the phone app. The menu's last row, *About*, opens the version, the build and the typeface's credit, and from there its licence.

- **Colours** are picked from thirteen: red `#FF1A00`, orange `#FF9200`, yellow `#FFD500`, green `#3CD200`, teal `#00C8A0`, cyan `#00BEFF`, blue `#2864FF`, purple `#9650FF`, pink `#FF50AA`, white `#FFFFFF`, light grey `#BFBFBF`, grey `#7F7F7F` and dark grey `#555555`. A 64-colour MIP screen draws grey as dark grey.
- **`unzipGap`** is one square or two. At one, the half step of a 6 px square is 1.5 px, and is drawn as 1.
- **`numberGap`** is one of 4, 8, 12, 18 and 24, at D = 360. Every number stays on the screen at 24, in both orientations.

## 8. Implementation notes

- **Even square size.** The slider row moves each lane by `OPEN / 2`. With `unzipGap = 2`, that is `S / 2`, a whole pixel only when `S` is even. Choose `S = 2 · floor(D / 120)` and centre the zipper; the clipped ends absorb the remainder. For example, D=416 gives S=6, and D=454 gives S=6. Where `60 · S < D` nothing is clipped: the zipper is shorter than the diameter, and centred.
- **Alignment.** Right-justify hours at `C − offset` (vertical). Space padding only aligns in a monospaced font. In the mockup, a figure space (U+2007) keeps the digit column fixed.
- **Seconds updates.** Per-second redraws are only available in high-power mode, so seconds rendering is gated on it. If you use a partial-update path in low power, section 6 still applies: no seconds.
- **Rollover.** Everything changes on the `:00` tick: the minute advances, and the zipper either snaps shut (`alternate` off) or turns around (`alternate` on). At `:59 → :00` of the hour, the minute number also jumps back to the start of the axis.
- **Reference implementation.** `zipper-time-mockup.html` is a standalone vanilla-JS page implementing every rule in this document. Where prose and mockup disagree, treat the mockup as the intended behaviour and fix the prose.
