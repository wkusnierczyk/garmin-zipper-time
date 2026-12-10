# Zipper Time

A Garmin Connect IQ watch face for round displays. A zipper runs along one
diameter; the hour number sits on one side and the minute number on the other,
each placed along the zipper in proportion to time elapsed. The zipper's 60
squares show the seconds, by colour, by unzipping, or both.

Status: design settled, implementation not started.

## Contents

| Path | What it is |
|---|---|
| `DESIGN.md` | The spec. Geometry, layout, seconds modes, power modes, settings. Normative. |
| `DISCUSSION.md` | How the design was arrived at, what was rejected and why, open questions. |
| `mockups/zipper-mockup.html` | Standalone reference implementation at D = 360. Open it in a browser; no build step, no dependencies. |

## Reading order for an implementer

1. Open `mockups/zipper-mockup.html` to see the thing move. The live panel has controls for every seconds mode and both orientations.
2. Read `DESIGN.md` for the exact rules.
3. Read `DISCUSSION.md` before changing a design decision, so you know whether it was deliberate.

The mockup's `squareState()` and `renderFace()` are the reference for the
seconds state machine and the layout maths. Where the prose and the mockup
disagree, the mockup is the intended behaviour and the prose is the bug.

## Defaults

Lite ships fixed at: vertical, cumulative on, unzipping on, alternating on,
natural zipping direction, normal axis direction (0 at the top). These are also
the premium defaults, so a fresh premium install looks exactly like lite until
a setting is changed. Full table in `DESIGN.md` section 7.

## Implementation notes that bite

- Square size must be even, because the half-step slider row moves a lane by `S / 2`. See `DESIGN.md` section 8.
- Seconds rendering is gated on high power. Low power and always-on show no seconds at all, deliberately.
- Numbers are positioned from the *fully unzipped* zipper edge in every mode, so they never move.
