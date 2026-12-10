# Zipper Time. Design discussion

A record of how the design in `DESIGN.md` was arrived at, including the options
that were considered and dropped. Written so an implementer can tell which
details are deliberate and which are still open.

Date of the design session: 2026-09-21. Reviewed and extended 2026-12-10.

## 1. The starting idea

A round face, black background, with a "zipper" line down the middle: two
adjacent columns of coloured squares, alternating, so exactly one column has a
square in any given row. Hours to the left of the line, minutes to the right.
Each number is placed along the line in proportion to time elapsed: 0h at the
top, 23h at the bottom, and likewise 0 to 59 for minutes.

## 2. Decisions and why

### 2.1 Sixty squares

The first mockup used 12 px squares, giving 30 rows on a 360 px face. Going to
60 squares (6 px at D = 360) was chosen so that the zipper doubles as a seconds
display, and so that square `m` and minute `m` sit on the same scale.

Rejected: keeping 30 squares and showing seconds some other way. Sixty is the
natural count, and it makes the seconds and minutes share one axis.

### 2.2 Seconds as two independent flags

`cumulative` and `unzip` started as three exclusive variants (one square,
cumulative, unzipping). They were made orthogonal because the combination is
useful in its own right:

| cumulative | unzip | result |
|---|---|---|
| off | off | one square (the plain fallback) |
| on | off | cumulative fill |
| off | on | unzipping, no colour |
| on | on | unzipping with the colour following the open part |

One square is effectively the "neither" case, overridden by either flag.

### 2.3 The half-step slider row

The row immediately behind the slider opens by half the full amount, forming a
small V. This was the detail that made the unzipping read as a zipper rather
than as a hard step: a real zipper's teeth part along a taper behind the slider.
It is also the constraint behind the even-square-size rule in DESIGN.md section 8.

### 2.4 Alternating instead of snapping shut

One-way unzipping snaps shut at `:00`, changing 59 rows in one tick. With
`alternate` on, even minutes unzip and odd minutes zip, so the zipper never
snaps. This is the default.

### 2.5 Zipping direction

Two options were built:

- `same`: zipping also runs from the origin. The zipped part dims and the still-open part stays coloured.
- `natural`: the slider travels back toward the origin, like a jacket zipper.

A measurement during the review corrected an assumption made during the design
session. Both directions are equally continuous: every tick moves the slider one
position and changes exactly two rows, at the minute boundaries too. They differ
only in where the opening sits. The choice is aesthetic. `natural` is the
default because the physical metaphor is the stronger argument once continuity
is off the table.

### 2.6 Axis direction. Top-down, not bottom-up

Considered: inverting the axis so that maximum is at the top, matching how bar
charts work.

Kept top-down, for these reasons:

- The hour and minute numbers are positions on a timeline, not magnitudes. The practised mapping for time of day is the calendar day view: midnight at the top, evening at the bottom. The bar-chart intuition applies to quantities.
- Hours are the primary indicator, and minutes and seconds share the axis with them, so the direction cannot be set per indicator.
- The counter-argument is real and was noted: with cumulative fill, seconds genuinely are a growing quantity, and a level rising from the bottom reads more naturally. It loses to the hours-are-primary argument.
- Cross-linguistic work suggests vertical time mappings are language-dependent (Mandarin uses "up" for earlier). Replications are mixed and none tests a watch face. Treat this as a reasoned default, not an evidence-backed one. A few seconds of exposure with real users would settle it better than any argument here.

`axisDirection` remains in the settings table as a premium toggle. It is not
implemented in the mockups.

### 2.7 Horizontal layout

Added as an alternative: zipper along the horizontal diameter, hours above,
minutes below, 0 at the left. For left-to-right readers this may be the stronger
layout, because timelines, progress bars and scrubbers all run left to right, so
it needs no convention at all. It is a premium setting; lite is vertical.

### 2.8 Number alignment

Two iterations here, both worth recording because the first was wrong:

1. First attempt measured each number's gap from the zipper edge at that number's own height, so numbers tracked the opening and moved outward as the slider passed them. Rejected: the numbers must not move.
2. Final: the offset is always measured from the *fully unzipped* edge, in every mode and at every time. The numbers are therefore fixed. The cost is that when the zipper is closed, the visible gap is `OPEN + numberGap` rather than `numberGap`.

Hours are right-aligned and minutes left-aligned so both sit at a constant
distance from the centre line. Hours use `%2d` (space-padded), minutes `%02d`.

### 2.9 Always-on and low power

No seconds at all in low power or always-on: the zipper is closed and every
square is the neutral zipper colour. A seconds display that updates once a
minute would be misleading. Only the zipper loses its colour; the hour and
minute numbers keep theirs. That last point was a design decision, not an
explicit instruction, and is worth confirming.

## 3. Open questions

- Whether always-on should also drop the hour and minute colours (see 2.9).
- `axisDirection` is specified but not prototyped.
- Exact `numberGap` at real device diameters. 12 px at D = 360 is a mockup value, not a tested one.
- Whether the lite build should ship the horizontal layout at all, or keep it premium-only to make the upgrade concrete.

## 4. Provenance

Design and mockups were produced in a conversation with Claude. The reasoning
above is the human's design intent plus Claude's analysis; the continuity
correction in 2.5 came from running the state function over two full minutes
rather than from argument.
