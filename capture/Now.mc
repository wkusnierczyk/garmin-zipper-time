using Toybox.System;

import Toybox.Lang;


// source/Now.mc for a capture build: the moment and the scene in Frame.mc. Never on a shipped
// build's source path (graphics.jungle).
module Now {

    function clockTime() as System.ClockTime {
        var clock = System.getClockTime();
        clock.hour = Frame.HOUR;
        clock.min = Frame.MINUTE;
        clock.sec = Frame.SECOND;
        return clock;
    }

    function minute() as Number {
        return Frame.MINUTE;
    }

    function scene(asleep as Boolean) as Number {
        return Frame.ALWAYS_ON ? Scene.ALWAYS_ON : Scene.HIGH_POWER;
    }

}
