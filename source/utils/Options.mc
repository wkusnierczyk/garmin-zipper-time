using Toybox.Application.Properties;

import Toybox.Lang;


// The settings the wearer can change (design/DESIGN.md section 7): which there are and in which
// order, each one's values, and what is stored. Every value is kept as its index in the list of
// labels, a switch's as a boolean. The phone's screen (premium/resources-base/settings) lists the
// same settings with the same names and values, which tools/check-settings.py holds it to.
module Options {

    const ORIENTATION = "orientation";
    const CUMULATIVE = "cumulative";
    const UNZIP = "unzip";
    const ALTERNATE = "alternate";
    const ZIP_DIRECTION = "zipDirection";
    const AXIS_DIRECTION = "axisDirection";
    const HOUR_COLOR = "hourColor";
    const MINUTE_COLOR = "minuteColor";
    const ZIPPER_COLOR = "zipperColor";
    const SECONDS_COLOR = "secondsColor";
    const UNZIP_GAP = "unzipGap";
    const NUMBER_GAP = "numberGap";

    const KEYS = [ORIENTATION, CUMULATIVE, UNZIP, ALTERNATE, ZIP_DIRECTION, AXIS_DIRECTION, HOUR_COLOR,
        MINUTE_COLOR, ZIPPER_COLOR, SECONDS_COLOR, UNZIP_GAP, NUMBER_GAP] as Array<String>;

    // What the colour, and the two gaps', indices stand for: the gap between the open lanes in
    // squares, and from a number to the zipper in pixels at D = 360.
    const COLOURS = [0xFF1A00, 0xFF9200, 0xFFD500, 0x3CD200, 0x00C8A0, 0x00BEFF, 0x2864FF, 0x9650FF, 0xFF50AA,
        0xFFFFFF, 0xBFBFBF, 0x7F7F7F, 0x555555] as Array<Number>;
    const UNZIP_GAPS = [1, 2] as Array<Number>;
    const NUMBER_GAPS = [4, 8, 12, 18, 24] as Array<Number>;

    function isSwitch(key as String) as Boolean {
        return key.equals(CUMULATIVE) || key.equals(UNZIP) || key.equals(ALTERNATE);
    }

    function isColour(key as String) as Boolean {
        return key.equals(HOUR_COLOR) || key.equals(MINUTE_COLOR) || key.equals(ZIPPER_COLOR) || key.equals(SECONDS_COLOR);
    }

    // The setting's value when none is stored, or not one of its own: section 7's default.
    function fallback(key as String) as Number {
        switch (key) {
            case CUMULATIVE: return 1;
            case UNZIP: return 1;
            case ALTERNATE: return 1;
            case HOUR_COLOR: return 0;
            case MINUTE_COLOR: return 9;
            case ZIPPER_COLOR: return 11;
            case SECONDS_COLOR: return 1;
            case UNZIP_GAP: return 1;
            case NUMBER_GAP: return 2;
        }
        return 0;
    }

    // The names of the setting's values, in order.
    function labels(key as String) as Array<ResourceId> {
        if (isSwitch(key)) {
            return [Rez.Strings.Off, Rez.Strings.On] as Array<ResourceId>;
        }
        if (isColour(key)) {
            return [Rez.Strings.Red, Rez.Strings.Orange, Rez.Strings.Yellow, Rez.Strings.Green, Rez.Strings.Teal,
                Rez.Strings.Cyan, Rez.Strings.Blue, Rez.Strings.Purple, Rez.Strings.Pink, Rez.Strings.White,
                Rez.Strings.LightGrey, Rez.Strings.Grey, Rez.Strings.DarkGrey] as Array<ResourceId>;
        }
        switch (key) {
            case ORIENTATION: return [Rez.Strings.Vertical, Rez.Strings.Horizontal] as Array<ResourceId>;
            case ZIP_DIRECTION: return [Rez.Strings.Natural, Rez.Strings.Same] as Array<ResourceId>;
            case AXIS_DIRECTION: return [Rez.Strings.Normal, Rez.Strings.Inverted] as Array<ResourceId>;
            case UNZIP_GAP: return [Rez.Strings.OneSquare, Rez.Strings.TwoSquares] as Array<ResourceId>;
        }
        return [Rez.Strings.Closest, Rez.Strings.Close, Rez.Strings.Medium, Rez.Strings.Far, Rez.Strings.Farthest] as Array<ResourceId>;
    }

    function name(key as String) as ResourceId {
        switch (key) {
            case ORIENTATION: return Rez.Strings.SettingOrientation;
            case CUMULATIVE: return Rez.Strings.SettingCumulative;
            case UNZIP: return Rez.Strings.SettingUnzip;
            case ALTERNATE: return Rez.Strings.SettingAlternate;
            case ZIP_DIRECTION: return Rez.Strings.SettingZipDirection;
            case AXIS_DIRECTION: return Rez.Strings.SettingAxisDirection;
            case HOUR_COLOR: return Rez.Strings.SettingHourColor;
            case MINUTE_COLOR: return Rez.Strings.SettingMinuteColor;
            case ZIPPER_COLOR: return Rez.Strings.SettingZipperColor;
            case SECONDS_COLOR: return Rez.Strings.SettingSecondsColor;
            case UNZIP_GAP: return Rez.Strings.SettingUnzipGap;
        }
        return Rez.Strings.SettingNumberGap;
    }

    // The stored value's index. In Lite, which declares none of these properties, the default.
    function index(key as String) as Number {
        if (isSwitch(key)) {
            return PropertyUtils.getBoolean(key, fallback(key) == 1) ? 1 : 0;
        }
        return PropertyUtils.getChoice(key, fallback(key), labels(key).size());
    }

    // Steps the setting to its next value, after the last back to the first.
    function step(key as String) as Void {
        var next = (index(key) + 1) % labels(key).size();
        if (isSwitch(key)) {
            Properties.setValue(key, next == 1);
        } else {
            Properties.setValue(key, next);
        }
    }

    // What the face draws by: the stored settings in Premium, the defaults in Lite.
    function settings(premium as Boolean) as Settings {
        var s = new Settings();
        if (!premium) {
            return s;
        }
        s.orientation = index(ORIENTATION);
        s.cumulative = index(CUMULATIVE) == 1;
        s.unzip = index(UNZIP) == 1;
        s.alternate = index(ALTERNATE) == 1;
        s.zipDirection = index(ZIP_DIRECTION);
        s.axisDirection = index(AXIS_DIRECTION);
        s.hourColour = COLOURS[index(HOUR_COLOR)];
        s.minuteColour = COLOURS[index(MINUTE_COLOR)];
        s.zipperColour = COLOURS[index(ZIPPER_COLOR)];
        s.secondsColour = COLOURS[index(SECONDS_COLOR)];
        s.unzipGap = UNZIP_GAPS[index(UNZIP_GAP)];
        s.numberGap = NUMBER_GAPS[index(NUMBER_GAP)];
        return s;
    }

}
