using Toybox.System;
using Toybox.Time;

import Toybox.Lang;


// The face's one read point for the clock and the display's state.
module Now {

    function clockTime() as System.ClockTime {
        return System.getClockTime();
    }

    // The absolute minute, which every always-on swap follows: it steps by one whatever the
    // clock's hour does.
    function minute() as Number {
        return Time.now().value() / 60;
    }

    function scene(asleep as Boolean) as Number {
        return Scene.choose((System has :getDisplayMode) ? System.getDisplayMode() : null, asleep);
    }

}
