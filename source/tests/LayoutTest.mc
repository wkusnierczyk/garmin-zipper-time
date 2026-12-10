using Toybox.Math;
using Toybox.Test;

import Toybox.Lang;


(:test)
class LayoutTest {

    static const SIZES = [240, 260, 280, 360, 390, 416, 454, 466] as Array<Number>;

    // Two digits' width in the tests at the mockup's size: the bitmap font's there.
    static const CELL = 50;

    // Golden's four axes.
    static function settings(axis as Number) as Settings {
        var s = new Settings();
        s.orientation = (axis < 2) ? Settings.VERTICAL : Settings.HORIZONTAL;
        s.axisDirection = (axis % 2 == 1) ? Settings.AXIS_INVERTED : Settings.AXIS_NORMAL;
        return s;
    }

    static function foldCorners(layout as Layout, state as Zipper.State, swapped as Boolean) as Number {
        var h = 7;
        for (var i = 0; i < Zipper.SQUARES; i++) {
            var corner = layout.corner(i, state.shift(i), swapped);
            h = Golden.fold(Golden.fold(h, corner[0]), corner[1]);
        }
        return h;
    }

    // At the mockup's size, every square and every number is where the mockup puts it.
    (:test)
    static function theLayoutIsTheMockups(logger as Test.Logger) as Boolean {
        for (var axis = 0; axis < 4; axis++) {
            var s = settings(axis);
            var layout = new Layout(Golden.D, s);
            Test.assertEqual(layout.square, Golden.SQUARE);
            Test.assertEqual(layout.offset, Golden.OFFSET);
            Test.assertEqualMessage(foldCorners(layout, Zipper.at(14, 27, s), false), Golden.OPEN[axis], "open, axis " + axis);
            Test.assertEqualMessage(foldCorners(layout, Zipper.closed(), true), Golden.SWAPPED[axis], "swapped, axis " + axis);
            var hours = Golden.hours(axis);
            for (var h = 0; h < 24; h++) {
                Test.assertEqualMessage(layout.along(h, 23), hours[h], "axis " + axis + ", hour " + h);
                var at = layout.hour(h, CELL);
                var across = Golden.ACROSS[axis];
                Test.assertEqualMessage(at[0], (axis < 2) ? across[0] : hours[h] + (across[2] + CELL) / 2, "hour's x " + h);
                Test.assertEqualMessage(at[1], (axis < 2) ? hours[h] : across[0], "hour's y " + h);
            }
            var minutes = Golden.minutes(axis);
            for (var m = 0; m < 60; m++) {
                Test.assertEqualMessage(layout.along(m, 59), minutes[m], "axis " + axis + ", minute " + m);
                var at = layout.minute(m, CELL);
                var across = Golden.ACROSS[axis];
                Test.assertEqualMessage(at[0], (axis < 2) ? across[1] + CELL : minutes[m] + (across[2] + CELL) / 2, "minute's x " + m);
                Test.assertEqualMessage(at[1], (axis < 2) ? minutes[m] : across[1], "minute's y " + m);
            }
        }
        return true;
    }

    (:test)
    static function theDefaultColoursAreTheMockups(logger as Test.Logger) as Boolean {
        var s = new Settings();
        Test.assertEqual(s.hourColour, Golden.COLOURS[0]);
        Test.assertEqual(s.minuteColour, Golden.COLOURS[1]);
        Test.assertEqual(s.zipperColour, Golden.COLOURS[2]);
        Test.assertEqual(s.secondsColour, Golden.COLOURS[3]);
        return true;
    }

    // Section 8: an even square, so that the half step is whole, and the zipper centred and
    // whole on the screen.
    (:test)
    static function theSquaresAreEvenAndTheZipperIsCentred(logger as Test.Logger) as Boolean {
        for (var i = 0; i < SIZES.size(); i++) {
            var layout = new Layout(SIZES[i], new Settings());
            Test.assertEqualMessage(layout.square % 2, 0, "even at " + SIZES[i]);
            Test.assertEqualMessage(layout.half * 2, layout.open, "half a step is whole at " + SIZES[i]);
            Test.assertMessage(layout.origin >= 0, "the zipper fits at " + SIZES[i]);
            var first = layout.corner(0, Zipper.CLOSED, false)[1];
            var last = layout.corner(59, Zipper.CLOSED, false)[1] + layout.square;
            Test.assertEqualMessage(first, SIZES[i] - last, "as much above as below at " + SIZES[i]);
        }
        return true;
    }

    // Every number's ink is on the glass, on every screen, at every place, at the widest gap the
    // settings offer. The ink runs from 0.714 of the font's size above the baseline to 0.014
    // below it, and across at most the two digits' cells.
    (:test)
    static function everyNumberIsOnTheScreen(logger as Test.Logger) as Boolean {
        for (var i = 0; i < SIZES.size(); i++) {
            for (var axis = 0; axis < 4; axis++) {
                var s = settings(axis);
                s.numberGap = 24;
                var layout = new Layout(SIZES[i], s);
                var cell = 2 * (Math.ceil(layout.font * 0.612).toNumber());
                for (var v = 0; v < 60; v++) {
                    if (v < 24 && !inside(layout, layout.hour(v, cell), cell)) {
                        logger.error(SIZES[i] + ", axis " + axis + ", hour " + v);
                        return false;
                    }
                    if (!inside(layout, layout.minute(v, cell), cell)) {
                        logger.error(SIZES[i] + ", axis " + axis + ", minute " + v);
                        return false;
                    }
                }
            }
        }
        return true;
    }

    private static function inside(layout as Layout, at as [Number, Number], cell as Number) as Boolean {
        var base = layout.baseline(at[1]);
        var ys = [base - 0.714 * layout.font, base + 0.014 * layout.font] as Array<Float>;
        var xs = [at[0] - cell, at[0]] as Array<Number>;
        var r = layout.size / 2.0;
        for (var i = 0; i < 2; i++) {
            for (var j = 0; j < 2; j++) {
                var dx = xs[i] - r;
                var dy = ys[j] - r;
                if (dx * dx + dy * dy > r * r) {
                    return false;
                }
            }
        }
        return true;
    }

}
