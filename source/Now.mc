using Toybox.System;
using Toybox.Time;

import Toybox.Lang;


// The face's one read point for the clock and the display's state. Each definition is annotated
// (:live) and answers from the watch, in every build but make graphics' captures: there
// graphics.jungle excludes (:live), and capture/Now.mc answers from a fixed moment. Either half
// without the other stops the build, on a redefinition or a missing symbol.
module Now {

    (:live)
    function clockTime() as System.ClockTime {
        return System.getClockTime();
    }

    // The absolute minute, which every always-on swap follows: it steps by one whatever the
    // clock's hour does.
    (:live)
    function minute() as Number {
        return Time.now().value() / 60;
    }

    (:live)
    function scene(asleep as Boolean) as Number {
        return Scene.choose((System has :getDisplayMode) ? System.getDisplayMode() : null, asleep);
    }

}
