using Toybox.Test;

import Toybox.Lang;


(:test)
class ZipperTest {

    static function settings(cumulative as Boolean, unzip as Boolean, alternate as Boolean, same as Boolean) as Settings {
        var s = new Settings();
        s.cumulative = cumulative;
        s.unzip = unzip;
        s.alternate = alternate;
        s.zipDirection = same ? Settings.ZIP_SAME : Settings.ZIP_NATURAL;
        return s;
    }

    static function fold(state as Zipper.State) as Number {
        var h = 7;
        for (var i = 0; i < Zipper.SQUARES; i++) {
            h = Golden.fold(h, 2 * state.shift(i) + (state.lit(i) ? 1 : 0));
        }
        return h;
    }

    // Every square of every second of an even and an odd minute, in every mode, is the mockup's.
    (:test)
    static function everySecondOfEveryModeIsTheMockups(logger as Test.Logger) as Boolean {
        var wrong = 0;
        for (var mode = 0; mode < Golden.MODES.size(); mode++) {
            var flags = Golden.MODES[mode];
            var s = settings(flags[0], flags[1], flags[2], flags[3]);
            for (var odd = 0; odd < 2; odd++) {
                var want = Golden.states(mode, odd == 1);
                Test.assertEqual(want.size(), 60);
                for (var second = 0; second < 60; second++) {
                    if (fold(Zipper.at(14 + odd, second, s)) != want[second]) {
                        logger.error("mode " + mode + ", minute " + (14 + odd) + ", second " + second);
                        wrong++;
                    }
                }
            }
        }
        return wrong == 0;
    }

    // One readable second of each direction, so that a failure above can be told from a wrong
    // fold: the spec's tables of 5.2, 5.3.1 and 5.3.2.
    (:test)
    static function theSpecsTablesHold(logger as Test.Logger) as Boolean {
        var out = Zipper.at(14, 10, settings(true, true, true, false));
        Test.assertEqualMessage(out.shift(8), Zipper.OPEN, "behind the slider is open");
        Test.assertEqualMessage(out.shift(9), Zipper.HALF, "the slider's row is half open");
        Test.assertEqualMessage(out.shift(10), Zipper.CLOSED, "ahead of it is closed");
        Test.assertMessage(out.lit(0) && out.lit(10) && !out.lit(11), "lit 0 to 10");

        var back = Zipper.at(15, 10, settings(true, true, true, false));
        Test.assertMessage(back.shift(48) == Zipper.OPEN && back.shift(49) == Zipper.HALF
            && back.shift(50) == Zipper.CLOSED, "natural: the slider is at 50");
        Test.assertMessage(back.lit(50) && !back.lit(51), "natural: lit 0 to 50");

        var same = Zipper.at(15, 10, settings(true, true, true, true));
        Test.assertMessage(same.shift(8) == Zipper.CLOSED && same.shift(9) == Zipper.HALF
            && same.shift(10) == Zipper.OPEN && same.shift(59) == Zipper.OPEN, "same: open ahead of the slider");
        Test.assertMessage(!same.lit(8) && same.lit(9) && same.lit(59), "same: lit 9 to 59");
        return true;
    }

    // Alternating never jumps (5.3.3): from any second to the next, across the minutes' ends and
    // the hour's, one or two squares move, and by one step, half the opening; but for the last
    // square zipping the same way, which opens or closes at once on the minute.
    (:test)
    static function alternatingMovesAtMostTwoSquaresASecond(logger as Test.Logger) as Boolean {
        for (var same = 0; same < 2; same++) {
            var s = settings(true, true, true, same == 1);
            var before = Zipper.at(58, 0, s);
            for (var t = 1; t <= 240; t++) {
                var after = Zipper.at((58 + t / 60) % 60, t % 60, s);
                var moved = 0;
                for (var i = 0; i < Zipper.SQUARES; i++) {
                    var step = (after.shift(i) - before.shift(i)).abs();
                    moved += (step > 0) ? 1 : 0;
                    if (step > 1 && !(same == 1 && i == 59 && t % 60 == 0)) {
                        logger.error("second " + t + ": square " + i + " jumps");
                        return false;
                    }
                }
                if (moved < 1 || moved > 2) {
                    logger.error("second " + t + ": " + moved + " squares move");
                    return false;
                }
                before = after;
            }
        }
        return true;
    }

    (:test)
    static function withoutSecondsItIsClosedAndUnlit(logger as Test.Logger) as Boolean {
        var state = Zipper.closed();
        for (var i = 0; i < Zipper.SQUARES; i++) {
            Test.assertMessage(state.shift(i) == Zipper.CLOSED && !state.lit(i), "square " + i);
        }
        return true;
    }

}
