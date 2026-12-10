import Toybox.Lang;


// What the face draws by: the settings of design/DESIGN.md section 7, each at its default here.
// Lite is fixed at the defaults.
class Settings {

    enum {
        VERTICAL,
        HORIZONTAL
    }

    // How an odd minute zips: back towards the origin, or from it as the unzipping ran.
    enum {
        ZIP_NATURAL,
        ZIP_SAME
    }

    // Where 0 is: at the top or the left, or at the bottom or the right.
    enum {
        AXIS_NORMAL,
        AXIS_INVERTED
    }

    var orientation as Number = VERTICAL;
    var cumulative as Boolean = true;
    var unzip as Boolean = true;
    var alternate as Boolean = true;
    var zipDirection as Number = ZIP_NATURAL;
    var axisDirection as Number = AXIS_NORMAL;
    var hourColour as Number = 0xFF1A00;
    var minuteColour as Number = 0xFFFFFF;
    var zipperColour as Number = 0x7F7F7F;
    var secondsColour as Number = 0xFF9200;
    // The whole opening between the lanes, in squares.
    var unzipGap as Number = 2;
    // From a number to the fully open zipper, in pixels at D = 360.
    var numberGap as Number = 12;

}
