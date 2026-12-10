import Toybox.Lang;


// The seconds (design/DESIGN.md section 5): which of the zipper's 60 squares are lit, and how
// far each has moved out. The mockup's squareState() is the reference, which ZipperTest holds
// this to for every second of every mode.
//
// Both are runs of squares, so a second is five numbers rather than a decision per square: the
// squares from openFrom to before openTo stand fully open, the one at half stands half open (the
// slider's row), the rest are closed; the squares from litFrom to before litTo are lit. A run
// whose end is not past its start is empty.
module Zipper {

    const SQUARES = 60;

    // How far a square has moved out.
    enum {
        CLOSED,
        HALF,
        OPEN
    }

    class State {
        var openFrom as Number = 0;
        var openTo as Number = 0;
        var half as Number = -1;
        var litFrom as Number = 0;
        var litTo as Number = 0;

        function shift(i as Number) as Number {
            if (i == half) {
                return HALF;
            }
            return (i >= openFrom && i < openTo) ? OPEN : CLOSED;
        }

        function lit(i as Number) as Boolean {
            return i >= litFrom && i < litTo;
        }
    }

    // No seconds: closed, nothing lit (section 6).
    function closed() as State {
        return new State();
    }

    function at(minute as Number, second as Number, settings as Settings) as State {
        var state = new State();
        if (!settings.unzip) {
            state.litFrom = settings.cumulative ? 0 : second;
            state.litTo = second + 1;
            return state;
        }
        var zipping = settings.alternate && minute % 2 == 1;
        if (zipping && settings.zipDirection == Settings.ZIP_SAME) {
            // Closing from the origin: what is ahead of the slider is still open (5.3.1).
            state.openFrom = second;
            state.openTo = SQUARES;
            state.half = second - 1;
            if (settings.cumulative) {
                state.litFrom = second - 1;
                state.litTo = SQUARES;
            }
            return state;
        }
        // Open behind the slider (5.2), which an odd minute takes back to the origin (5.3.2).
        var slider = zipping ? SQUARES - second : second;
        state.openTo = slider - 1;
        state.half = slider - 1;
        if (settings.cumulative) {
            state.litTo = slider + 1;
        }
        return state;
    }

}
